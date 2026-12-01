import Darwin
import SwiftUI
import WidgetKit

/// Systemwerte des Macs im Punkti-Look (0.24.0): Prozessorlast, Arbeitsspeicher, freier Speicherplatz, Netz.
/// Alles lokal aus der Sandbox (Mach-Zähler, Volume-Werte, Schnittstellenzähler); kein Netz, keine Dateien.
/// Temperatur und Lüfter gibt macOS einem Widget nicht.
struct SystemWidget: Widget {
    static let kind = "KalliSystem"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: Self.kind, provider: SystemProvider()) { entry in
            SystemView(entry: entry)
                .containerBackground(for: .widget) { PunktiGlassBackground() }
        }
        .configurationDisplayName("Systemwerte")
        .description("Prozessor, Arbeitsspeicher, Speicherplatz und Netz dieses Macs.")
        .supportedFamilies([.systemSmall, .systemMedium])
        .contentMarginsDisabled()
    }
}

struct SystemEntry: TimelineEntry {
    let date: Date
    /// 0…1
    let cpu: Double
    let ramBelegt: UInt64
    let ramGesamt: UInt64
    let diskFrei: UInt64
    let diskGesamt: UInt64
    let netzRein: Double
    let netzRaus: Double

    static let sample = SystemEntry(date: Date(), cpu: 0.23, ramBelegt: 11_000_000_000, ramGesamt: 16_000_000_000,
                                    diskFrei: 245_000_000_000, diskGesamt: 494_000_000_000,
                                    netzRein: 120_000, netzRaus: 30_000)
}

struct SystemProvider: TimelineProvider {
    func placeholder(in context: Context) -> SystemEntry { .sample }

    func getSnapshot(in context: Context, completion: @escaping @Sendable (SystemEntry) -> Void) {
        if context.isPreview { completion(.sample); return }
        Task { completion(await SystemwerteMessung.messen()) }
    }

    /// Jede Minute neu messen. Wie oft macOS das wirklich zulässt, entscheidet das System.
    func getTimeline(in context: Context, completion: @escaping @Sendable (Timeline<SystemEntry>) -> Void) {
        Task {
            let entry = await SystemwerteMessung.messen()
            completion(Timeline(entries: [entry], policy: .after(entry.date.addingTimeInterval(60))))
        }
    }
}

/// Liest die Zähler zweimal im Abstand von einer Sekunde (Last und Durchsatz sind Differenzen).
enum SystemwerteMessung {
    static func messen() async -> SystemEntry {
        let t0 = ticks(), n0 = netz(), start = Date()
        try? await Task.sleep(nanoseconds: 1_000_000_000)
        let t1 = ticks(), n1 = netz()
        let dauer = Date().timeIntervalSince(start)
        var cpu = 0.0
        if let t0, let t1 { cpu = Systemwerte.last(von: t0, bis: t1) }
        let disk = volume()
        return SystemEntry(
            date: Date(), cpu: cpu,
            ramBelegt: seiten().map { Systemwerte.speicherBelegt($0, seitenGroesse: UInt64(getpagesize())) } ?? 0,
            ramGesamt: ProcessInfo.processInfo.physicalMemory,
            diskFrei: disk.frei, diskGesamt: disk.gesamt,
            netzRein: Systemwerte.rate(von: n0.rein, bis: n1.rein, sekunden: dauer),
            netzRaus: Systemwerte.rate(von: n0.raus, bis: n1.raus, sekunden: dauer))
    }

