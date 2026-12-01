import Foundation

/// Befehlskanal Widget → Kalli und Status Kalli → Widget über die App-Group (K4 in docs/SECURE-DESIGN.md).
///
/// Warum nicht `kalli://`-Links: Die kann jede Webseite und App öffnen, Kalli könnte den Absender nicht prüfen. In den
/// Gruppen-Ordner schreiben dagegen nur Programme mit Kallis Team-Signatur. Geteilt von App und Widget-Erweiterung.
enum WidgetKanal {
    static let gruppe = "LTKJ6Z2VYB.com.kalli.app"
    /// Darwin-Benachrichtigung „neuer Befehl liegt bereit“. Trägt keine Daten; jeder kann sie senden, sie löst nur ein
    /// Lesen der Befehlsdatei aus.
    static let meldung = "com.kalli.app.widget-befehl"
    static let maxBytes = 4096
    static let maxZiel = 300
    static let maxAlter: TimeInterval = 60
    static let maxVorlauf: TimeInterval = 5

    static var ordner: URL? {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: gruppe)
    }

    static var befehlsOrdner: URL? { ordner?.appendingPathComponent("befehle", isDirectory: true) }
    static var zeitStatusURL: URL? { ordner?.appendingPathComponent("zeit-status.json") }
}

/// Ein Klick im Widget. Streng gelesen: unbekannte Felder, falsche Version, Steuerzeichen, zu lang, zu alt → verworfen.
struct WidgetBefehl: Codable, Equatable, Sendable {
    enum Aktion: String, Codable, Sendable, CaseIterable {
        case zeitStart, zeitPause, zeitWeiter, zeitStopp
        case aufgabeErledigt, aufgabeNeu, terminZeigen

        /// Welche Aktionen ein Ziel brauchen (Projekt, Erinnerung, Termin) und welche keins haben dürfen.
        var brauchtZiel: Bool { [.zeitStart, .aufgabeErledigt, .terminZeigen].contains(self) }
    }

    let v: Int
    let id: UUID
    let erstellt: Date
    let aktion: Aktion
    let ziel: String?

    init(aktion: Aktion, ziel: String? = nil, id: UUID = UUID(), erstellt: Date = Date()) {
        self.v = 1
        self.id = id
        self.erstellt = erstellt
        self.aktion = aktion
        self.ziel = ziel
    }

    private enum CodingKeys: String, CodingKey, CaseIterable { case v, id, erstellt, aktion, ziel }

    static let encoder: JSONEncoder = {
        let e = JSONEncoder()
        e.dateEncodingStrategy = .secondsSince1970
        return e
    }()

    /// Liest und prüft einen Befehl. `nil` heißt: nicht ausführen.
    static func lesen(_ data: Data, jetzt: Date) -> WidgetBefehl? {
        guard data.count <= WidgetKanal.maxBytes,
              let roh = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              Set(roh.keys).isSubset(of: Set(CodingKeys.allCases.map(\.rawValue))) else { return nil }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .secondsSince1970
        guard let befehl = try? decoder.decode(WidgetBefehl.self, from: data), befehl.v == 1 else { return nil }
        let alter = jetzt.timeIntervalSince(befehl.erstellt)
        guard alter <= WidgetKanal.maxAlter, alter >= -WidgetKanal.maxVorlauf else { return nil }
        switch (befehl.aktion.brauchtZiel, befehl.ziel) {
        case (true, let ziel?):
            guard !ziel.isEmpty, ziel.count <= WidgetKanal.maxZiel,
                  !ziel.unicodeScalars.contains(where: { CharacterSet.controlCharacters.contains($0) }) else { return nil }
            if befehl.aktion == .zeitStart, UUID(uuidString: ziel) == nil { return nil }
        case (false, nil): break
        default: return nil
        }
        return befehl
    }
}

/// Was das Timer-Widget zeigt. Kalli schreibt es bei jeder Änderung der Zeiterfassung (ohne Kommentare).
struct ZeitStatus: Codable, Equatable, Sendable {
    struct Projekt: Codable, Equatable, Sendable {
        let id: UUID
        let name: String
        let farbe: String
    }

    /// Laufendes Projekt, sonst `nil`.
    var aktiv: Projekt?
    var start: Date?
    /// Summe der abgeschlossenen Pausen der laufenden Erfassung.
    var pausenSumme: TimeInterval = 0
    /// Beginn der laufenden Pause, sonst `nil`.
    var pauseSeit: Date?
    /// Heute gebuchte Netto-Zeit ohne die laufende Erfassung.
    var heuteGebucht: TimeInterval = 0
    /// Zuletzt genutzte Projekte zum Starten (höchstens drei), sonst die ersten.
    var zuletzt: [Projekt] = []
    var stand: Date = Date()

    /// Beginn für eine mitlaufende Anzeige: Start + Pausen, damit `Text(timerInterval:)` die Netto-Zeit zeigt.
    var nettoAnker: Date? { start.map { $0.addingTimeInterval(pausenSumme) } }

    /// Netto-Zeit der laufenden Erfassung zu `jetzt` (während einer Pause steht sie).
    func laufend(jetzt: Date) -> TimeInterval {
        guard let anker = nettoAnker else { return 0 }
        return max(0, (pauseSeit ?? jetzt).timeIntervalSince(anker))
    }
}

extension ZeitStatus {
    static let widgetKind = "KalliTimer"

    /// Liest den Status im Widget. Fehlt die Datei: leerer Status (keine Projekte).
    static func lesen() -> ZeitStatus? {
        guard let url = WidgetKanal.zeitStatusURL, let data = try? Data(contentsOf: url),
              data.count <= 64 * 1024 else { return nil }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .secondsSince1970
        return try? decoder.decode(ZeitStatus.self, from: data)
    }
}
