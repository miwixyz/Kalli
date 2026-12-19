import Foundation
import Observation

/// Einstellungen. Bewusst schmal — was hier landet, muss jemand pflegen.
@MainActor
@Observable
final class Preferences {

    private enum Key {
        static let hidden = "hiddenSourceIDs"
        static let calendarGroups = "calendarGroups"
        static let activeCalendarGroup = "activeCalendarGroupID"
        static let showIcon = "showIconInMenuBar"
        static let showDate = "showDateInMenuBar"
        static let showNextEvent = "showNextEventInMenuBar"
        static let nextEventWidth = "nextEventMaxChars"
        static let dateFormat = "menuBarDateFormat"
        static let showWeekNumbers = "showWeekNumbers"
        static let showCompleted = "showCompletedReminders"
        static let hidePast = "hidePastEvents"
        static let textSize = "textSizeStep"
        static let showProgress = "showRunningProgress"
        static let showUpcoming = "showUpcomingBanner"
        static let upcomingLead = "upcomingLeadMinutes"
        static let menuBarLead = "menuBarLeadMinutes"
        static let notifyNext = "notifyBeforeNextEvent"
        static let flashNext = "flashNextEventInMenuBar"
        static let alertLead = "alertLeadMinutes"
        static let fullScreen = "fullScreenBeforeEvent"
        static let fullScreenLead = "fullScreenLeadMinutes"
        static let fullScreenScreens = "fullScreenScreens"
        static let fullScreenSound = "fullScreenSound"
        static let zeitSound = "zeitSound"
        static let appearance = "appearanceMode"
        static let weekdayHighlights = "weekdayHighlights"
        static let collapsedGroups = "collapsedAgendaGroups"
        static let groupOrder = "agendaGroupOrder"
        static let deskPad = "deskPadEnabled"
        static let deskPadStyle = "deskPadStyle"
        static let taskDigest = "taskDigestEnabled"
        static let taskDigestHour = "taskDigestHour"
    }

    private let defaults: UserDefaults

    /// Zugeklappte Gruppen der Tagesliste (0.10.0, Michael 2026-10-21): „Ganztägig" und
    /// „Aufgaben". Bleibt über das Schließen des Popovers und Neustarts hinweg.
    var collapsedGroups: Set<AgendaGroupKind> {
        didSet { defaults.set(collapsedGroups.map(\.rawValue).sorted(), forKey: Key.collapsedGroups) }
    }

    /// Reihenfolge der Gruppen in der Tagesliste (0.10.0, Michael 2026-10-21: „Aufgaben soll oben
    /// stehen, bzw. in den Einstellungen die Reihenfolge anpassen“). Ab Werk Aufgaben zuerst.
    var agendaOrder: [AgendaGroupKind] {
        didSet { defaults.set(agendaOrder.map(\.rawValue), forKey: Key.groupOrder) }
    }

    /// Eine Gruppe um `offset` Plätze verschieben (−1 = nach oben). Am Rand passiert nichts.
    func moveGroup(_ group: AgendaGroupKind, by offset: Int) {
        agendaOrder = AgendaGroupKind.moved(group, by: offset, in: agendaOrder)
    }

    func toggleCollapsed(_ group: AgendaGroupKind) {
        if collapsedGroups.contains(group) { collapsedGroups.remove(group) } else { collapsedGroups.insert(group) }
    }

    /// IDs ausgeblendeter Kalender und Erinnerungslisten.
    var hiddenSourceIDs: Set<String> {
        didSet { defaults.set(Array(hiddenSourceIDs), forKey: Key.hidden) }
    }

    /// Kalendergruppen (0.25.0), Logik in `CalendarGroups.swift`.
    var calendarGroups: [CalendarGroup] {
        didSet { defaults.set(try? JSONEncoder().encode(calendarGroups), forKey: Key.calendarGroups) }
    }

    /// Aktive Gruppe, `nil` = keine.
    var activeCalendarGroupID: String? {
        didSet { defaults.set(activeCalendarGroupID, forKey: Key.activeCalendarGroup) }
    }

    /// Kallis Kopf-Silhouette in der Leiste. Ab Werk an: Sie ist das
    /// Wiedererkennungszeichen der App und als Familie zu Tippi lesbar —
    /// nicht bloß eine Wiederholung des Datums.
    var showIconInMenuBar: Bool {
        didSet { defaults.set(showIconInMenuBar, forKey: Key.showIcon) }
    }

