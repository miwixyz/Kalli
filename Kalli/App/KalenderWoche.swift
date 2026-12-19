import AppKit
import Carbon
import EventKit

/// Klick auf einen Termin im Widget (K4, Michael 2026-12-01): Apple Kalender zeigt die Woche des Termins und
/// markiert ihn. Das Skript ist fester Text; Datum, Kalendername und Kennung gehen nur als Parameter an den
/// Handler `zeige`, nie in den Skripttext. Wiederkehrende Termine werden nicht markiert (`show` spränge sonst zum
/// ersten Vorkommen), nur die Woche gezeigt.
enum KalenderWoche {
    static let source = """
    on zeige(j, m, t, kalendername, kennung)
        set d to current date
        set day of d to 1
        set year of d to j
        set month of d to m
        set day of d to t
        set time of d to 43200
        with timeout of 60 seconds
            tell application "Calendar"
                view calendar at d
                switch view to week view
                if kennung is not "" then
                    try
                        show (first event of calendar kalendername whose uid is kennung)
                    end try
                end if
            end tell
        end timeout
    end zeige
    """

    /// `ziel` ist die Zeilen-Kennung aus dem Widget: `<eventIdentifier>-<Start in Sekunden>`.
    @MainActor
    static func zeige(ziel: String, store: EKEventStore) {
        let teile = ziel.split(separator: "-")
        let start = teile.last.flatMap { Double($0) }.map { Date(timeIntervalSince1970: $0) }
        let kennung = teile.count > 1 ? teile.dropLast().joined(separator: "-") : ""
        let event = kennung.isEmpty ? nil : store.event(withIdentifier: kennung)
        let tag = start ?? event?.startDate ?? Date()
        if Datewlr.isPreferred, Datewlr.open(day: tag, eventID: kennung.isEmpty ? nil : kennung, start: start) { return }
        let parts = Calendar.current.dateComponents([.year, .month, .day], from: tag)
        let markieren = (event?.hasRecurrenceRules == false) ? (event?.calendarItemExternalIdentifier ?? "") : ""
        let kalender = event?.calendar?.title ?? ""
        // Messpunkt: warum nicht markiert (Termin nicht gefunden oder wiederkehrend)? Ohne Titel.
        CalendarToday.log.notice("Widget-Termin: gefunden \(event != nil, privacy: .public), wiederkehrend \(event?.hasRecurrenceRules ?? false, privacy: .public), Kennung-Teile \(teile.count, privacy: .public)")
        let args = [parts.year ?? 2026, parts.month ?? 1, parts.day ?? 1]
        // Wiederkehrende Termine: `show` per Skript spränge zum ersten Vorkommen. Kalenders eigener Link öffnet genau
        // dieses Vorkommen. Gebaut nur aus EventKit-Werten, nie aus dem Widget-Text.
        let vorkommen = (event?.hasRecurrenceRules == true) ? event.flatMap { vorkommenLink($0, start: tag) } : nil
        CalendarToday.queue.async {
            let ok = ausfuehren(args: args, kalender: kalender, kennung: markieren)
            CalendarToday.log.notice("Widget-Termin: Woche gezeigt \(ok, privacy: .public), markiert \(!markieren.isEmpty, privacy: .public), Vorkommen-Link \(vorkommen != nil, privacy: .public)")
            DispatchQueue.main.async {
                if let vorkommen { NSWorkspace.shared.open(vorkommen) }
                CalendarToday.bringToFront()
            }
        }
    }

    /// `ical://ekevent/<Start UTC>/<Kennung>?method=show&options=more` – Apples Link auf ein einzelnes Vorkommen.
    static func vorkommenLink(_ event: EKEvent, start: Date) -> URL? {
        let erlaubt = CharacterSet.urlPathAllowed.subtracting(CharacterSet(charactersIn: "/?#"))
        guard let id = event.eventIdentifier, let kennung = id.addingPercentEncoding(withAllowedCharacters: erlaubt) else {
            return nil
        }
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = TimeZone(identifier: "UTC")
        f.dateFormat = "yyyyMMdd'T'HHmmss'Z'"
        return URL(string: "ical://ekevent/\(f.string(from: start))/\(kennung)?method=show&options=more")
    }

    private static func ausfuehren(args: [Int], kalender: String, kennung: String) -> Bool {
        guard let script = NSAppleScript(source: source) else { return false }
        let params = NSAppleEventDescriptor.list()
        for (i, zahl) in args.enumerated() { params.insert(NSAppleEventDescriptor(int32: Int32(zahl)), at: i + 1) }
        params.insert(NSAppleEventDescriptor(string: kalender), at: 4)
        params.insert(NSAppleEventDescriptor(string: kennung), at: 5)
        let aufruf = NSAppleEventDescriptor(eventClass: AEEventClass(kASAppleScriptSuite),
                                            eventID: AEEventID(kASSubroutineEvent),
                                            targetDescriptor: .null(), returnID: AEReturnID(kAutoGenerateReturnID),
                                            transactionID: AETransactionID(kAnyTransactionID))
        aufruf.setDescriptor(NSAppleEventDescriptor(string: "zeige"), forKeyword: AEKeyword(keyASSubroutineName))
        aufruf.setDescriptor(params, forKeyword: keyDirectObject)
        var error: NSDictionary?
        script.executeAppleEvent(aufruf, error: &error)
        if let error {
            CalendarToday.log.error("Wochen-Skript gescheitert (\(error[NSAppleScript.errorNumber] as? Int ?? 0, privacy: .public))")
            return false
        }
        return true
    }
}
