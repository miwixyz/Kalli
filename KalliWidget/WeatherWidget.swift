import AppIntents
import SwiftUI
import WidgetKit

/// Wetter im Punkti-Look (0.24.0, Michael 2026-12-01: Datenweg A, Open-Meteo wie Punkti). Ort als Text in der
/// Widget-Einstellung, kein Standortzugriff. Datenschutz und Abfluss: K5 in docs/SECURE-DESIGN.md.
struct WeatherWidget: Widget {
    static let kind = "KalliWetter"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: Self.kind, intent: WetterEinstellung.self, provider: WeatherProvider()) { entry in
            WeatherView(entry: entry)
                .containerBackground(for: .widget) { PunktiGlassBackground() }
        }
        .configurationDisplayName("Wetter")
        .description("Temperatur, Wetterlage, Höchst- und Tiefstwert für einen Ort. Daten von Open-Meteo.")
        .supportedFamilies([.systemSmall, .systemMedium])
        .contentMarginsDisabled()
    }
}

struct WetterEinstellung: WidgetConfigurationIntent {
    static let title: LocalizedStringResource = "Wetter"
    static let description = IntentDescription("Wetter für einen Ort. Kalli fragt nicht nach deinem Standort.")

    @Parameter(title: "Ort", default: "München") var ort: String
}

struct WeatherEntry: TimelineEntry {
    let date: Date
    let stand: Wetter.Stand?
}

extension Wetter.Stand {
    static let beispiel: Wetter.Stand = {
        let heute = Calendar.current.startOfDay(for: Date())
        let tage = [(4, -1, 2), (6, 0, 3), (3, -2, 61), (5, 1, 1), (7, 2, 0)].enumerated().map {
            Wetter.Tag(datum: heute.addingTimeInterval(Double($0.offset) * 86400), hoch: $0.element.0,
                       tief: $0.element.1, code: $0.element.2)
        }
        return Wetter.Stand(ort: "München", temp: 3, hoch: 4, tief: -1, code: 2, tag: true, regenStunden: [16, 17],
                            geholt: Date(), tage: tage)
    }()
}

struct WeatherProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> WeatherEntry { WeatherEntry(date: Date(), stand: nil) }

    /// Im Widget-Katalog Beispieldaten: Schon das Durchblättern soll nichts ins Netz schicken.
    func snapshot(for configuration: WetterEinstellung, in context: Context) async -> WeatherEntry {
        if context.isPreview { return WeatherEntry(date: Date(), stand: .beispiel) }
        return WeatherEntry(date: Date(), stand: await WetterAbruf.laden(ort: configuration.ort))
    }

    /// Jetzt und drei Einträge im Viertelstundenabstand (der Ring-Kopf wandert mit der Stunde), nach einer Stunde neu.
    func timeline(for configuration: WetterEinstellung, in context: Context) async -> Timeline<WeatherEntry> {
        let jetzt = Date()
        let stand = await WetterAbruf.laden(ort: configuration.ort)
        let entries = (0..<4).map { WeatherEntry(date: jetzt.addingTimeInterval(Double($0) * 900), stand: stand) }
        return Timeline(entries: entries, policy: .after(jetzt.addingTimeInterval(3600)))
    }
}

/// Abruf bei Open-Meteo. Flüchtige Sitzung (kein Cookie, kein Platten-Cache), `User-Agent: Kalli` ohne Version.
/// Der Ort wird einmal gesucht und gemerkt; ein Stand jünger als 50 Minuten wird ohne Netz wiederverwendet.
enum WetterAbruf {
    private static let session: URLSession = {
        let c = URLSessionConfiguration.ephemeral
        c.httpAdditionalHeaders = ["User-Agent": "Kalli", "Accept-Language": "de"]
        c.timeoutIntervalForRequest = 15
        c.urlCache = nil
        c.httpCookieStorage = nil
        return URLSession(configuration: c)
    }()

    private static func schluessel(_ art: String, _ ort: String) -> String { "kalli.wetter.\(art)." + ort.lowercased() }

    static func laden(ort eingabe: String) async -> Wetter.Stand? {
        guard let ort = Wetter.ortEingabe(eingabe) else { return nil }
        let alt = gemerkt(Wetter.Stand.self, schluessel("stand", ort))
        if let alt, Date().timeIntervalSince(alt.geholt) < 50 * 60 { return alt }
        guard let gefunden = await suchen(ort), let url = Wetter.vorhersageAdresse(gefunden),
              let data = await holen(url), let neu = Wetter.stand(aus: data, ort: gefunden.name, jetzt: Date()) else {
            return Wetter.nochGueltig(alt, jetzt: Date())
        }
        merken(neu, schluessel("stand", ort))
        return neu
    }

    private static func suchen(_ ort: String) async -> Wetter.Ort? {
        if let g = gemerkt(Wetter.Ort.self, schluessel("ort", ort)) { return g }
        guard let url = Wetter.suchAdresse(ort), let data = await holen(url), let g = Wetter.ort(aus: data) else { return nil }
        merken(g, schluessel("ort", ort))
        return g
    }

    private static func holen(_ url: URL) async -> Data? {
        guard url.scheme == "https", let (data, antwort) = try? await session.data(from: url),
              (antwort as? HTTPURLResponse)?.statusCode == 200, data.count <= Wetter.maxBytes else { return nil }
        return data
    }

    private static func gemerkt<T: Decodable>(_ typ: T.Type, _ key: String) -> T? {
        UserDefaults.standard.data(forKey: key).flatMap { try? JSONDecoder().decode(T.self, from: $0) }
    }

