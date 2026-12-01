import AppIntents
import Foundation
import OSLog

/// Knöpfe in den Widgets (K4). Das Widget ändert selbst nichts: Es legt einen Befehl in die App-Group und meldet
/// ihn per Darwin-Benachrichtigung; Kalli prüft und führt aus. Läuft Kalli nicht, verfällt der Befehl nach 60 s.
enum BefehlSender {
    static func senden(_ aktion: WidgetBefehl.Aktion, ziel: String? = nil) {
        guard let ordner = WidgetKanal.befehlsOrdner else { return }
        try? FileManager.default.createDirectory(at: ordner, withIntermediateDirectories: true)
        let befehl = WidgetBefehl(aktion: aktion, ziel: ziel)
        guard let data = try? WidgetBefehl.encoder.encode(befehl) else { return }
        let ok = (try? data.write(to: ordner.appendingPathComponent("\(befehl.id.uuidString).json"), options: .atomic)) != nil
        // Messpunkt: Kommt der Knopfdruck im Widget an, und lässt sich der Befehl schreiben?
        Logger(subsystem: "com.kalli.app", category: "widget-befehl")
            .notice("Widget sendet \(aktion.rawValue, privacy: .public), geschrieben \(ok, privacy: .public)")
        CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(),
                                             CFNotificationName(WidgetKanal.meldung as CFString), nil, nil, true)
    }
}

struct ZeitStartIntent: AppIntent {
    static let title: LocalizedStringResource = "Zeit starten"
    static let isDiscoverable = false
    @Parameter(title: "Projekt") var projekt: String
    init() {}
    init(projekt: UUID) { self.projekt = projekt.uuidString }
    func perform() async throws -> some IntentResult {
        BefehlSender.senden(.zeitStart, ziel: projekt)
        return .result()
    }
}

struct ZeitPauseIntent: AppIntent {
    static let title: LocalizedStringResource = "Zeit pausieren"
    static let isDiscoverable = false
    func perform() async throws -> some IntentResult {
        BefehlSender.senden(.zeitPause)
        return .result()
    }
}

struct ZeitWeiterIntent: AppIntent {
    static let title: LocalizedStringResource = "Zeit fortsetzen"
    static let isDiscoverable = false
    func perform() async throws -> some IntentResult {
        BefehlSender.senden(.zeitWeiter)
        return .result()
    }
}

struct ZeitStoppIntent: AppIntent {
    static let title: LocalizedStringResource = "Zeit stoppen"
    static let isDiscoverable = false
    func perform() async throws -> some IntentResult {
        BefehlSender.senden(.zeitStopp)
        return .result()
    }
}

struct AufgabeErledigtIntent: AppIntent {
    static let title: LocalizedStringResource = "Aufgabe abhaken"
    static let isDiscoverable = false
    @Parameter(title: "Aufgabe") var aufgabe: String
    init() {}
    init(aufgabe: String) { self.aufgabe = aufgabe }
    func perform() async throws -> some IntentResult {
        BefehlSender.senden(.aufgabeErledigt, ziel: aufgabe)
        return .result()
    }
}

struct AufgabeNeuIntent: AppIntent {
    static let title: LocalizedStringResource = "Neue Aufgabe"
    static let isDiscoverable = false
    func perform() async throws -> some IntentResult {
        BefehlSender.senden(.aufgabeNeu)
        return .result()
    }
}

struct TerminZeigenIntent: AppIntent {
    static let title: LocalizedStringResource = "Termin im Kalender zeigen"
    static let isDiscoverable = false
    @Parameter(title: "Termin") var termin: String
    init() {}
    init(termin: String) { self.termin = termin }
    func perform() async throws -> some IntentResult {
        BefehlSender.senden(.terminZeigen, ziel: termin)
        return .result()
    }
}