    private static func ticks() -> Systemwerte.Ticks? {
        var info = host_cpu_load_info()
        var count = mach_msg_type_number_t(MemoryLayout<host_cpu_load_info>.size / MemoryLayout<integer_t>.size)
        let host = mach_host_self()
        defer { mach_port_deallocate(mach_task_self_, host) }
        let ok = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) { host_statistics(host, HOST_CPU_LOAD_INFO, $0, &count) }
        }
        guard ok == KERN_SUCCESS else { return nil }
        let t = info.cpu_ticks
        return Systemwerte.Ticks(user: t.0, system: t.1, idle: t.2, nice: t.3)
    }

    private static func seiten() -> Systemwerte.Seiten? {
        var info = vm_statistics64()
        var count = mach_msg_type_number_t(MemoryLayout<vm_statistics64>.size / MemoryLayout<integer_t>.size)
        let host = mach_host_self()
        defer { mach_port_deallocate(mach_task_self_, host) }
        let ok = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) { host_statistics64(host, HOST_VM_INFO64, $0, &count) }
        }
        guard ok == KERN_SUCCESS else { return nil }
        return Systemwerte.Seiten(intern: UInt64(info.internal_page_count), loeschbar: UInt64(info.purgeable_count),
                                  fest: UInt64(info.wire_count), komprimiert: UInt64(info.compressor_page_count))
    }

    /// Startvolume: verfügbar inklusive löschbarer Daten, wie im Finder.
    private static func volume() -> (frei: UInt64, gesamt: UInt64) {
        let keys: Set<URLResourceKey> = [.volumeAvailableCapacityForImportantUsageKey, .volumeTotalCapacityKey]
        let werte = try? URL(fileURLWithPath: "/").resourceValues(forKeys: keys)
        return (UInt64(max(0, werte?.volumeAvailableCapacityForImportantUsage ?? 0)),
                UInt64(max(0, werte?.volumeTotalCapacity ?? 0)))
    }

    /// Summe der Byte-Zähler aller `en`-Schnittstellen (32 Bit, laufen über; `Systemwerte.rate` rechnet das heraus).
    private static func netz() -> (rein: UInt32, raus: UInt32) {
        var liste: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&liste) == 0, let erste = liste else { return (0, 0) }
        defer { freeifaddrs(liste) }
        var rein: UInt32 = 0, raus: UInt32 = 0
        for zeiger in sequence(first: erste, next: { $0.pointee.ifa_next }) {
            let a = zeiger.pointee
            guard let adresse = a.ifa_addr, adresse.pointee.sa_family == UInt8(AF_LINK),
                  Systemwerte.zaehltMit(schnittstelle: String(cString: a.ifa_name)),
                  let daten = a.ifa_data?.assumingMemoryBound(to: if_data.self) else { continue }
            rein &+= daten.pointee.ifi_ibytes
            raus &+= daten.pointee.ifi_obytes
        }
        return (rein, raus)
    }
}

/// Eigene Spielart der Punkti-Sprache (Michael 01.12.: „abgesetzt von Punkti, gleiche Designsprache, deutlicher
/// lesbar“): Glas-Kacheln statt Scheiben, Werte in großen LED-Ziffern, darunter ein Punkte-Pegel als Zeile.
struct SystemView: View {
    let entry: SystemEntry
    @Environment(\.widgetFamily) private var family
    private let color = Color.white

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            let pad = h * (family == .systemSmall ? 0.07 : 0.08)
            let gap = pad * 0.6
            let k = kacheln
            Group {
                if family == .systemMedium {
                    let kw = (w - 2 * pad - 3 * gap) / 4
                    HStack(spacing: gap) {
                        ForEach(0..<4, id: \.self) { kachel(k[$0], breite: kw, hoehe: h - 2 * pad) }
                    }
                } else {
                    let kw = (w - 2 * pad - gap) / 2, kh = (h - 2 * pad - gap) / 2
                    VStack(spacing: gap) {
                        HStack(spacing: gap) { kachel(k[0], breite: kw, hoehe: kh); kachel(k[1], breite: kw, hoehe: kh) }
                        HStack(spacing: gap) { kachel(k[2], breite: kw, hoehe: kh); kachel(k[3], breite: kw, hoehe: kh) }
                    }
                }
            }
            .padding(pad)
        }
    }

    private struct Kachel {
        let titel: String
        let zahl: String
        let einheit: String
        /// 0…1, Punkte-Pegel.
        let pegel: Double
        var zusatz: String?
        /// Pegel bernsteinfarben: Prozessor/Arbeitsspeicher über 85 %, weniger als 10 % frei.
        var kritisch = false
    }

    private var kacheln: [Kachel] {
        let ram = anteil(entry.ramBelegt, entry.ramGesamt)
        let netz = Systemwerte.teile(entry.netzRein)
        return [
            Kachel(titel: "CPU", zahl: "\(Int((entry.cpu * 100).rounded()))", einheit: "%", pegel: entry.cpu,
                   kritisch: entry.cpu > 0.85),
            Kachel(titel: "RAM", zahl: "\(Int((ram * 100).rounded()))", einheit: "%", pegel: ram,
                   zusatz: Systemwerte.groesseText(Double(entry.ramBelegt)), kritisch: ram > 0.85),
            Kachel(titel: "FREI", zahl: Systemwerte.teile(Double(entry.diskFrei)).zahl,
                   einheit: Systemwerte.teile(Double(entry.diskFrei)).einheit,
                   pegel: 1 - anteil(entry.diskFrei, entry.diskGesamt),
                   kritisch: entry.diskGesamt > 0 && anteil(entry.diskFrei, entry.diskGesamt) < 0.1),
            Kachel(titel: "NETZ", zahl: netz.zahl, einheit: netz.einheit + "/s",
                   pegel: Systemwerte.netzPegel(entry.netzRein),
                   zusatz: "↑ " + Systemwerte.rateText(entry.netzRaus)),
        ]
    }

    private static let bernstein = Color(red: 1.0, green: 0.68, blue: 0.28)

    private func anteil(_ a: UInt64, _ b: UInt64) -> Double { b > 0 ? min(1, Double(a) / Double(b)) : 0 }

    private func kachel(_ k: Kachel, breite w: CGFloat, hoehe h: CGFloat) -> some View {
        let klein = family == .systemSmall
        let innen = h * (klein ? 0.1 : 0.08)
        let schrift = h * (klein ? 0.135 : 0.09)
        // Ziffernhöhe: so groß wie möglich, aber die Zahl muss in die Kachelbreite passen (Ziffer ≈ 0,64 × Höhe).
        let stellen = CGFloat(max(1, k.zahl.count))
        let ziffernH = min(h * (klein ? 0.34 : 0.3), (w - 2 * innen) / (0.64 * stellen))
        return VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 2) {
                Text(verbatim: k.titel).foregroundStyle(color.opacity(0.75))
                Spacer(minLength: 0)
                Text(verbatim: k.einheit).foregroundStyle(color.opacity(0.95))
            }
            .font(.system(size: schrift, weight: .semibold, design: .monospaced))
            .lineLimit(1).minimumScaleFactor(0.6)
            Spacer(minLength: 0)
            LEDZahl(text: k.zahl, color: color, hoehe: ziffernH)
            if let zusatz = k.zusatz, !klein {
                Text(verbatim: zusatz)
                    .font(.system(size: schrift * 0.95, weight: .medium, design: .monospaced))
                    .foregroundStyle(color.opacity(0.65))
                    .lineLimit(1).minimumScaleFactor(0.6)
                    .padding(.top, h * 0.04)
            }
            Spacer(minLength: 0)
            PunktePegel(anteil: k.pegel, color: k.kritisch ? Self.bernstein : color, anzahl: klein ? 8 : 10)
                .frame(height: h * (klein ? 0.09 : 0.06))
        }
        .padding(innen)
        .frame(width: w, height: h, alignment: .topLeading)
        .background(GlasKachel(radius: min(w, h) * 0.22))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: "\(k.titel) \(k.zahl) \(k.einheit)"))
    }
}