    private static func merken(_ wert: some Encodable, _ key: String) {
        if let data = try? JSONEncoder().encode(wert) { UserDefaults.standard.set(data, forKey: key) }
    }
}

struct WeatherView: View {
    let entry: WeatherEntry
    @Environment(\.widgetFamily) private var family
    private let color = Color.white

    private static let wochentag: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "de_DE")
        f.dateFormat = "EE"
        return f
    }()

    var body: some View {
        GeometryReader { geo in
            let h = geo.size.height
            if family == .systemMedium, let tage = entry.stand?.tage, !tage.isEmpty {
                HStack(spacing: 0) {
                    scheibe(h)
                    vorschau(tage, breite: geo.size.width - h - h * 0.08, hoehe: h).padding(.trailing, h * 0.08)
                }
            } else {
                scheibe(min(geo.size.width, h)).position(x: geo.size.width / 2, y: h / 2)
            }
        }
    }

    private func scheibe(_ s: CGFloat) -> some View {
        let stunde = entry.date.timeIntervalSince(Calendar.current.startOfDay(for: entry.date)) / 3600
        return ZStack {
            PunktiGlassDisc().frame(width: s * 0.76, height: s * 0.76)
            PunktiDotRing(position: stunde, color: color, count: 24, emphasisEvery: 6, tailLength: 2,
                          filledBefore: false, marked: Set(entry.stand?.regenStunden ?? []))
            inhalt(s).frame(width: s * 0.62)
        }
        .frame(width: s, height: s)
    }

    @ViewBuilder
    private func inhalt(_ s: CGFloat) -> some View {
        if let w = entry.stand {
            VStack(spacing: s * 0.03) {
                zeile(w.ort.uppercased(), s, 0.85)
                temperatur(w.temp, s)
                zeile(Wetter.zustand(code: w.code, tag: w.tag), s, 0.85)
                zeile("H \(w.hoch)° · T \(w.tief)°", s, 0.65)
            }
        } else {
            VStack(spacing: s * 0.03) {
                zeile("KEIN WETTER", s, 0.85)
                zeile("OFFLINE ODER ORT UNBEKANNT", s, 0.6)
            }
        }
    }

    /// LED-Ziffern mit Minusbalken und Gradkreis.
    private func temperatur(_ t: Int, _ s: CGFloat) -> some View {
        let v = min(abs(t), 99)
        return HStack(alignment: .center, spacing: s * 0.02) {
            if t < 0 { Capsule().fill(color).frame(width: s * 0.07, height: s * 0.022) }
            if v >= 10 { PunktiSegmentDigit(digit: v / 10, color: color).frame(width: s * 0.115, height: s * 0.21) }
            PunktiSegmentDigit(digit: v % 10, color: color).frame(width: s * 0.115, height: s * 0.21)
            Circle().strokeBorder(color, lineWidth: s * 0.012)
                .frame(width: s * 0.045, height: s * 0.045)
                .frame(height: s * 0.21, alignment: .top)
        }
        .accessibilityElement()
        .accessibilityLabel(Text(verbatim: "\(t) Grad"))
    }

    private func zeile(_ text: String, _ s: CGFloat, _ deckung: Double) -> some View {
        Text(verbatim: text)
            .font(.system(size: s * 0.052, weight: .medium, design: .monospaced))
            .tracking(s * 0.006)
            .foregroundStyle(color.opacity(deckung))
            .lineLimit(1)
            .minimumScaleFactor(0.5)
    }

    private func vorschau(_ tage: [Wetter.Tag], breite: CGFloat, hoehe: CGFloat) -> some View {
        let pad = hoehe * 0.08, gap = hoehe * 0.02
        let n = CGFloat(min(5, tage.count))
        let rowH = (hoehe - 2 * pad - gap * (n - 1)) / max(1, n)
        return VStack(spacing: gap) {
            ForEach(Array(tage.prefix(5).enumerated()), id: \.offset) { i, tag in
                HStack(spacing: rowH * 0.2) {
                    Text(verbatim: i == 0 ? "HEUTE" : Self.wochentag.string(from: tag.datum)
                        .replacingOccurrences(of: ".", with: "").uppercased())
                        .font(.system(size: rowH * 0.36, weight: .medium, design: .monospaced))
                        .foregroundStyle(color.opacity(0.85))
                        .frame(width: rowH * 1.7, alignment: .leading)
                        .lineLimit(1).minimumScaleFactor(0.5)
                    Image(systemName: Wetter.symbol(code: tag.code, tag: i == 0 ? (entry.stand?.tag ?? true) : true))
                        .font(.system(size: rowH * 0.5))
                        .foregroundStyle(color.opacity(0.9))
                        .frame(width: rowH * 0.8)
                    Spacer(minLength: 0)
                    Text(verbatim: "\(tag.hoch)°").font(.system(size: rowH * 0.44, weight: .semibold, design: .rounded))
                        .foregroundStyle(color.opacity(0.95))
                    Text(verbatim: "\(tag.tief)°").font(.system(size: rowH * 0.44, weight: .medium, design: .rounded))
                        .foregroundStyle(color.opacity(0.55))
                        .frame(width: rowH * 1.1, alignment: .trailing)
                }
                .padding(.horizontal, rowH * 0.25)
                .frame(width: breite, height: rowH)
                .background(RoundedRectangle(cornerRadius: rowH * 0.3, style: .continuous).fill(color.opacity(0.07)))
            }
        }
        .padding(.vertical, pad)
        .frame(width: breite, height: hoehe)
    }
}
