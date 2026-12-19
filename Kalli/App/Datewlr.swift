import AppKit
import OSLog

/// Verbindung zu datewlr, der vollen Kalender-App der Familie (Michael 2026-12-19).
///
/// Kalli bleibt der schnelle Blick in der Menüleiste; zum Bearbeiten öffnet es datewlr am richtigen Tag
/// bzw. Termin. Ist datewlr nicht installiert oder in den Einstellungen abgewählt, bleibt alles wie vorher
/// (Apple Kalender).
///
/// Die Adresse baut Kalli nur aus eigenen Werten (Datum, EventKit-Kennung, Startzeit) und kodiert die
/// Kennung, damit sie keine eigenen Teile in die Adresse schreiben kann. datewlr speichert über diese
/// Adresse nie etwas, es zeigt nur an.
nonisolated enum Datewlr {
    static let bundleID = "dev.mwlr.kalender"
    static let prefKey = "openInDatewlr"
    static let log = Logger(subsystem: "com.kalli.app", category: "datewlr")

    static var isInstalled: Bool {
        NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID) != nil
    }

    /// Installiert und nicht abgewählt. Ab Werk an: Wer datewlr installiert, will dort bearbeiten.
    static var isPreferred: Bool {
        isInstalled && (UserDefaults.standard.object(forKey: prefKey) as? Bool ?? true)
    }

    /// `datewlr://tag/JJJJ-MM-TT[?termin=<Kennung>&start=<Sekunden>]`
    static func url(day: Date, eventID: String? = nil, start: Date? = nil, calendar: Calendar = .current) -> URL? {
        let p = calendar.dateComponents([.year, .month, .day], from: day)
        guard let y = p.year, let m = p.month, let d = p.day else { return nil }
        var parts = URLComponents()
        parts.scheme = "datewlr"
        parts.host = "tag"
        parts.path = String(format: "/%04d-%02d-%02d", y, m, d)
        if let eventID, !eventID.isEmpty {
            var items = [URLQueryItem(name: "termin", value: eventID)]
            if let start { items.append(URLQueryItem(name: "start", value: String(Int(start.timeIntervalSince1970)))) }
            parts.queryItems = items
            // URLComponents lässt „+“ und „&“ in Werten stehen; eine Kennung darf die Abfrage nicht aufbrechen.
            parts.percentEncodedQuery = parts.percentEncodedQuery?
                .replacingOccurrences(of: "+", with: "%2B")
        }
        return parts.url
    }

    /// Öffnet datewlr. Gibt `false` zurück, wenn es nicht ging; der Aufrufer fällt dann auf Apple Kalender zurück.
    @discardableResult
    @MainActor
    static func open(day: Date, eventID: String? = nil, start: Date? = nil) -> Bool {
        guard let app = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID),
              let url = url(day: day, eventID: eventID, start: start) else {
            log.notice("datewlr nicht installiert oder Adresse ungültig")
            return false
        }
        log.notice("Öffne datewlr (Termin: \(eventID != nil, privacy: .public))")
        // Fest an datewlr gebunden: Eine fremde App, die sich ebenfalls für „datewlr://“ meldet, bekommt die
        // Terminkennung nie zu sehen.
        NSWorkspace.shared.open([url], withApplicationAt: app, configuration: NSWorkspace.OpenConfiguration()) { _, error in
            if let error { log.error("datewlr öffnen fehlgeschlagen: \(error.localizedDescription, privacy: .public)") }
        }
        return true
    }

    /// Zerlegt Kallis Zeilenkennung `<eventIdentifier>|<Start in Sekunden>` (siehe `CalendarStore.eventID`).
    static func split(itemID: String) -> (eventID: String, start: Date?) {
        guard let bar = itemID.lastIndex(of: "|"), let secs = Double(itemID[itemID.index(after: bar)...]) else {
            return (itemID, nil)
        }
        return (String(itemID[..<bar]), Date(timeIntervalSince1970: secs))
    }
}
