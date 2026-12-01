import Foundation

/// Die nächsten offenen Aufgaben fürs Widget (Michael 2026-12-01: „die nächsten drei Aufgaben aus
/// Apples Erinnerungen“). Rein: bekommt Einträge und `now`, liest kein EventKit und keine Uhr.
enum NextTasks {

    /// Offene Erinnerungen in der Reihenfolge, in der sie anstehen: zuerst alle mit Fälligkeit
    /// (Überfälliges zuerst, weil es am frühesten fällig war), dann die ohne Datum nach Titel.
    static func pick(_ items: [AgendaItem], limit: Int) -> [AgendaItem] {
        let open = items.filter { $0.isReminder && !$0.isCompleted }
        let dated = open.filter { $0.start != nil }
            .sorted { ($0.start!, $0.title) < ($1.start!, $1.title) }
        let undated = open.filter { $0.start == nil }
            .sorted { $0.title.localizedStandardCompare($1.title) == .orderedAscending }
        return Array((dated + undated).prefix(max(0, limit)))
    }

    /// Kurze Fälligkeit rechts in der Zeile: „ÜBERFÄLLIG“, „14:30“ (heute mit Uhrzeit), „HEUTE“,
    /// „MORGEN“, Wochentag bis sechs Tage voraus („FR“), danach „12.12.“. Ohne Datum leer.
    static func dueLabel(_ item: AgendaItem, now: Date, calendar: Calendar = .current) -> String {
        guard let due = item.start else { return "" }
        let today = calendar.startOfDay(for: now)
        let day = calendar.startOfDay(for: due)
        if item.hasTime ? due < now : day < today { return "ÜBERFÄLLIG" }
        if day == today {
            guard item.hasTime else { return "HEUTE" }
            let parts = calendar.dateComponents([.hour, .minute], from: due)
            return String(format: "%02d:%02d", parts.hour ?? 0, parts.minute ?? 0)
        }
        let days = calendar.dateComponents([.day], from: today, to: day).day ?? 0
        if days == 1 { return "MORGEN" }
        if days < 7 {
            let names = ["SO", "MO", "DI", "MI", "DO", "FR", "SA"]
            return names[(calendar.component(.weekday, from: due) - 1) % 7]
        }
        let parts = calendar.dateComponents([.day, .month], from: due)
        return "\(parts.day ?? 0).\(parts.month ?? 0)."
    }
}