/// Glas wie `PunktiGlassDisc`, als abgerundete Kachel: milchiger Verlauf, Lichtkante oben links, Glanz oben.
private struct GlasKachel: View {
    let radius: CGFloat

    var body: some View {
        let form = RoundedRectangle(cornerRadius: radius, style: .continuous)
        form
            .fill(LinearGradient(colors: [.white.opacity(0.18), .white.opacity(0.04)],
                                 startPoint: .topLeading, endPoint: .bottomTrailing))
            .overlay(form.strokeBorder(
                LinearGradient(colors: [.white.opacity(0.7), .white.opacity(0.04), .white.opacity(0.3)],
                               startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1))
            .overlay(alignment: .top) {
                form.fill(LinearGradient(colors: [.white.opacity(0.10), .clear], startPoint: .top, endPoint: .center))
            }
            .shadow(color: .black.opacity(0.35), radius: radius * 0.3, y: radius * 0.15)
    }
}

/// Zahl aus LED-Ziffern; Komma als Punkt am Boden.
private struct LEDZahl: View {
    let text: String
    let color: Color
    let hoehe: CGFloat

    var body: some View {
        HStack(alignment: .bottom, spacing: hoehe * 0.1) {
            ForEach(Array(text.enumerated()), id: \.offset) { _, zeichen in
                if let ziffer = zeichen.wholeNumberValue {
                    PunktiSegmentDigit(digit: ziffer, color: color).frame(width: hoehe * 0.54, height: hoehe)
                } else {
                    Circle().fill(color).frame(width: hoehe * 0.12, height: hoehe * 0.12)
                }
            }
        }
    }
}

/// Punkte in einer Zeile, gefüllt bis zum Anteil; der letzte leuchtende glüht wie Punktis Ring-Kopf.
private struct PunktePegel: View {
    let anteil: Double
    let color: Color
    let anzahl: Int

    var body: some View {
        Canvas { ctx, size in
            let n = CGFloat(anzahl)
            let schritt = size.width / n
            let r = min(size.height / 2, schritt * 0.28)
            let an = Int((min(1, max(0, anteil)) * Double(anzahl)).rounded())
            for i in 0..<anzahl {
                let p = CGPoint(x: schritt * (CGFloat(i) + 0.5), y: size.height / 2)
                let leuchtet = i < an
                let rr = leuchtet ? r : r * 0.7
                let kreis = Path(ellipseIn: CGRect(x: p.x - rr, y: p.y - rr, width: rr * 2, height: rr * 2))
                if leuchtet && i == an - 1 {
                    ctx.drawLayer { layer in
                        layer.addFilter(.blur(radius: r * 1.2))
                        layer.fill(Path(ellipseIn: CGRect(x: p.x - r * 1.6, y: p.y - r * 1.6, width: r * 3.2, height: r * 3.2)),
                                   with: .color(color.opacity(0.8)))
                    }
                }
                ctx.fill(kreis, with: .color(color.opacity(leuchtet ? 0.95 : 0.2)))
            }
        }
    }
}
