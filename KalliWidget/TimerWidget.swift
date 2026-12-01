import AppIntents
import SwiftUI
import WidgetKit

/// Timer-Widget für die Zeiterfassung (Michael 2026-12-01): laufendes Projekt mit mitlaufender Zeit, Pause/Weiter
/// und Stopp; in Mittel dazu die zuletzt genutzten Projekte zum Starten und die Summe von heute. Daten aus der
/// App-Group (`ZeitStatus`), Bedienung über `WidgetIntents` (K4).
struct TimerWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: ZeitStatus.widgetKind, provider: TimerProvider()) { entry in
            TimerView(entry: entry)
        }
        .configurationDisplayName("Zeiterfassung")
        .description("Arbeitszeit starten, pausieren und stoppen.")
        .supportedFamilies([.systemSmall, .systemMedium])
        .contentMarginsDisabled()
    }
}

struct TimerEntry: TimelineEntry {
    let date: Date
    /// `nil`: Kalli hat noch keinen Stand geschrieben (Kalli läuft nicht oder ist zu alt).
    let status: ZeitStatus?

    static let sample: TimerEntry = {
        var s = ZeitStatus()
        let p = ZeitStatus.Projekt(id: UUID(), name: "Projekt", farbe: "5E9EFF")
        s.aktiv = p
        s.start = Date().addingTimeInterval(-4500)
        s.heuteGebucht = 7200
        s.zuletzt = [p]
        return TimerEntry(date: Date(), status: s)
    }()
}

struct TimerProvider: TimelineProvider {
    func placeholder(in context: Context) -> TimerEntry { .sample }

    func getSnapshot(in context: Context, completion: @escaping @Sendable (TimerEntry) -> Void) {
        completion(context.isPreview ? .sample : TimerEntry(date: Date(), status: ZeitStatus.lesen()))
    }

    /// Ein Eintrag genügt: Die Zeit läuft im Widget selbst mit (`Text(timerInterval:)`). Kalli lädt bei jeder
    /// Änderung neu; um Mitternacht neu, damit „heute“ stimmt.
    func getTimeline(in context: Context, completion: @escaping @Sendable (Timeline<TimerEntry>) -> Void) {
        let now = Date()
        let calendar = Calendar.current
        let midnight = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: now)) ?? now.addingTimeInterval(3600)
        completion(Timeline(entries: [TimerEntry(date: now, status: ZeitStatus.lesen())], policy: .after(midnight)))
    }
}

struct TimerView: View {
    let entry: TimerEntry
    @Environment(\.widgetFamily) private var family
    private let color = Color.white

    var body: some View {
        GeometryReader { geo in
            let h = geo.size.height
            let pad = h * (family == .systemSmall ? 0.09 : 0.1)
            Group {
                if family == .systemMedium {
                    HStack(spacing: pad) {
                        haupt(h: h - 2 * pad).frame(width: h - 2 * pad)
                        projekte(h: h - 2 * pad)
                    }
                } else {
                    haupt(h: h - 2 * pad)
                }
            }
            .padding(pad)
        }
        .containerBackground(for: .widget) { PunktiGlassBackground() }
    }

    /// Steht der Status noch vom Vortag (Widget lädt um Mitternacht neu, Kalli schreibt erst bei der nächsten
    /// Änderung), zählt „heute“ ab null.
    private var status: ZeitStatus? {
        guard var s = entry.status else { return nil }
        if !Calendar.current.isDate(s.stand, inSameDayAs: entry.date) { s.heuteGebucht = 0 }
        return s
    }

