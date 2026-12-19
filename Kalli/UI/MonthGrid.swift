import SwiftUI

/// Welche Tage das Monatsraster zeigt — **eine** Stelle für Raster und Ladebereich.
///
/// Audit-Fund K-C1 (2026-09-27): `CalendarStore.load` lud „Monat ±7 Tage", das
/// Raster zeigt aber 42 Tage ab Wochenbeginn. Im September 2026 fehlten damit
/// 08.–11.10., im Februar 2027 08.–14.03.: sichtbare Tage ohne Punkt und mit
/// leerer Tagesliste. Zwei Formeln für dieselbe Frage laufen auseinander — also
/// eine.
enum MonthRaster {
    /// 6 Wochen × 7 Tage, fest — damit das Popover nicht in der Höhe springt.
    static let dayCount = 42

    /// Die 42 Tage ab Beginn der Woche, in der der Monat beginnt.
    static func days(for month: Date, calendar: Calendar) -> [Date] {
        guard let interval = calendar.dateInterval(of: .month, for: month),
              let firstWeek = calendar.dateInterval(of: .weekOfMonth, for: interval.start)
        else { return [] }

        var days: [Date] = []
        var cursor = firstWeek.start
        for _ in 0..<dayCount {
            days.append(cursor)
            cursor = calendar.date(byAdding: .day, value: 1, to: cursor) ?? cursor
        }
        return days
    }

    /// Vom ersten Rastertag 00:00 bis zum Tag nach dem letzten, 00:00.
    static func interval(for month: Date, calendar: Calendar) -> DateInterval? {
        let days = days(for: month, calendar: calendar)
        guard let first = days.first, let last = days.last,
              let end = calendar.date(byAdding: .day, value: 1, to: last) else { return nil }
        return DateInterval(start: first, end: end)
    }
}

/// Monatsraster. Immer sechs Zeilen, damit das Popover beim Monatswechsel nicht
/// in der Höhe springt.
struct MonthGrid: View {

    let month: Date
    @Binding var selection: Date
    let calendar: Calendar
    let showWeekNumbers: Bool
    var scale: Double = 1.0
    let hasItems: (Date) -> Bool
    /// Farbe der Tageszahl für hervorgehobene Wochentage, `nil` = normal.
    var highlight: (Date) -> Color? = { _ in nil }

    private var cellW: CGFloat { 44 * scale }
    private var cellH: CGFloat { 40 * scale }
    private var weekW: CGFloat { 30 * scale }

    private var weeks: [[Date]] {
        let days = MonthRaster.days(for: month, calendar: calendar)
        guard days.count == MonthRaster.dayCount else { return [] }
        return stride(from: 0, to: MonthRaster.dayCount, by: 7).map { Array(days[$0..<$0 + 7]) }
    }

    private var weekdaySymbols: [String] {
        let symbols = calendar.shortWeekdaySymbols
        let first = calendar.firstWeekday - 1
        return Array(symbols[first...] + symbols[..<first])
    }

    /// Pfeiltasten verschieben die Auswahl um einen Tag bzw. eine Woche, innerhalb der
    /// 42 sichtbaren Tage (Audit 2026-11-18: Raster war per Tastatur nicht bedienbar).
    private func move(_ direction: MoveCommandDirection) {
        let step: Int
        switch direction {
        case .left: step = -1
        case .right: step = 1
        case .up: step = -7
        case .down: step = 7
        @unknown default: return
        }
        let days = MonthRaster.days(for: month, calendar: calendar)
        guard let target = calendar.date(byAdding: .day, value: step, to: selection),
              days.contains(where: { calendar.isDate($0, inSameDayAs: target) }) else { return }
        selection = target
    }