    /// Datumstext neben dem Symbol. Aus = nur das Kalenderblatt mit der Tageszahl,
    /// das schmalste sinnvolle Erscheinungsbild.
    var showDateInMenuBar: Bool {
        didSet { defaults.set(showDateInMenuBar, forKey: Key.showDate) }
    }

    var showNextEventInMenuBar: Bool {
        didSet { defaults.set(showNextEventInMenuBar, forKey: Key.showNextEvent) }
    }

    /// Ab wie vielen Zeichen der Titel des nächsten Termins gekürzt wird.
    /// Ohne Deckel springt die Breite der Menüleiste bei jedem Terminwechsel.
    var nextEventMaxChars: Int {
        didSet { defaults.set(nextEventMaxChars, forKey: Key.nextEventWidth) }
    }

    var menuBarDateFormat: String {
        didSet { defaults.set(menuBarDateFormat, forKey: Key.dateFormat) }
    }

    var showWeekNumbers: Bool {
        didSet { defaults.set(showWeekNumbers, forKey: Key.showWeekNumbers) }
    }

    var showCompletedReminders: Bool {
        didSet { defaults.set(showCompletedReminders, forKey: Key.showCompleted) }
    }

    /// Schriftgroesse als Stufe 0…4, Standard 2 (= Systemgroesse).
    ///
    /// Bewusst eine Stufe und kein Punktwert: Die App nutzt durchgehend
    /// semantische Schriften (.caption, .callout, .headline). Die skaliert
    /// SwiftUI ueber `dynamicTypeSize` konsistent mit — ein eigener Punktwert
    /// je Textstelle waere fuenfzig Zahlen, die auseinanderlaufen.
    var textSizeStep: Int {
        didSet { defaults.set(textSizeStep, forKey: Key.textSize) }
    }

    /// Faktor fuer alles, was NICHT Text ist: Zellen, Breiten, Abstaende.
    /// Ohne ihn waechst die Schrift und das Raster bleibt stehen.
    var layoutScale: Double {
        switch textSizeStep {
        case 0: 0.80
        case 1: 0.90
        case 3: 1.18
        case 4: 1.40
        default: 1.0
        }
    }

    /// Bereits beendete Termine des heutigen Tages ausblenden.
    ///
    /// **Gespeichert wird weiter diese negative Form**, obwohl die Oberfläche
    /// seit 0.2.1 positiv fragt („anzeigen"). Ein Umbenennen des Schlüssels
    /// hätte bei jedem bestehenden Nutzer die Einstellung still umgedeutet:
    /// Wer „ausblenden" angehakt hatte, hätte plötzlich alles gesehen. Eine
    /// Umbenennung, die Verhalten ändert, ist keine Umbenennung.
    var hidePastEvents: Bool {
        didSet { defaults.set(hidePastEvents, forKey: Key.hidePast) }
    }

    /// Dieselbe Einstellung, positiv gelesen — das ist die Form, die die
    /// Oberfläche zeigt.
    ///
    /// Apples HIG rät von negativ formulierten Ankreuzfeldern ab: „ausblenden"
    /// plus Häkchen ist eine doppelte Negation, die man bei jedem Blick neu
    /// übersetzt. Angekreuzt = sichtbar muss man nicht lesen, das versteht man.
    /// Nebenan stand „Erledigte Erinnerungen **anzeigen**" — zwei
    /// Ankreuzfelder untereinander mit umgekehrter Logik. (Befund von Michael,
    /// 2026-09-22.)
    var showPastEvents: Bool {
        get { !hidePastEvents }
        set { hidePastEvents = !newValue }
    }

    /// Fortschritt des laufenden Termins — in der Leiste und im Popover.
    var showRunningProgress: Bool {
        didSet { defaults.set(showRunningProgress, forKey: Key.showProgress) }
    }

    /// Auffälliger Hinweis auf den nächsten Termin, oben im Popover.
    var showUpcomingBanner: Bool {
        didSet { defaults.set(showUpcomingBanner, forKey: Key.showUpcoming) }
    }

    /// Ab wann der nächste Termin in der Menüleiste auftaucht (Minuten).
    ///
    /// Bewusst ein **eigener** Wert, nicht derselbe wie für den Popover-Hinweis:
    /// Die Leiste ist immer sichtbar und muss knapp bleiben — dort stört ein
    /// Termin, der erst in fünf Stunden beginnt. Das Popover sieht man nur,
    /// wenn man es öffnet; dort darf der Hinweis früher erscheinen.
    var menuBarLeadMinutes: Int {
        didSet { defaults.set(menuBarLeadMinutes, forKey: Key.menuBarLead) }
    }

