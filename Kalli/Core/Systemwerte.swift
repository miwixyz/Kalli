import Foundation

/// Reine Rechenlogik des Widgets „Systemwerte“ (0.24.0): aus zwei Messungen Prozessorlast und Netzdurchsatz, aus den
/// Speicherseiten der Arbeitsspeicher wie in der Aktivitätsanzeige. Gemessen wird in `SystemwerteMessung` (Widget);
/// hier steht nur, was sich ohne System prüfen lässt.
enum Systemwerte {
    /// Prozessor-Ticks aller Kerne zusammen (`HOST_CPU_LOAD_INFO`).
    struct Ticks: Equatable, Sendable {
        var user: UInt32
        var system: UInt32
        var idle: UInt32
        var nice: UInt32
    }

    /// Anteil belegter Rechenzeit zwischen zwei Messungen, 0…1. Ohne Fortschritt (gleiche Ticks) 0. Die Zähler sind
    /// 32 Bit breit und laufen nach einigen Wochen Laufzeit über; die Differenz rechnet das heraus.
    static func last(von a: Ticks, bis b: Ticks) -> Double {
        let busy = UInt64(b.user &- a.user) + UInt64(b.system &- a.system) + UInt64(b.nice &- a.nice)
        let total = busy + UInt64(b.idle &- a.idle)
        guard total > 0 else { return 0 }
        return min(1, Double(busy) / Double(total))
    }

    /// Seitenzähler aus `HOST_VM_INFO64`, nur was die Aktivitätsanzeige für „Benutzter Speicher“ braucht.
    struct Seiten: Equatable, Sendable {
        var intern: UInt64
        var loeschbar: UInt64
        var fest: UInt64
        var komprimiert: UInt64
    }

    /// „Benutzter Speicher“ wie in der Aktivitätsanzeige: App-Speicher (intern ohne löschbar) + fest + komprimiert.
    static func speicherBelegt(_ s: Seiten, seitenGroesse: UInt64) -> UInt64 {
        let app = s.intern > s.loeschbar ? s.intern - s.loeschbar : 0
        return (app + s.fest + s.komprimiert) * seitenGroesse
    }

    /// Bytes je Sekunde zwischen zwei Zählerständen. Die Zähler der Schnittstellen sind 32 Bit breit und laufen nach
    /// 4 GB über; ein Überlauf zählt als Weiterlauf, nicht als Sprung zurück.
    static func rate(von a: UInt32, bis b: UInt32, sekunden: Double) -> Double {
        guard sekunden > 0 else { return 0 }
        return Double(b &- a) / sekunden
    }

    /// Nur echte Netzwerkkarten (`en0`, `en1` …). Ohne `utun`: Ein VPN (z. B. Tailscale) zählte denselben Verkehr
    /// sonst doppelt; ohne `lo0`: Verkehr im Mac selbst ist kein Netz.
    static func zaehltMit(schnittstelle name: String) -> Bool {
        name.hasPrefix("en") && name.dropFirst(2).allSatisfy(\.isNumber) && name.count > 2
    }

    /// „1,2 GB/s“, „340 KB/s“ — dezimal wie die Aktivitätsanzeige.
    static func rateText(_ bytesProSekunde: Double) -> String {
        groesseText(bytesProSekunde) + "/s"
    }

    /// Dezimale Einheiten (1 KB = 1000 B) wie Finder und Aktivitätsanzeige; eine Nachkommastelle unter 10.
    static func groesseText(_ bytes: Double) -> String {
        let einheiten = ["B", "KB", "MB", "GB", "TB"]
        var wert = max(0, bytes)
        var i = 0
        // 999,6 KB soll „1,0 MB“ werden, nicht „1000 KB“.
        while wert >= 999.5 && i < einheiten.count - 1 {
            wert /= 1000
            i += 1
        }
        let zahl = i > 0 && wert < 9.95 ? String(format: "%.1f", wert).replacingOccurrences(of: ".", with: ",")
                                       : String(Int(wert.rounded()))
        return "\(zahl) \(einheiten[i])"
    }

    /// „205 GB“ → ("205", "GB"), für LED-Zahl und Einheit getrennt.
    static func teile(_ bytes: Double) -> (zahl: String, einheit: String) {
        let t = groesseText(bytes).split(separator: " ")
        return (String(t.first ?? "0"), String(t.last ?? "B"))
    }

    /// Netz-Pegel 0…1 logarithmisch: 1 KB/s ≈ 0, 1 GB/s = 1. So sind Tröpfeln und Download beide sichtbar.
    static func netzPegel(_ bytesProSekunde: Double) -> Double {
        guard bytesProSekunde > 1000 else { return 0 }
        return min(1, log10(bytesProSekunde / 1000) / 6)
    }
}
