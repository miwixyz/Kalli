import SwiftUI
import WidgetKit

/// Uhr im Punkti-Look (0.24.0, Michael 2026-12-01: Uhr, Wetter, Systemwerte in Kalli): LED-Ziffern Stunde und Minute,
/// außen 60 Punkte mit wandernder Sekunde. Vorlage: Punkti `ClockFaceView`. Keine Daten, kein Zugriff.
struct ClockWidget: Widget {
    static let kind = "KalliUhr"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: Self.kind, provider: ClockProvider()) { entry in
            ClockView(date: entry.date)
                .containerBackground(for: .widget) { PunktiGlassBackground() }
        }
        .configurationDisplayName("Uhr")
        .description("Uhrzeit mit wandernder Sekunde.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
        .contentMarginsDisabled()
    }
}

struct ClockEntry: TimelineEntry {
    let date: Date
}

struct ClockProvider: TimelineProvider {
    /// Ein Eintrag je Sekunde, fünf Minuten im Voraus; danach fordert das System neue an. Wie oft der Schreibtisch
    /// wirklich neu zeichnet, entscheidet macOS (bei Punkti gemessen: etwa alle 2 s).
    static let entryCount = 300

    func placeholder(in context: Context) -> ClockEntry { ClockEntry(date: Date()) }

    func getSnapshot(in context: Context, completion: @escaping @Sendable (ClockEntry) -> Void) {
        completion(ClockEntry(date: Date()))
    }

    func getTimeline(in context: Context, completion: @escaping @Sendable (Timeline<ClockEntry>) -> Void) {
        let start = Date(timeIntervalSinceReferenceDate: floor(Date().timeIntervalSinceReferenceDate))
        let entries = (0..<Self.entryCount).map { ClockEntry(date: start.addingTimeInterval(Double($0))) }
        completion(Timeline(entries: entries, policy: .atEnd))
    }
}

struct ClockView: View {
    let date: Date
    private let color = Color.white

    var body: some View {
        GeometryReader { geo in
            if geo.size.width > geo.size.height * 1.5 {
                // Mittel: Scheibe links, rechts Wochentag, Tag in LED-Ziffern, Monat und Kalenderwoche.
                HStack(spacing: 0) {
                    scheibe(geo.size.height)
                    datum(geo.size.height).frame(maxWidth: .infinity, alignment: .leading)
                }
            } else {
                scheibe(min(geo.size.width, geo.size.height))
                    .position(x: geo.size.width / 2, y: geo.size.height / 2)
            }
        }
        .accessibilityElement()
        .accessibilityLabel(Text(date, style: .time))
    }

    private static let wochentag: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "de_DE")
        f.dateFormat = "EEEE"
        return f
    }()

    private static let monat: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "de_DE")
        f.dateFormat = "LLLL yyyy"
        return f
    }()

    private func datum(_ h: CGFloat) -> some View {
        let kal = Calendar(identifier: .iso8601)
        let tag = Calendar.current.component(.day, from: date)
        return VStack(alignment: .leading, spacing: h * 0.05) {
            Text(verbatim: Self.wochentag.string(from: date).uppercased())
                .font(.system(size: h * 0.09, weight: .semibold, design: .monospaced))
                .tracking(h * 0.01)
                .foregroundStyle(color.opacity(0.85))
            HStack(spacing: h * 0.025) {
                PunktiSegmentDigit(digit: tag / 10, color: color).frame(width: h * 0.13, height: h * 0.24)
                PunktiSegmentDigit(digit: tag % 10, color: color).frame(width: h * 0.13, height: h * 0.24)
            }
            Text(verbatim: Self.monat.string(from: date).uppercased())
                .font(.system(size: h * 0.075, weight: .medium, design: .monospaced))
                .foregroundStyle(color.opacity(0.7))
            Text(verbatim: "KW \(kal.component(.weekOfYear, from: date))")
                .font(.system(size: h * 0.075, weight: .medium, design: .monospaced))
                .foregroundStyle(color.opacity(0.55))
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
    }

    private func scheibe(_ s: CGFloat) -> some View {
        Group {
            let teile = Calendar.current.dateComponents([.hour, .minute, .second], from: date)
            ZStack {
                PunktiGlassDisc().frame(width: s * 0.76, height: s * 0.76)
                PunktiDotRing(position: Double(teile.second ?? 0), color: color, count: 60, emphasisEvery: 5,
                              tailLength: 12, filledBefore: false)
                HStack(spacing: s * 0.02) {
                    ziffern(teile.hour ?? 0, s)
                    VStack(spacing: s * 0.06) {
                        Circle().frame(width: s * 0.022, height: s * 0.022)
                        Circle().frame(width: s * 0.022, height: s * 0.022)
                    }
                    .foregroundStyle(color.opacity(0.9))
                    ziffern(teile.minute ?? 0, s)
                }
            }
            .frame(width: s, height: s)
        }
    }

    private func ziffern(_ wert: Int, _ s: CGFloat) -> some View {
        HStack(spacing: s * 0.025) {
            PunktiSegmentDigit(digit: wert / 10, color: color).frame(width: s * 0.115, height: s * 0.215)
            PunktiSegmentDigit(digit: wert % 10, color: color).frame(width: s * 0.115, height: s * 0.215)
        }
    }
}
