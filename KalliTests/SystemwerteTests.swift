import XCTest

final class SystemwerteTests: XCTestCase {
    func testLastAusTickDifferenz() {
        let a = Systemwerte.Ticks(user: 100, system: 50, idle: 850, nice: 0)
        let b = Systemwerte.Ticks(user: 130, system: 60, idle: 900, nice: 10)
        // belegt 30+10+10 = 50, gesamt 50+50 = 100
        XCTAssertEqual(Systemwerte.last(von: a, bis: b), 0.5, accuracy: 0.0001)
    }

    func testLastOhneFortschrittIstNull() {
        let a = Systemwerte.Ticks(user: 1, system: 1, idle: 1, nice: 1)
        XCTAssertEqual(Systemwerte.last(von: a, bis: a), 0)
    }

    func testLastUeberZaehlerUeberlauf() {
        let a = Systemwerte.Ticks(user: UInt32.max - 9, system: 0, idle: UInt32.max - 29, nice: 0)
        let b = Systemwerte.Ticks(user: 10, system: 0, idle: 10, nice: 0)
        // belegt 20, frei 40
        XCTAssertEqual(Systemwerte.last(von: a, bis: b), 20.0 / 60.0, accuracy: 0.0001)
    }

    func testSpeicherWieAktivitaetsanzeige() {
        let s = Systemwerte.Seiten(intern: 1000, loeschbar: 100, fest: 200, komprimiert: 50)
        XCTAssertEqual(Systemwerte.speicherBelegt(s, seitenGroesse: 16384), (900 + 200 + 50) * 16384)
    }

    func testSpeicherLoeschbarGroesserAlsIntern() {
        let s = Systemwerte.Seiten(intern: 10, loeschbar: 20, fest: 5, komprimiert: 0)
        XCTAssertEqual(Systemwerte.speicherBelegt(s, seitenGroesse: 1), 5)
    }

    func testRateMitUeberlauf() {
        XCTAssertEqual(Systemwerte.rate(von: UInt32.max - 99, bis: 100, sekunden: 1), 200)
        XCTAssertEqual(Systemwerte.rate(von: 1000, bis: 3000, sekunden: 2), 1000)
        XCTAssertEqual(Systemwerte.rate(von: 0, bis: 5, sekunden: 0), 0)
    }

    func testSchnittstellen() {
        XCTAssertTrue(Systemwerte.zaehltMit(schnittstelle: "en0"))
        XCTAssertTrue(Systemwerte.zaehltMit(schnittstelle: "en12"))
        XCTAssertFalse(Systemwerte.zaehltMit(schnittstelle: "en"))
        XCTAssertFalse(Systemwerte.zaehltMit(schnittstelle: "utun3"))
        XCTAssertFalse(Systemwerte.zaehltMit(schnittstelle: "lo0"))
        XCTAssertFalse(Systemwerte.zaehltMit(schnittstelle: "bridge0"))
    }

    func testTexte() {
        XCTAssertEqual(Systemwerte.groesseText(0), "0 B")
        XCTAssertEqual(Systemwerte.groesseText(999), "999 B")
        XCTAssertEqual(Systemwerte.groesseText(1500), "1,5 KB")
        XCTAssertEqual(Systemwerte.groesseText(340_000), "340 KB")
        XCTAssertEqual(Systemwerte.groesseText(245_100_000_000), "245 GB")
        XCTAssertEqual(Systemwerte.rateText(2_400_000), "2,4 MB/s")
        XCTAssertEqual(Systemwerte.groesseText(999_600), "1,0 MB")
        XCTAssertEqual(Systemwerte.groesseText(9_960), "10 KB")
    }

    func testTeileUndPegel() {
        XCTAssertEqual(Systemwerte.teile(205_000_000_000).zahl, "205")
        XCTAssertEqual(Systemwerte.teile(205_000_000_000).einheit, "GB")
        XCTAssertEqual(Systemwerte.teile(5_000).zahl, "5,0")
        XCTAssertEqual(Systemwerte.netzPegel(500), 0)
        XCTAssertEqual(Systemwerte.netzPegel(1_000_000), 0.5, accuracy: 0.0001)
        XCTAssertEqual(Systemwerte.netzPegel(5_000_000_000), 1)
    }
}
