import Foundation

/// Kalendergruppe (0.25.0, Vorbild „Practical“ von David Alves, Michael 2026-12-03):
/// eine benannte Auswahl, welche Kalender und Erinnerungslisten ausgeblendet sind.
///
/// Bewusst nur ein Schnappschuss der vorhandenen Ausblende-Liste, kein zweites
/// Filtersystem: Raster, Tagesliste, Leiste und Hinweise lesen weiter allein
/// `hiddenSourceIDs`. Gespeichert wird, was **aus** ist, nicht was an ist. Ein neu
/// hinzugekommener Kalender erscheint deshalb in jeder Gruppe, statt still zu fehlen.
struct CalendarGroup: Codable, Identifiable, Equatable, Sendable {
    let id: String
    var name: String
    var hidden: Set<String>
}

extension Preferences {

    /// Mehr gibt es nicht: command 1 bis 9 ist die Tastenreihe.
    nonisolated static let maxCalendarGroups = 9

    var activeCalendarGroup: CalendarGroup? {
        calendarGroups.first { $0.id == activeCalendarGroupID }
    }

    var canAddCalendarGroup: Bool { calendarGroups.count < Self.maxCalendarGroups }

    /// Neue Gruppe aus der aktuellen Auswahl, sofort aktiv. `false`, wenn alle neun Plätze belegt sind.
    @discardableResult
    func addCalendarGroup(named name: String? = nil) -> Bool {
        guard canAddCalendarGroup else { return false }
        let clean = Self.cleanGroupName(name ?? "")
        let group = CalendarGroup(id: UUID().uuidString,
                                  name: clean.isEmpty ? "Gruppe \(calendarGroups.count + 1)" : clean,
                                  hidden: hiddenSourceIDs)
        calendarGroups.append(group)
        activeCalendarGroupID = group.id
        return true
    }

    /// Gruppe einschalten: ihre Auswahl wird die aktuelle. `nil` = keine Gruppe; die
    /// Auswahl bleibt dann, wie sie ist, und ändert keine Gruppe mehr mit.
    func activateCalendarGroup(_ id: String?) {
        guard let id else { activeCalendarGroupID = nil; return }
        guard let group = calendarGroups.first(where: { $0.id == id }) else { return }
        activeCalendarGroupID = id
        if hiddenSourceIDs != group.hidden { hiddenSourceIDs = group.hidden }
    }

    /// command 1 bis 9. Die Nummer zählt ab 1; Nummern ohne Gruppe tun nichts.
    func activateCalendarGroup(number: Int) {
        guard (1...calendarGroups.count).contains(number) else { return }
        activateCalendarGroup(calendarGroups[number - 1].id)
    }

    func renameCalendarGroup(_ id: String, to name: String) {
        let clean = Self.cleanGroupName(name)
        guard !clean.isEmpty, let index = calendarGroups.firstIndex(where: { $0.id == id }) else { return }
        calendarGroups[index].name = clean
    }

    /// Löschen nimmt keinen Kalender weg: Die aktuelle Auswahl bleibt stehen.
    func deleteCalendarGroup(_ id: String) {
        calendarGroups.removeAll { $0.id == id }
        if activeCalendarGroupID == id { activeCalendarGroupID = nil }
    }

    /// Ein- und Ausblenden in den Einstellungen gilt für die aktive Gruppe mit.
    func syncActiveCalendarGroup() {
        guard let index = calendarGroups.firstIndex(where: { $0.id == activeCalendarGroupID }),
              calendarGroups[index].hidden != hiddenSourceIDs else { return }
        calendarGroups[index].hidden = hiddenSourceIDs
    }

    /// Räumt verschwundene Kalender aus der Auswahl **und** aus jeder Gruppe — nach
    /// derselben Regel wie bisher (`hiddenAfterPrune`: nur bei vollem Lesezugriff).
    func pruneSources(found: Set<String>, eventsReadable: Bool, remindersReadable: Bool) {
        let prune = { (ids: Set<String>) in
            CalendarStore.hiddenAfterPrune(ids, found: found,
                                           eventsReadable: eventsReadable, remindersReadable: remindersReadable)
        }
        pruneHidden(to: prune(hiddenSourceIDs))
        let cleaned = calendarGroups.map { CalendarGroup(id: $0.id, name: $0.name, hidden: prune($0.hidden)) }
        if cleaned != calendarGroups { calendarGroups = cleaned }
    }

    /// Eine Zeile, höchstens 30 Zeichen: Der Name steht in der Fußleiste.
    nonisolated static func cleanGroupName(_ raw: String) -> String {
        let oneLine = raw.split(whereSeparator: \.isNewline).joined(separator: " ")
            .trimmingCharacters(in: .whitespaces)
        return String(oneLine.prefix(30))
    }

    /// Unlesbare oder fremde Daten ergeben „keine Gruppen“, nie einen Absturz.
    nonisolated static func decodeCalendarGroups(_ data: Data?) -> [CalendarGroup] {
        guard let data, let groups = try? JSONDecoder().decode([CalendarGroup].self, from: data) else { return [] }
        return Array(groups.prefix(maxCalendarGroups))
    }
}
