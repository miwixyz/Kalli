import AppIntents
import SwiftUI
import WidgetKit

@main
struct KalliWidgets: WidgetBundle {
    var body: some Widget {
        DayPageWidget()
        TimerWidget()
        ClockWidget()
        WeatherWidget()
        SystemWidget()
    }
}

/// Das Tagesblatt als Widget (Michael 2026-11-26: „optional ein Widget“, „Design wie Punkti“):
/// Glasscheibe mit Tagesring und LED-Tageszahl, darunter bzw. daneben die Termine und Aufgaben
/// von heute, in Groß dazu das Monatsraster. Nur anzeigend, ohne Blättern und Abhaken.
struct DayPageWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "KalliTagesblatt", provider: DayPageProvider()) { entry in
            DayPageView(entry: entry)
        }
        .configurationDisplayName("Tagesblatt")
        .description("Heute mit Terminen und Aufgaben, im Glas-Look.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
        .contentMarginsDisabled()
    }
}

struct DayPageView: View {
    let entry: DayPageEntry
    @Environment(\.widgetFamily) private var family

    private let color = Color.white
    private let calendar = Calendar.current

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            let pad = min(w, h) * 0.07
            switch family {
            case .systemSmall:
                PunktiDayDisc(date: entry.date, footer: footer, color: color)
            case .systemMedium:
                HStack(spacing: 0) {
                    PunktiDayDisc(date: entry.date, footer: footer, color: color).frame(width: h, height: h)
                    rows(count: 3, width: w - h - pad, height: h - 2 * pad)
                        .padding(.vertical, pad)
                        .padding(.trailing, pad)
                }
            default:
                // Groß (Michael 2026-12-01): drei Terminzeilen („mindestens drei“, 0.24.0), darunter die nächsten
                // drei Aufgaben aus Erinnerungen — auch überfällige, kommende und solche ohne Datum.
                let gap = pad * 0.5, top = h * 0.28, rowsH = h * 0.29
                VStack(spacing: gap) {
                    HStack(spacing: pad) {
                        PunktiDayDisc(date: entry.date, footer: footer, color: color)
                            .frame(width: top, height: top)
                        PunktiMonthGrid(date: entry.date, color: color)
                            .frame(maxWidth: .infinity)
                            .frame(height: top * 0.92)
                    }
                    rows(count: 3, width: w - 2 * pad, height: rowsH, items: shownEvents)
                    taskList(width: w - 2 * pad, height: h - 2 * pad - top - rowsH - 2 * gap)
                }
                .padding(pad)
                .frame(width: w, height: h, alignment: .top)
            }
        }
        .containerBackground(for: .widget) { PunktiGlassBackground() }
        // Klick öffnet Apple Kalender am heutigen Tag (über Kalli, siehe CalendarToday).
        .widgetURL(URL(string: "kalli://kalender-heute"))
    }

    /// Zeile unter der Tageszahl: Monat und, was heute ansteht.
    private var footer: String {
        PunktiDayDisc.footer(for: entry.date,
                             openCount: entry.hasAccess ? entry.items.filter { !$0.isCompleted }.count : nil)
    }

    /// Was in die Zeilen kommt: laufende und kommende Termine nach Uhrzeit, dann Aufgaben, dann
    /// Ganztägiges. Vorbei ist vorbei — dafür ist im Widget kein Platz.
    private var shown: [AgendaItem] {
        let open = entry.items.filter { !$0.isCompleted }
        let timed = open.filter { !$0.isReminder && !$0.isAllDay && !$0.isOver(at: entry.date) }
        return timed + open.filter(\.isReminder) + open.filter { $0.isAllDay && !$0.isReminder }
    }

    /// Groß: Aufgaben stehen im eigenen Block, die Zeilen zeigen nur Termine (sonst doppelt).
    private var shownEvents: [AgendaItem] { shown.filter { !$0.isReminder } }

    @ViewBuilder
    private func rows(count: Int, width: CGFloat, height: CGFloat, items: [AgendaItem]? = nil) -> some View {
        let list = items ?? shown
        let gap = height * 0.05
        let rowH = (height - gap * CGFloat(count - 1)) / CGFloat(count)
        if !entry.hasAccess {
            message(["KALENDER-ZUGRIFF", "IN KALLI ERLAUBEN"], rowH)
        } else if list.isEmpty {
            message(["HEUTE NICHTS", "MEHR GEPLANT"], rowH)
        } else {
            let visible = Array(list.prefix(count))
            let more = list.count - visible.count
            VStack(spacing: gap) {
                ForEach(Array(visible.enumerated()), id: \.offset) { index, item in
                    let row = PunktiDayRow(item: item, now: entry.date, color: color,
                                           extra: index == visible.count - 1 && more > 0 ? "+\(more)" : nil)
                        .frame(width: width, height: rowH)
                    if item.isReminder {
                        row
                    } else {
                        // Klick auf einen Termin: Woche mit dem Termin in Apple Kalender (K4).
                        // Ausdrückliche Klickfläche: Die Zeile zeichnet mit GeometryReader, ohne `contentShape` fiel der
                        // Klick durch auf den Widget-Hintergrund (gemessen 01.12.: „Kalender auf heute“ statt Termin).
                        Button(intent: TerminZeigenIntent(termin: item.id)) { row.contentShape(Rectangle()) }
                            .buttonStyle(.plain)
                    }
                }
                ForEach(0..<(count - visible.count), id: \.self) { _ in Color.clear.frame(height: rowH) }
            }
        }
    }

    /// Die nächsten drei offenen Aufgaben: Kopfzeile „AUFGABEN“, dann je Zeile Kreis, Titel und
    /// rechts die Fälligkeit (`NextTasks.dueLabel`). Überfälliges hebt sich durch volle Deckkraft ab.
    @ViewBuilder
    private func taskList(width: CGFloat, height: CGFloat) -> some View {
        let lineH = height / 4
        let font = lineH * 0.5
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .bottom) {
                Text(verbatim: "AUFGABEN")
                    .font(.system(size: lineH * 0.4, weight: .semibold, design: .monospaced))
                    .tracking(lineH * 0.04)
                    .foregroundStyle(color.opacity(0.7))
                Spacer()
                // Plus: Kalli öffnet seine Eingabezeile (Titel, Tag, Uhrzeit, Dringend). Text geht im Widget nicht.
                Button(intent: AufgabeNeuIntent()) {
                    Image(systemName: "plus")
                        .font(.system(size: lineH * 0.5, weight: .bold))
                        .foregroundStyle(color)
                        .frame(width: lineH * 0.95, height: lineH * 0.95)
                        .background(Circle().fill(color.opacity(0.14)))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text(verbatim: "Neue Aufgabe"))
            }
            .padding(.horizontal, lineH * 0.3)
            .frame(width: width, height: lineH, alignment: .bottom)
            if entry.hasAccess, entry.tasks.isEmpty {
                Text(verbatim: "KEINE OFFENEN AUFGABEN")
                    .font(.system(size: lineH * 0.38, weight: .medium, design: .monospaced))
                    .foregroundStyle(color.opacity(0.6))
                    .frame(height: lineH)
            }
            ForEach(entry.tasks.prefix(3), id: \.id) { task in
                let due = NextTasks.dueLabel(task, now: entry.date)
                HStack(spacing: lineH * 0.3) {
                    // Abhaken: Kalli hakt in Apple Erinnerungen ab und liest nach (K4).
                    Button(intent: AufgabeErledigtIntent(aufgabe: task.id)) {
                        Image(systemName: "circle")
                            .font(.system(size: font * 0.85, weight: .bold))
                            .foregroundStyle(color.opacity(0.8))
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(Text(verbatim: "Abhaken"))
                    Text(verbatim: task.title.isEmpty ? "OHNE TITEL" : task.title)
                        .font(.system(size: font, weight: .medium, design: .rounded))
                        .foregroundStyle(color)
                        .lineLimit(1)
                        .truncationMode(.tail)
                    Spacer(minLength: lineH * 0.2)
                    Text(verbatim: due)
                        .font(.system(size: font * 0.72, weight: .semibold, design: .monospaced))
                        .foregroundStyle(color.opacity(due == "ÜBERFÄLLIG" ? 1 : 0.7))
                        .lineLimit(1)
                        .fixedSize()
                }
                .padding(.horizontal, lineH * 0.3)
                .frame(width: width, height: lineH)
            }
        }
        .frame(width: width, height: height, alignment: .top)
    }

    private func message(_ lines: [String], _ rowH: CGFloat) -> some View {
        VStack(spacing: rowH * 0.1) {
            ForEach(lines, id: \.self) { line in
                Text(verbatim: line)
                    .font(.system(size: rowH * 0.26, weight: .medium, design: .monospaced))
                    .tracking(rowH * 0.03)
                    .foregroundStyle(color.opacity(line == lines[0] ? 0.85 : 0.6))
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
