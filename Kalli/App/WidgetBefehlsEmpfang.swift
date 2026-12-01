import AppKit
import OSLog
import SwiftUI

/// Nimmt Klicks aus den Widgets an (K4): liest Befehlsdateien aus der App-Group, prüft sie streng
/// (`WidgetBefehl.lesen`) und führt sie aus. Ausgelöst durch eine Darwin-Benachrichtigung und beim Start.
@MainActor
final class WidgetBefehlsEmpfang {
    private let zeit: ZeitErfassung
    private let store: CalendarStore
    private var gesehen: [UUID] = []
    private var fenster: NSPanel?
    private let log = Logger(subsystem: "com.kalli.app", category: "widget-befehl")

    init(zeit: ZeitErfassung, store: CalendarStore) {
        self.zeit = zeit
        self.store = store
    }

    func start() {
        let center = CFNotificationCenterGetDarwinNotifyCenter()
        CFNotificationCenterAddObserver(center, Unmanaged.passUnretained(self).toOpaque(), { _, observer, _, _, _ in
            guard let observer else { return }
            let empfang = Unmanaged<WidgetBefehlsEmpfang>.fromOpaque(observer).takeUnretainedValue()
            Task { @MainActor in empfang.abarbeiten() }
        }, WidgetKanal.meldung as CFString, nil, .deliverImmediately)
        abarbeiten()
    }

    /// Höchstens 20 Dateien je Lauf; alles wird nach dem Lesen gelöscht, auch Verworfenes.
    func abarbeiten() {
        guard let ordner = WidgetKanal.befehlsOrdner,
              let dateien = try? FileManager.default.contentsOfDirectory(
                at: ordner, includingPropertiesForKeys: [.fileSizeKey], options: [.skipsHiddenFiles]) else { return }
        var befehle: [WidgetBefehl] = []
        for (i, datei) in dateien.enumerated() {
            defer { try? FileManager.default.removeItem(at: datei) }
            guard i < 20, datei.pathExtension == "json",
                  (try? datei.resourceValues(forKeys: [.fileSizeKey]).fileSize ?? .max) ?? .max <= WidgetKanal.maxBytes,
                  let data = try? Data(contentsOf: datei) else { continue }
            guard let befehl = WidgetBefehl.lesen(data, jetzt: Date()), !gesehen.contains(befehl.id) else {
                log.notice("Widget-Befehl verworfen")
                continue
            }
            gesehen = Array((gesehen + [befehl.id]).suffix(200))
            befehle.append(befehl)
        }
        for befehl in befehle.sorted(by: { $0.erstellt < $1.erstellt }) { ausfuehren(befehl) }
    }

    private func ausfuehren(_ befehl: WidgetBefehl) {
        log.notice("Widget-Befehl \(befehl.aktion.rawValue, privacy: .public)")
        switch befehl.aktion {
        case .zeitStart:
            // Nur bekannte Projekte: `toggle` stoppt sonst erst die laufende Erfassung und startet dann nichts
            // (alter Knopf im Widget nach Löschen des Projekts).
            guard let id = befehl.ziel.flatMap(UUID.init(uuidString:)), zeit.activeProjectID != id,
                  zeit.projects.contains(where: { $0.id == id }) else { return }
            zeit.toggle(projectID: id)
        case .zeitPause: zeit.pause()
        case .zeitWeiter: zeit.resume()
        case .zeitStopp: zeit.stopByUser()
        case .aufgabeErledigt:
            guard let id = befehl.ziel else { return }
            let item = AgendaItem(id: id, title: "", start: nil, end: nil, isAllDay: false, hasTime: false,
                                  kind: .reminder(completed: false), sourceID: "", color: .fallback, hasAlarms: false)
            Task { @MainActor in
                if let fehler = await store.setCompleted(true, for: item) {
                    log.error("Widget-Abhaken gescheitert: \(fehler, privacy: .public)")
                }
            }
        case .aufgabeNeu: neueAufgabeZeigen()
        case .terminZeigen:
            guard let ziel = befehl.ziel else { return }
            KalenderWoche.zeige(ziel: ziel, store: store.store)
        }
    }

    /// Plus im Widget: Text kann ein Widget nicht annehmen, deshalb Kallis Eingabezeile in einem kleinen Fenster.
    private func neueAufgabeZeigen() {
        fenster?.close()
        let panel = NSPanel(contentRect: NSRect(x: 0, y: 0, width: 380, height: 150),
                            styleMask: [.titled, .closable, .fullSizeContentView], backing: .buffered, defer: false)
        panel.title = "Neue Aufgabe"
        panel.level = .floating
        panel.isReleasedWhenClosed = false
        // NSPanel versteckt sich ab Werk, sobald Kalli nicht mehr vorn ist (gemessen 01.12.: Fenster da, nicht sichtbar).
        panel.hidesOnDeactivate = false
        let ansicht = QuickReminderField(
            initialDay: Date(), calendar: .current,
            onSave: { [store] draft in await store.createReminder(draft) },
            onDone: { [weak panel] in panel?.close() })
            .padding(14)
            .frame(width: 380)
        panel.contentView = NSHostingView(rootView: ansicht)
        panel.setContentSize(panel.contentView?.fittingSize ?? NSSize(width: 380, height: 150))
        panel.center()
        NSApp.activate()
        panel.makeKeyAndOrderFront(nil)
        fenster = panel
    }
}
