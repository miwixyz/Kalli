import Foundation
import OSLog
import WidgetKit

/// Zeit-Status fürs Timer-Widget (K4). Rein: bekommt alles übergeben, auch `jetzt`.
extension ZeitStatus {
    static func aus(projects: [ZeitProjekt], entries: [ZeitEintrag], laufend: ZeitLaufend?,
                    jetzt: Date, calendar: Calendar) -> ZeitStatus {
        func kurz(_ p: ZeitProjekt) -> Projekt { Projekt(id: p.id, name: String(p.name.prefix(60)), farbe: p.colorHex) }
        // Zuletzt genutzt zuerst (nach Ende des letzten Eintrags), danach die übrigen in Listenfolge.
        var letzte: [UUID: Date] = [:]
        for e in entries { letzte[e.projectID] = max(letzte[e.projectID] ?? .distantPast, e.end) }
        let sortiert = projects.enumerated().sorted { a, b in
            let la = letzte[a.element.id] ?? .distantPast, lb = letzte[b.element.id] ?? .distantPast
            return la != lb ? la > lb : a.offset < b.offset
        }.map(\.element)
        var status = ZeitStatus()
        if let laufend, let projekt = projects.first(where: { $0.id == laufend.projectID }) {
            status.aktiv = kurz(projekt)
            status.start = laufend.start
            status.pausenSumme = laufend.pausesCompleted.reduce(0) { $0 + $1.duration }
            status.pauseSeit = laufend.pauseStart
        }
        status.heuteGebucht = entries.filter { calendar.isDate($0.start, inSameDayAs: jetzt) }
            .reduce(0) { $0 + $1.netDuration }
        status.zuletzt = sortiert.prefix(3).map(kurz)
        status.stand = jetzt
        return status
    }
}

extension ZeitErfassung {
    @MainActor private static var letzterWidgetStatus: ZeitStatus?

    /// Schreibt den Status in die App-Group und lässt das Timer-Widget neu zeichnen. Fehler nur ins Protokoll:
    /// Die Erfassung selbst hängt nicht am Widget.
    @MainActor
    func widgetStatusSchreiben(jetzt: Date = Date()) {
        guard let url = WidgetKanal.zeitStatusURL else { return }
        let status = ZeitStatus.aus(projects: projects, entries: entries, laufend: current, jetzt: jetzt,
                                    calendar: .current)
        // Nur bei echter Änderung schreiben und neu laden (Kommentar-Tippen speichert bei jedem Zeichen).
        var vergleich = status
        vergleich.stand = .distantPast
        guard vergleich != Self.letzterWidgetStatus else { return }
        Self.letzterWidgetStatus = vergleich
        do {
            try WidgetBefehl.encoder.encode(status).write(to: url, options: [.atomic])
        } catch {
            Logger(subsystem: "com.kalli.app", category: "widget")
                .error("Zeit-Status nicht geschrieben: \(error.localizedDescription, privacy: .public)")
        }
        WidgetCenter.shared.reloadTimelines(ofKind: ZeitStatus.widgetKind)
    }
}