    /// Wie lange vorher der Hinweis erscheint.
    var upcomingLeadMinutes: Int {
        didSet { defaults.set(upcomingLeadMinutes, forKey: Key.upcomingLead) }
    }

    /// Systemmitteilung vor dem nächsten Termin.
    ///
    /// **Ab Werk aus.** Eine Mitteilung ist eine Unterbrechung — die erteilt
    /// man, die erbt man nicht. Gleiche Haltung wie bei Tippis Bildschirm-OCR:
    /// Was von sich aus in den Tag hineinredet, wird eingeschaltet, nicht
    /// vorausgesetzt.
    var notifyBeforeNextEvent: Bool {
        didSet { defaults.set(notifyBeforeNextEvent, forKey: Key.notifyNext) }
    }

    /// Puls in der Menüleiste vor dem nächsten Termin. Ab Werk aus.
    var flashNextEventInMenuBar: Bool {
        didSet { defaults.set(flashNextEventInMenuBar, forKey: Key.flashNext) }
    }

    /// Vorlauf für **beide** prominenten Hinweise — Mitteilung und Puls.
    ///
    /// Bewusst EIN Wert für beide: Zwei Vorlaufzeiten für dieselbe Frage
    /// („wann soll ich Bescheid bekommen?") wären zwei Zahlen, die
    /// auseinanderlaufen. Getrennt sind die Kanäle, nicht der Zeitpunkt.
    var alertLeadMinutes: Int {
        didSet { defaults.set(alertLeadMinutes, forKey: Key.alertLead) }
    }

    /// Vollbild-Hinweis vor Terminen (wie „In Your Face"). Ab Werk aus, aus demselben
    /// Grund wie die Mitteilung: Eine Unterbrechung wird eingeschaltet, nicht vorausgesetzt.
    ///
    /// Gilt für **alle** Termine mit Uhrzeit, auch mit eigenem Kalender-Alarm
    /// (entschieden mit Michael, 2026-09-29). Der Vollbild-Hinweis ist ein anderer
    /// Kanal als eine Mitteilung, und gerade wichtige Termine tragen meist einen Alarm.
    var fullScreenBeforeEvent: Bool {
        didSet { defaults.set(fullScreenBeforeEvent, forKey: Key.fullScreen) }
    }

    /// Termine in datewlr statt Apple Kalender öffnen (Michael 2026-12-19). Ab Werk an, wirkt nur,
    /// wenn datewlr installiert ist; der Schalter steht deshalb auch nur dann in den Einstellungen.
    var openInDatewlr: Bool {
        didSet { defaults.set(openInDatewlr, forKey: Datewlr.prefKey) }
    }

    /// Tagesblatt auf dem Schreibtisch (0.14.0, Michael 2026-11-15). Ab Werk aus: Ein zweites
    /// Fenster wird eingeschaltet, nicht vorausgesetzt — Kalli bleibt sonst, was es war.
    var deskPadEnabled: Bool {
        didSet { defaults.set(deskPadEnabled, forKey: Key.deskPad) }
    }

    /// Aussehen des Tagesblatts (Michael 2026-11-15: das Papierblatt gefällt ihm besser).
    var deskPadStyle: DeskPadStyle {
        didSet { defaults.set(deskPadStyle.rawValue, forKey: Key.deskPadStyle) }
    }

    /// Tägliches Pop-up mit den heute fälligen Aufgaben (0.15.0, Michael 2026-11-17), siehe
    /// `TaskDigest`. Ab Werk aus: Eine Unterbrechung wird eingeschaltet, nicht vorausgesetzt.
    var taskDigestEnabled: Bool {
        didSet { defaults.set(taskDigestEnabled, forKey: Key.taskDigest) }
    }

    /// Volle Stunde (0–23), zu der das Aufgaben-Pop-up erscheint. Ab Werk 9 Uhr.
    var taskDigestHour: Int {
        didSet { defaults.set(taskDigestHour, forKey: Key.taskDigestHour) }
    }

    /// Eigener Vorlauf für den Vollbild-Hinweis (0 = zum Beginn). Bewusst getrennt von
    /// `alertLeadMinutes`: Die Mitteilung warnt vor, der Vollbild-Hinweis holt einen
    /// kurz vor Beginn aus der Arbeit (entschieden mit Michael, 2026-09-29).
    var fullScreenLeadMinutes: Int {
        didSet { defaults.set(fullScreenLeadMinutes, forKey: Key.fullScreenLead) }
    }

