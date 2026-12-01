import XCTest

final class WetterTests: XCTestCase {
    private let berlin = TimeZone(identifier: "Europe/Berlin")!

    func testOrtEingabe() {
        XCTAssertEqual(Wetter.ortEingabe("  Bad   Tölz \n"), "Bad Tölz")
        XCTAssertEqual(Wetter.ortEingabe("Mün\u{0007}chen"), "München")
        XCTAssertNil(Wetter.ortEingabe("   "))
        XCTAssertEqual(Wetter.ortEingabe(String(repeating: "a", count: 200))?.count, Wetter.maxOrt)
    }

    func testAdressenNurHttpsUndGerundet() throws {
        let such = try XCTUnwrap(Wetter.suchAdresse("Bad Tölz & Co"))
        XCTAssertEqual(such.scheme, "https")
        XCTAssertEqual(such.host, "geocoding-api.open-meteo.com")
        XCTAssertTrue(such.absoluteString.contains("name=Bad%20T%C3%B6lz%20%26%20Co"))
        let v = try XCTUnwrap(Wetter.vorhersageAdresse(Wetter.Ort(name: "M", lat: 48.137154, lon: 11.576124)))
        XCTAssertEqual(v.host, "api.open-meteo.com")
        XCTAssertTrue(v.absoluteString.contains("latitude=48.14&longitude=11.58"))
    }

    func testOrtAusAntwort() {
        let ok = Data(#"{"results":[{"name":"München","latitude":48.13743,"longitude":11.57549,"id":1}]}"#.utf8)
        XCTAssertEqual(Wetter.ort(aus: ok), Wetter.Ort(name: "München", lat: 48.13743, lon: 11.57549))
        XCTAssertNil(Wetter.ort(aus: Data(#"{"generationtime_ms":0.1}"#.utf8)))
        XCTAssertNil(Wetter.ort(aus: Data(#"{"results":[{"name":"X","latitude":200,"longitude":0}]}"#.utf8)))
        XCTAssertNil(Wetter.ort(aus: Data(repeating: 32, count: Wetter.maxBytes + 1)))
    }

    func testStandAusAntwort() throws {
        var stunden = [Int?](repeating: 10, count: 48)
        stunden[14] = 50
        stunden[15] = nil
        stunden[30] = 90   // morgen, zählt nicht
        let json: [String: Any] = [
            "current": ["temperature_2m": -3.6, "weather_code": 61, "is_day": 1],
            "hourly": ["precipitation_probability": stunden.map { $0 as Any? ?? NSNull() }],
            "daily": ["time": ["2026-12-01", "2026-12-02"], "weather_code": [3, 71],
                      "temperature_2m_max": [1.4, 140.0], "temperature_2m_min": [-5.5, -2.0]],
        ]
        let data = try JSONSerialization.data(withJSONObject: json)
        let jetzt = Date(timeIntervalSince1970: 1_000)
        let s = try XCTUnwrap(Wetter.stand(aus: data, ort: "München", jetzt: jetzt, zeitzone: berlin))
        XCTAssertEqual(s.temp, -4)
        XCTAssertEqual(s.hoch, 1)
        XCTAssertEqual(s.tief, -6)
        XCTAssertEqual(s.regenStunden, [14])
        XCTAssertEqual(s.tage.count, 2)
        XCTAssertEqual(s.tage[0].code, 61, "heute zeigt das aktuelle Wetter")
        XCTAssertEqual(s.tage[1].hoch, 99, "begrenzt auf zwei Ziffern")
        XCTAssertEqual(s.geholt, jetzt)
    }

    func testStandKaputt() {
        XCTAssertNil(Wetter.stand(aus: Data("{}".utf8), ort: "X", jetzt: Date()))
        XCTAssertNil(Wetter.stand(aus: Data("nicht json".utf8), ort: "X", jetzt: Date()))
    }

    func testAlterStandNurSechsStunden() throws {
        let jetzt = Date(timeIntervalSince1970: 100_000)
        let s = try XCTUnwrap(Wetter.stand(aus: try JSONSerialization.data(withJSONObject: [
            "current": ["temperature_2m": 3.0, "weather_code": 0, "is_day": 1],
            "hourly": ["precipitation_probability": [Int]()],
            "daily": ["time": [String](), "weather_code": [Int](), "temperature_2m_max": [Double](), "temperature_2m_min": [Double]()],
        ]), ort: "X", jetzt: jetzt))
        XCTAssertNotNil(Wetter.nochGueltig(s, jetzt: jetzt.addingTimeInterval(5 * 3600)))
        XCTAssertNil(Wetter.nochGueltig(s, jetzt: jetzt.addingTimeInterval(7 * 3600)))
        XCTAssertNil(Wetter.nochGueltig(s, jetzt: jetzt.addingTimeInterval(-3600)))
        XCTAssertNil(Wetter.nochGueltig(nil, jetzt: jetzt))
    }

    func testZustandUndGrad() {
        XCTAssertEqual(Wetter.zustand(code: 0, tag: true), "SONNIG")
        XCTAssertEqual(Wetter.zustand(code: 0, tag: false), "KLAR")
        XCTAssertEqual(Wetter.zustand(code: 63, tag: true), "REGEN")
        XCTAssertEqual(Wetter.zustand(code: 1234, tag: true), "WETTER")
        XCTAssertEqual(Wetter.symbol(code: 95), "cloud.bolt")
        XCTAssertEqual(Wetter.grad(.nan), 0)
        XCTAssertEqual(Wetter.grad(-150), -99)
    }
}
