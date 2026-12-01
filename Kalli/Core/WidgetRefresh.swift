import WidgetKit

/// Zweites Neuladen des Widgets „Tagesblatt“ mit Abstand (0.22.1).
///
/// Gemessen 2026-12-01: Direkt nach Update, Neustart oder Testfassung lieferte das Widget seine
/// Daten („success“), macOS konnte die gezeichnete Datei aber nicht laden („Content load failed:
/// unable to find or unarchive file“) und zeigte die ausgegraute Platzhalter-Fassung, bis zur
/// nächsten Zeitleiste bis zu einer Stunde lang. Ein einzelnes frisches Neuladen hat das geheilt.
/// Deshalb lädt Kalli nach dem Start und nach dem Aufwachen ein zweites Mal, wenn sich das System
/// beruhigt hat.
enum WidgetRefresh {
    static let kind = "KalliTagesblatt"
    static let settleDelay: Duration = .seconds(30)

    @MainActor
    static func reloadAfterSettling() {
        Task { @MainActor in
            try? await Task.sleep(for: settleDelay)
            WidgetCenter.shared.reloadTimelines(ofKind: kind)
        }
    }
}