    /// Bildschirme für den Vollbild-Hinweis. Ab Werk alle — so verhielt sich Kalli bis 0.7.0.
    var fullScreenScreens: FullScreenScreens {
        didSet { defaults.set(fullScreenScreens.rawValue, forKey: Key.fullScreenScreens) }
    }

    /// Ton beim Starten und Stoppen der Zeiterfassung per Knopf (0.21.0). Ab Werk aus.
    var zeitSound: Bool {
        didSet { defaults.set(zeitSound, forKey: Key.zeitSound) }
    }

    /// „Ton zum Hinweis" (App-Familie, 2026-11-26): Kallis Ton (Blatt-Schnippen, 0,24 s), wenn
    /// der Vollbild-Hinweis erscheint. Ab Werk aus: Ein Ton ist eine Änderung, die man bemerkt.
    var fullScreenSound: Bool {
        didSet { defaults.set(fullScreenSound, forKey: Key.fullScreenSound) }
    }

    /// Hell/Dunkel/System. Ab Werk System. Angewendet wird es in `AppearanceMode.apply()`.
    var appearanceMode: AppearanceMode {
        didSet { defaults.set(appearanceMode.rawValue, forKey: Key.appearance) }
    }

    /// Hervorgehobene Wochentage: Wochentag (1 = Sonntag … 7 = Samstag, wie
    /// `Calendar.component(.weekday)`) → Farbe. Ab Werk leer = keine Hervorhebung.
    ///
    /// Gespeichert als `[String: String]`, weil UserDefaults keine Int-Schlüssel kennt.
    var weekdayHighlights: [Int: HighlightColor] {
        didSet {
            let stored = Dictionary(uniqueKeysWithValues:
                weekdayHighlights.map { (String($0.key), $0.value.rawValue) })
            defaults.set(stored, forKey: Key.weekdayHighlights)
        }
    }

    /// Farbe für einen Tag, `nil` = nicht hervorgehoben.
    func highlight(for day: Date, calendar: Calendar) -> HighlightColor? {
        weekdayHighlights[calendar.component(.weekday, from: day)]
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        hiddenSourceIDs = Set(defaults.stringArray(forKey: Key.hidden) ?? [])
        let groups = Self.decodeCalendarGroups(defaults.data(forKey: Key.calendarGroups))
        calendarGroups = groups
        let storedActive = defaults.string(forKey: Key.activeCalendarGroup)
        activeCalendarGroupID = groups.contains { $0.id == storedActive } ? storedActive : nil
        collapsedGroups = Set((defaults.stringArray(forKey: Key.collapsedGroups) ?? [])
            .compactMap(AgendaGroupKind.init(rawValue:)))
        agendaOrder = AgendaGroupKind.normalized(
            (defaults.stringArray(forKey: Key.groupOrder) ?? []).compactMap(AgendaGroupKind.init(rawValue:)))
        showIconInMenuBar = defaults.object(forKey: Key.showIcon) as? Bool ?? true
        showDateInMenuBar = defaults.object(forKey: Key.showDate) as? Bool ?? true
        showNextEventInMenuBar = defaults.object(forKey: Key.showNextEvent) as? Bool ?? true
        nextEventMaxChars = defaults.object(forKey: Key.nextEventWidth) as? Int ?? 22
        menuBarDateFormat = defaults.string(forKey: Key.dateFormat) ?? "EEE d. MMM"
        showWeekNumbers = defaults.object(forKey: Key.showWeekNumbers) as? Bool ?? true
        showCompletedReminders = defaults.object(forKey: Key.showCompleted) as? Bool ?? false
        hidePastEvents = defaults.object(forKey: Key.hidePast) as? Bool ?? false
        textSizeStep = defaults.object(forKey: Key.textSize) as? Int ?? 2
        showRunningProgress = defaults.object(forKey: Key.showProgress) as? Bool ?? true
        showUpcomingBanner = defaults.object(forKey: Key.showUpcoming) as? Bool ?? true
        upcomingLeadMinutes = defaults.object(forKey: Key.upcomingLead) as? Int ?? 60
        menuBarLeadMinutes = defaults.object(forKey: Key.menuBarLead) as? Int ?? 60
        notifyBeforeNextEvent = defaults.object(forKey: Key.notifyNext) as? Bool ?? false
        flashNextEventInMenuBar = defaults.object(forKey: Key.flashNext) as? Bool ?? false
        alertLeadMinutes = defaults.object(forKey: Key.alertLead) as? Int ?? 10
        fullScreenBeforeEvent = defaults.object(forKey: Key.fullScreen) as? Bool ?? false
        deskPadEnabled = defaults.object(forKey: Key.deskPad) as? Bool ?? false
        openInDatewlr = defaults.object(forKey: Datewlr.prefKey) as? Bool ?? true
        deskPadStyle = DeskPadStyle(rawValue: defaults.object(forKey: Key.deskPadStyle) as? Int ?? 0) ?? .paper
        fullScreenLeadMinutes = defaults.object(forKey: Key.fullScreenLead) as? Int ?? 1
        taskDigestEnabled = defaults.object(forKey: Key.taskDigest) as? Bool ?? false
        taskDigestHour = defaults.object(forKey: Key.taskDigestHour) as? Int ?? 9
        fullScreenScreens = FullScreenScreens(
            rawValue: defaults.object(forKey: Key.fullScreenScreens) as? Int ?? 0
        ) ?? .all
        fullScreenSound = defaults.object(forKey: Key.fullScreenSound) as? Bool ?? false
        zeitSound = defaults.object(forKey: Key.zeitSound) as? Bool ?? false
        appearanceMode = AppearanceMode(
            rawValue: defaults.object(forKey: Key.appearance) as? Int ?? 0
        ) ?? .system
        // Unbekannte Farben oder Wochentage (z. B. aus einer neueren Version) still
        // überspringen — sie sind keine Hervorhebung, die diese Version zeigen kann.
        let storedHighlights = defaults.dictionary(forKey: Key.weekdayHighlights) as? [String: String] ?? [:]
        weekdayHighlights = storedHighlights.reduce(into: [:]) { result, entry in
            if let weekday = Int(entry.key), (1...7).contains(weekday),
               let color = HighlightColor(rawValue: entry.value) {
                result[weekday] = color
            }
        }
    }