    @ViewBuilder
    private func haupt(h: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: h * 0.05) {
            Text(verbatim: status?.aktiv == nil ? "ZEIT" : (status?.pauseSeit == nil ? "LÄUFT" : "PAUSE"))
                .font(.system(size: h * 0.09, weight: .semibold, design: .monospaced))
                .tracking(h * 0.01)
                .foregroundStyle(color.opacity(0.7))
            if let aktiv = status?.aktiv {
                HStack(spacing: h * 0.04) {
                    Circle().fill(Color(hex: aktiv.farbe)).frame(width: h * 0.07, height: h * 0.07)
                    Text(verbatim: aktiv.name)
                        .font(.system(size: h * 0.11, weight: .semibold, design: .rounded))
                        .foregroundStyle(color)
                        .lineLimit(1)
                }
                zeitText(h: h)
                Spacer(minLength: 0)
                HStack(spacing: h * 0.08) {
                    if status?.pauseSeit == nil {
                        knopf(ZeitPauseIntent(), "pause.fill", "Pause", h: h)
                    } else {
                        knopf(ZeitWeiterIntent(), "play.fill", "Fortsetzen", h: h)
                    }
                    knopf(ZeitStoppIntent(), "stop.fill", "Stoppen", h: h)
                }
            } else {
                Text(verbatim: "HEUTE")
                    .font(.system(size: h * 0.08, weight: .medium, design: .monospaced))
                    .foregroundStyle(color.opacity(0.6))
                Text(verbatim: Self.dauer(status?.heuteGebucht ?? 0))
                    .font(.system(size: h * 0.2, weight: .medium, design: .monospaced))
                    .foregroundStyle(color)
                Spacer(minLength: 0)
                if let erstes = status?.zuletzt.first, family == .systemSmall {
                    Button(intent: ZeitStartIntent(projekt: erstes.id)) {
                        Label { Text(verbatim: erstes.name).lineLimit(1) } icon: { Image(systemName: "play.fill") }
                            .font(.system(size: h * 0.09, weight: .semibold, design: .rounded))
                            .foregroundStyle(color)
                    }
                    .buttonStyle(.plain)
                } else if family == .systemSmall {
                    Text(verbatim: "PROJEKT IN KALLI ANLEGEN")
                        .font(.system(size: h * 0.07, weight: .medium, design: .monospaced))
                        .foregroundStyle(color.opacity(0.6))
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    /// Laufend: zählt im Widget mit. In der Pause steht sie.
    @ViewBuilder
    private func zeitText(h: CGFloat) -> some View {
        let font = Font.system(size: h * 0.2, weight: .medium, design: .monospaced)
        if let status, status.pauseSeit == nil, let anker = status.nettoAnker {
            Text(timerInterval: anker...Date.distantFuture, countsDown: false).font(font).foregroundStyle(color)
        } else {
            Text(verbatim: Self.dauer(status?.laufend(jetzt: entry.date) ?? 0, sekunden: true))
                .font(font).foregroundStyle(color.opacity(0.75))
        }
    }

    private func knopf(_ intent: some AppIntent, _ symbol: String, _ name: String, h: CGFloat) -> some View {
        Button(intent: intent) {
            Image(systemName: symbol)
                .font(.system(size: h * 0.1, weight: .bold))
                .foregroundStyle(color)
                .frame(width: h * 0.24, height: h * 0.24)
                .background(Circle().fill(color.opacity(0.14)))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(verbatim: name))
    }

    @ViewBuilder
    private func projekte(h: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: h * 0.05) {
            Text(verbatim: "STARTEN")
                .font(.system(size: h * 0.09, weight: .semibold, design: .monospaced))
                .foregroundStyle(color.opacity(0.7))
            if (status?.zuletzt ?? []).isEmpty {
                Text(verbatim: "PROJEKT IM KALLI-REITER „ZEIT“ ANLEGEN")
                    .font(.system(size: h * 0.075, weight: .medium, design: .monospaced))
                    .foregroundStyle(color.opacity(0.6))
                    .fixedSize(horizontal: false, vertical: true)
            }
            ForEach(status?.zuletzt ?? [], id: \.id) { p in
                Button(intent: ZeitStartIntent(projekt: p.id)) {
                    HStack(spacing: h * 0.05) {
                        Circle().fill(Color(hex: p.farbe)).frame(width: h * 0.06, height: h * 0.06)
                        Text(verbatim: p.name).lineLimit(1)
                        Spacer(minLength: 0)
                        Image(systemName: status?.aktiv?.id == p.id ? "waveform" : "play.fill")
                    }
                    .font(.system(size: h * 0.1, weight: .medium, design: .rounded))
                    .foregroundStyle(color)
                    .padding(.horizontal, h * 0.06)
                    .frame(height: h * 0.18)
                    .background(RoundedRectangle(cornerRadius: h * 0.06, style: .continuous).fill(color.opacity(0.08)))
                }
                .buttonStyle(.plain)
            }
            Spacer(minLength: 0)
            // Ohne laufende Erfassung steht „Heute“ schon links groß.
            if status?.aktiv != nil {
                HStack {
                    Text(verbatim: "HEUTE")
                    Spacer()
                    heuteText
                }
                .font(.system(size: h * 0.09, weight: .medium, design: .monospaced))
                .foregroundStyle(color.opacity(0.75))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    /// Summe heute inklusive laufender Erfassung, läuft mit.
    @ViewBuilder
    private var heuteText: some View {
        if let status, status.pauseSeit == nil, let anker = status.nettoAnker {
            Text(timerInterval: anker.addingTimeInterval(-status.heuteGebucht)...Date.distantFuture, countsDown: false)
                .multilineTextAlignment(.trailing)
        } else {
            Text(verbatim: Self.dauer((status?.heuteGebucht ?? 0) + (status?.laufend(jetzt: entry.date) ?? 0)))
        }
    }

    static func dauer(_ s: TimeInterval, sekunden: Bool = false) -> String {
        let t = Int(s)
        return sekunden ? String(format: "%d:%02d:%02d", t / 3600, t / 60 % 60, t % 60)
                        : String(format: "%d:%02d", t / 3600, t / 60 % 60)
    }
}

private extension Color {
    /// „5E9EFF“ → Farbe; Unlesbares wird grau.
    init(hex: String) {
        let v = UInt32(hex.prefix(6), radix: 16) ?? 0x8E8E93
        self.init(red: Double(v >> 16 & 0xFF) / 255, green: Double(v >> 8 & 0xFF) / 255, blue: Double(v & 0xFF) / 255)
    }
}
