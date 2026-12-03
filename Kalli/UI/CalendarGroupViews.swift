import SwiftUI

/// Gruppen-Umschalter in der Fußleiste (0.25.0). Erscheint erst, wenn es eine Gruppe gibt.
struct CalendarGroupSwitcher: View {
    @Environment(Preferences.self) private var prefs
    @Environment(CalendarStore.self) private var store
    let size: CGFloat

    var body: some View {
        if !prefs.calendarGroups.isEmpty {
            Menu {
                ForEach(Array(prefs.calendarGroups.enumerated()), id: \.element.id) { index, group in
                    Button {
                        switchTo(group.id)
                    } label: {
                        Text("\(prefs.activeCalendarGroupID == group.id ? "✓ " : "")\(group.name)")
                    }
                    // Zeigt die Taste im Menü an. Gedrückt wirkt sie über `CalendarGroupShortcuts`,
                    // auch bei geschlossenem Menü; doppelt auslösen schadet nicht.
                    .keyboardShortcut(KeyEquivalent(Character(String(index + 1))), modifiers: .command)
                }
                Divider()
                Button("Keine Gruppe") { prefs.activateCalendarGroup(nil) }
            } label: {
                Label(prefs.activeCalendarGroup?.name ?? "Gruppe", systemImage: "square.stack")
                    .font(Theme.font(Theme.Size.itemTime, prefs.layoutScale))
                    .lineLimit(1)
            }
            .menuStyle(.button)
            .buttonStyle(.glassPress)
            .menuIndicator(.hidden)
            .fixedSize()
            .padding(.horizontal, size * 0.42).frame(height: size).contentShape(Capsule())
            .glassGhostItem()
            .help("Kalendergruppe wechseln, auch mit command 1 bis \(prefs.calendarGroups.count)")
        }
    }

    private func switchTo(_ id: String) {
        prefs.activateCalendarGroup(id)
        Task { await store.reload() }
    }
}

/// Unsichtbare Knöpfe für command 1 bis 9, solange das Popover offen ist.
struct CalendarGroupShortcuts: View {
    @Environment(Preferences.self) private var prefs
    @Environment(CalendarStore.self) private var store

    var body: some View {
        ZStack {
            ForEach(Array(prefs.calendarGroups.indices), id: \.self) { index in
                Button("") {
                    prefs.activateCalendarGroup(number: index + 1)
                    Task { await store.reload() }
                }
                .keyboardShortcut(KeyEquivalent(Character(String(index + 1))), modifiers: .command)
            }
        }
        .frame(width: 0, height: 0)
        .opacity(0)
        .accessibilityHidden(true)
    }
}

/// Einstellungen → Kalender: Gruppen anlegen, umbenennen, löschen.
struct CalendarGroupsSettings: View {
    @Environment(Preferences.self) private var prefs
    @Environment(CalendarStore.self) private var store

    var body: some View {
        SettingsGroup(title: "Gruppen", symbol: "square.stack.fill", tint: Theme.accent) {
            ForEach(prefs.calendarGroups) { group in
                HStack(spacing: 6) {
                    Image(systemName: prefs.activeCalendarGroupID == group.id ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(prefs.activeCalendarGroupID == group.id ? Theme.accent : .secondary)
                        .onTapGesture { activate(group.id) }
                        .help("Diese Gruppe einschalten")
                    TextField("Name", text: nameBinding(for: group))
                        .textFieldStyle(.roundedBorder)
                        .font(Theme.callout)
                    Button {
                        prefs.deleteCalendarGroup(group.id)
                    } label: {
                        Image(systemName: "trash")
                    }
                    .buttonStyle(.borderless)
                    .help("Gruppe löschen. Die Kalenderauswahl bleibt, wie sie ist.")
                }
            }

            Button("Aktuelle Auswahl als neue Gruppe sichern") { prefs.addCalendarGroup() }
            // Knopf nie still sperren (Hausregel): Er bleibt, und daneben steht der Grund.
            if !prefs.canAddCalendarGroup {
                SettingsHint("Neun Gruppen sind das Maximum, eine je Taste command 1 bis 9.")
            }
            SettingsHint(prefs.calendarGroups.isEmpty
                ? "Eine Gruppe merkt sich, welche Kalender und Listen oben abgewählt sind, z. B. „Arbeit“ "
                  + "und „Privat“. Umschalten danach unten im Kalender oder mit command 1 bis 9."
                : "Häkchen oben ändern die aktive Gruppe mit. Umschalten unten im Kalender oder mit command 1 bis 9.")
        }
    }

    private func activate(_ id: String) {
        prefs.activateCalendarGroup(id)
        Task { await store.reload() }
    }

    private func nameBinding(for group: CalendarGroup) -> Binding<String> {
        Binding(
            get: { prefs.calendarGroups.first { $0.id == group.id }?.name ?? group.name },
            set: { prefs.renameCalendarGroup(group.id, to: $0) }
        )
    }
}