    var body: some View {
        Grid(horizontalSpacing: 2, verticalSpacing: 2) {
            GridRow {
                if showWeekNumbers {
                    Text("KW")
                        .font(Theme.font(Theme.Size.weekNumber, scale))
                        .foregroundStyle(.tertiary)
                        .frame(width: weekW)
                }
                ForEach(weekdaySymbols, id: \.self) { symbol in
                    Text(symbol)
                        .font(Theme.font(Theme.Size.weekday, scale, weight: .medium))
                        .foregroundStyle(.secondary)
                        .frame(width: cellW)
                }
            }

            ForEach(Array(weeks.enumerated()), id: \.offset) { _, week in
                GridRow {
                    if showWeekNumbers, let first = week.first {
                        Text("\(calendar.component(.weekOfYear, from: first))")
                            .font(Theme.font(Theme.Size.weekNumber, scale))
                            .monospacedDigit()
                            .foregroundStyle(.tertiary)
                            .frame(width: weekW)
                    }
                    ForEach(week, id: \.self) { day in
                        DayCell(
                            day: day,
                            isToday: calendar.isDateInToday(day),
                            isSelected: calendar.isDate(day, inSameDayAs: selection),
                            isInMonth: calendar.isDate(day, equalTo: month, toGranularity: .month),
                            hasItems: hasItems(day),
                            highlight: highlight(day),
                            dayNumber: calendar.component(.day, from: day),
                            width: cellW, height: cellH, scale: scale
                        )
                        .onTapGesture { selection = day }
                        .contextMenu {
                            if Datewlr.isInstalled {
                                Button("In datewlr öffnen", systemImage: "calendar") { Datewlr.open(day: day) }
                            }
                        }
                        // VoiceOver: ein Tag ist eine auslösbare Schaltfläche mit Datum und Zustand.
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(Self.spoken(day, calendar: calendar,
                                                        isToday: calendar.isDateInToday(day)))
                        .accessibilityValue(hasItems(day) ? "Einträge vorhanden" : "")
                        .accessibilityAddTraits(calendar.isDate(day, inSameDayAs: selection)
                                                ? [.isButton, .isSelected] : .isButton)
                        .accessibilityAction { selection = day }
                    }
                }
            }
        }
        .focusable()
        .focusEffectDisabled()
        .onMoveCommand(perform: move)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Monat")
    }

    private static let spokenFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "de_DE")
        f.dateFormat = "EEEE, d. MMMM"
        return f
    }()

    static func spoken(_ day: Date, calendar: Calendar, isToday: Bool) -> String {
        spokenFormatter.calendar = calendar
        let text = spokenFormatter.string(from: day)
        return isToday ? "Heute, \(text)" : text
    }
}

private struct DayCell: View {
    let day: Date
    let isToday: Bool
    let isSelected: Bool
    let isInMonth: Bool
    let hasItems: Bool
    let highlight: Color?
    let dayNumber: Int
    let width: CGFloat
    let height: CGFloat
    let scale: Double

    var body: some View {
        VStack(spacing: 1) {
            Text("\(dayNumber)")
                                .font(Theme.font(Theme.Size.dayNumber, scale,
                                 weight: isToday ? .semibold : .regular))
                .monospacedDigit()
            // Kräftiger als zuvor: bei 3 pt und .quaternary war kaum zu sehen,
            // an welchen Tagen etwas steht.
            Circle()
                .frame(width: 4.5 * scale, height: 4.5 * scale)
                .opacity(hasItems ? 0.8 : 0)
        }
        .foregroundStyle(todayStyle)
        .frame(width: width, height: height)
        .background {
            // Heute = gefuellter Kreis mit Verlauf. Ein Kreis wirkt leichter
            // als eine Kachel und ist die Form, die Apple in Kalender und
            // Erinnerungen fuer "jetzt" verwendet.
            //
            // Markiert = Ring. Zwei Zustaende brauchen zwei Gestalten, nicht
            // dieselbe Farbe in zwei Helligkeiten.
            // Glas-Sprache: dieselbe leuchtende Akzent-Pille wie in den Einstellungen.
            if isToday {
                FamilyAccentPill(shape: Circle())
                    .frame(width: min(width, height) - 4 * scale,
                           height: min(width, height) - 4 * scale)
            } else if isSelected {
                Circle()
                    .fill(.primary.opacity(0.07))
                    .frame(width: min(width, height) - 4 * scale,
                           height: min(width, height) - 4 * scale)
            }
        }
        .overlay {
            if isSelected {
                Circle()
                    .strokeBorder(
                        isToday ? AnyShapeStyle(Color.white.opacity(0.85))
                                : AnyShapeStyle(Theme.accent.opacity(0.75)),
                        lineWidth: 1.6
                    )
                    .frame(width: min(width, height) - 4 * scale,
                           height: min(width, height) - 4 * scale)
            }
        }
        .contentShape(Rectangle())
    }

    /// Auf gefülltem Akzenthintergrund muss der Text weiß sein, sonst steht
    /// Blau auf Blau — deshalb schlägt „heute" auch die Hervorhebung.
    /// Hervorgehobene Tage außerhalb des Monats bleiben farbig, aber blass wie
    /// ihre Nachbarn.
    private var todayStyle: AnyShapeStyle {
        // Weiß auf `accentFill` (Pille der Glas-Sprache), gerechnet ≥ 4,6 : 1 in Hell und Dunkel.
        if isToday { return AnyShapeStyle(Color.white) }
        if let highlight { return AnyShapeStyle(highlight.opacity(isInMonth ? 1 : 0.35)) }
        return AnyShapeStyle(isInMonth ? AnyShapeStyle(.primary) : AnyShapeStyle(.quaternary))
    }

}