    /// Ohne Symbol UND ohne Datum wäre der Eintrag leer — und damit unsichtbar.
    /// Die App liefe weiter, wäre aber nicht mehr auffindbar. Genau das ist am
    /// 2026-09-21 passiert, bevor es das Symbol gab.
    ///
    /// Nur die Schalter-Sicht (für den Hinweis in den Einstellungen). Den Fall
    /// „Schalter an, Text trotzdem leer" fängt `MenuBarLabel.showsIcon`.
    var menuBarWouldBeEmpty: Bool { !showIconInMenuBar && !showDateInMenuBar }

    func isHidden(_ id: String) -> Bool { hiddenSourceIDs.contains(id) }

    func setHidden(_ hidden: Bool, for id: String) {
        if hidden { hiddenSourceIDs.insert(id) } else { hiddenSourceIDs.remove(id) }
        syncActiveCalendarGroup()
    }

    /// Entfernt IDs von Kalendern, die es nicht mehr gibt.
    ///
    /// Ohne das wächst die Liste still weiter: Ein gelöschter Google-Kalender
    /// bliebe für immer als ausgeblendet vermerkt, und käme er je zurück, wäre
    /// er unsichtbar, ohne dass jemand weiß warum.
    func pruneHidden(to existing: Set<String>) {
        let cleaned = hiddenSourceIDs.intersection(existing)
        if cleaned != hiddenSourceIDs { hiddenSourceIDs = cleaned }
    }
}

/// Aussehen des Tagesblatts auf dem Schreibtisch.
enum DeskPadStyle: Int, CaseIterable, Identifiable, Sendable {
    case paper = 0
    case glass = 1
    /// Glas-Look der Punkti-Widgets (2026-11-26).
    case punkti = 2

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .paper: "Papierblatt"
        case .glass: "Glas"
        case .punkti: "Punkti"
        }
    }

    /// Fenstergröße vor der Skalierung mit der Textgröße. Das Papierblatt trägt 24 pt Rand
    /// für den Schatten, den SwiftUI selbst zeichnet (das Fenster hat keinen).
    var windowSize: CGSize {
        switch self {
        case .paper: CGSize(width: 388, height: 628)
        case .glass: CGSize(width: 320, height: 460)
        case .punkti: CGSize(width: 360, height: 580)
        }
    }
}
