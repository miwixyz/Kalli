import XCTest

/// K4: Befehle aus dem Widget werden streng gelesen; der Zeit-Status zählt richtig.
final class WidgetKanalTests: XCTestCase {

    private let now = Fixture.now
    private func json(_ felder: [String: Any]) -> Data { (try? JSONSerialization.data(withJSONObject: felder)) ?? Data() }
    private func felder(_ aktion: String, ziel: String? = nil, alter: TimeInterval = 1,
                        extra: [String: Any] = [:]) -> [String: Any] {
        var f: [String: Any] = ["v": 1, "id": UUID().uuidString, "erstellt": now.timeIntervalSince1970 - alter,
                                "aktion": aktion]
        if let ziel { f["ziel"] = ziel }
        return f.merging(extra) { $1 }
    }

    func testRoundTripFromWidget() throws {
        let befehl = WidgetBefehl(aktion: .zeitStart, ziel: UUID().uuidString, erstellt: now)
        let data = try WidgetBefehl.encoder.encode(befehl)
        XCTAssertEqual(WidgetBefehl.lesen(data, jetzt: now), befehl)
    }

    func testAcceptsValidCommands() {
        XCTAssertNotNil(WidgetBefehl.lesen(json(felder("zeitPause")), jetzt: now))
        XCTAssertNotNil(WidgetBefehl.lesen(json(felder("aufgabeNeu")), jetzt: now))
        XCTAssertNotNil(WidgetBefehl.lesen(json(felder("aufgabeErledigt", ziel: "x-coredata://abc")), jetzt: now))
        XCTAssertNotNil(WidgetBefehl.lesen(json(felder("terminZeigen", ziel: "A:B-1764583200.0")), jetzt: now))
    }

    func testRejectsMalformed() {
        let ok = UUID().uuidString
        let faelle: [[String: Any]] = [
            felder("zeitStart", ziel: ok, extra: ["admin": true]),      // unbekanntes Feld
            felder("zeitStart", ziel: ok, extra: ["v": 2]),             // falsche Version
            felder("loeschen"),                                          // unbekannte Aktion
            felder("zeitStart"),                                         // Ziel fehlt
            felder("zeitPause", ziel: ok),                               // Ziel, wo keins hingehört
            felder("zeitStart", ziel: "kein-uuid"),                      // Projekt keine UUID
            felder("aufgabeErledigt", ziel: ""),                         // leeres Ziel
            felder("aufgabeErledigt", ziel: "a\nb"),                     // Steuerzeichen
            felder("aufgabeErledigt", ziel: String(repeating: "x", count: 301)), // zu lang
            felder("zeitPause", alter: 61),                              // zu alt
            felder("zeitPause", alter: -6),                              // aus der Zukunft
        ]
        for (i, f) in faelle.enumerated() {
            XCTAssertNil(WidgetBefehl.lesen(json(f), jetzt: now), "Fall \(i) hätte verworfen werden müssen")
        }
        XCTAssertNil(WidgetBefehl.lesen(Data("kein json".utf8), jetzt: now))
        XCTAssertNil(WidgetBefehl.lesen(Data(repeating: 0x20, count: WidgetKanal.maxBytes + 1), jetzt: now))
    }

    func testZeitStatusSumsTodayAndOrdersRecent() {
        let cal = Fixture.calendar
        let a = ZeitProjekt(name: "A"), b = ZeitProjekt(name: "B"), c = ZeitProjekt(name: "C"), d = ZeitProjekt(name: "D")
        let entries = [
            ZeitEintrag(projectID: a.id, start: Fixture.at(-180), end: Fixture.at(-120),
                        pauses: [ZeitPause(start: Fixture.at(-150), end: Fixture.at(-140))]),   // heute, netto 50 min
            ZeitEintrag(projectID: c.id, start: Fixture.at(-60), end: Fixture.at(-30)),          // heute, 30 min
            ZeitEintrag(projectID: b.id, start: Fixture.at(-60 * 24 * 2), end: Fixture.at(-60 * 24 * 2 + 60)), // vorgestern
        ]
        let laufend = ZeitLaufend(projectID: d.id, start: Fixture.at(-20),
                                  pausesCompleted: [ZeitPause(start: Fixture.at(-15), end: Fixture.at(-10))],
                                  pauseStart: nil, note: nil)
        let status = ZeitStatus.aus(projects: [a, b, c, d], entries: entries, laufend: laufend, jetzt: Fixture.now,
                                    calendar: cal)
        XCTAssertEqual(status.heuteGebucht, 80 * 60, accuracy: 0.5)
        XCTAssertEqual(status.zuletzt.map(\.name), ["C", "A", "B"])
        XCTAssertEqual(status.aktiv?.name, "D")
        XCTAssertEqual(status.laufend(jetzt: Fixture.now), 15 * 60, accuracy: 0.5)
        var pausiert = status
        pausiert.pauseSeit = Fixture.at(-5)
        XCTAssertEqual(pausiert.laufend(jetzt: Fixture.now), 10 * 60, accuracy: 0.5)
    }

    func testZeitStatusWithoutActiveSession() {
        let a = ZeitProjekt(name: "A")
        let status = ZeitStatus.aus(projects: [a], entries: [], laufend: nil, jetzt: Fixture.now,
                                    calendar: Fixture.calendar)
        XCTAssertNil(status.aktiv)
        XCTAssertEqual(status.laufend(jetzt: Fixture.now), 0)
        XCTAssertEqual(status.zuletzt.map(\.name), ["A"])
    }
}
