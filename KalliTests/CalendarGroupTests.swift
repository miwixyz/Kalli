import XCTest

/// Kalendergruppen (0.25.0): Schnappschuss, Umschalten, Mitziehen, Bereinigen, Speichern.
@MainActor
final class CalendarGroupTests: XCTestCase {

    private var defaults: UserDefaults!
    private var suite: String!

    override func setUp() {
        suite = "CalendarGroupTests-\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suite)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suite)
    }

    func testNewGroupSnapshotsCurrentSelectionAndBecomesActive() {
        let prefs = Preferences(defaults: defaults)
        prefs.setHidden(true, for: "privat")
        XCTAssertTrue(prefs.addCalendarGroup(named: "Arbeit"))
        XCTAssertEqual(prefs.activeCalendarGroup?.name, "Arbeit")
        XCTAssertEqual(prefs.activeCalendarGroup?.hidden, ["privat"])
    }

    func testSwitchingAppliesTheGroupsSelection() {
        let prefs = Preferences(defaults: defaults)
        prefs.setHidden(true, for: "privat")
        prefs.addCalendarGroup(named: "Arbeit")
        prefs.activateCalendarGroup(nil)
        prefs.setHidden(false, for: "privat")
        prefs.setHidden(true, for: "arbeit")
        prefs.addCalendarGroup(named: "Privat")

        prefs.activateCalendarGroup(number: 1)
        XCTAssertEqual(prefs.hiddenSourceIDs, ["privat"])
        prefs.activateCalendarGroup(number: 2)
        XCTAssertEqual(prefs.hiddenSourceIDs, ["arbeit"])
        prefs.activateCalendarGroup(number: 7)          // keine Gruppe 7: nichts passiert
        XCTAssertEqual(prefs.activeCalendarGroup?.name, "Privat")
    }

    func testTogglingInSettingsUpdatesOnlyTheActiveGroup() {
        let prefs = Preferences(defaults: defaults)
        prefs.addCalendarGroup(named: "A")
        prefs.addCalendarGroup(named: "B")
        prefs.setHidden(true, for: "x")
        XCTAssertEqual(prefs.calendarGroups[1].hidden, ["x"])
        XCTAssertEqual(prefs.calendarGroups[0].hidden, [])

        prefs.activateCalendarGroup(nil)                // ohne Gruppe ändert sich keine mit
        prefs.setHidden(true, for: "y")
        XCTAssertEqual(prefs.calendarGroups[1].hidden, ["x"])
    }

    func testDeleteKeepsSelectionAndClearsActive() {
        let prefs = Preferences(defaults: defaults)
        prefs.setHidden(true, for: "x")
        prefs.addCalendarGroup(named: "A")
        prefs.deleteCalendarGroup(prefs.calendarGroups[0].id)
        XCTAssertNil(prefs.activeCalendarGroupID)
        XCTAssertEqual(prefs.hiddenSourceIDs, ["x"])
    }

    func testMaximumIsNine() {
        let prefs = Preferences(defaults: defaults)
        for _ in 0..<9 { XCTAssertTrue(prefs.addCalendarGroup()) }
        XCTAssertFalse(prefs.addCalendarGroup())
        XCTAssertEqual(prefs.calendarGroups.count, 9)
        XCTAssertEqual(prefs.calendarGroups[8].name, "Gruppe 9")
    }

    func testNamesAreCleanedAndEmptyRenameIsIgnored() {
        XCTAssertEqual(Preferences.cleanGroupName("  Arbeit\nKino  "), "Arbeit Kino")
        XCTAssertEqual(Preferences.cleanGroupName(String(repeating: "a", count: 50)).count, 30)
        let prefs = Preferences(defaults: defaults)
        prefs.addCalendarGroup(named: "Arbeit")
        prefs.renameCalendarGroup(prefs.calendarGroups[0].id, to: "   ")
        XCTAssertEqual(prefs.calendarGroups[0].name, "Arbeit")
    }

    func testPruneCleansGroupsOnlyWithFullAccess() {
        let prefs = Preferences(defaults: defaults)
        prefs.setHidden(true, for: "weg")
        prefs.setHidden(true, for: "da")
        prefs.addCalendarGroup(named: "A")

        prefs.pruneSources(found: ["da"], eventsReadable: true, remindersReadable: false)
        XCTAssertEqual(prefs.calendarGroups[0].hidden, ["weg", "da"])

        prefs.pruneSources(found: ["da"], eventsReadable: true, remindersReadable: true)
        XCTAssertEqual(prefs.calendarGroups[0].hidden, ["da"])
        XCTAssertEqual(prefs.hiddenSourceIDs, ["da"])
    }

    func testGroupsSurviveRestartAndBrokenDataIsIgnored() {
        let prefs = Preferences(defaults: defaults)
        prefs.setHidden(true, for: "x")
        prefs.addCalendarGroup(named: "Arbeit")
        let again = Preferences(defaults: defaults)
        XCTAssertEqual(again.calendarGroups, prefs.calendarGroups)
        XCTAssertEqual(again.activeCalendarGroup?.name, "Arbeit")

        defaults.set(Data("kaputt".utf8), forKey: "calendarGroups")
        let broken = Preferences(defaults: defaults)
        XCTAssertTrue(broken.calendarGroups.isEmpty)
        XCTAssertNil(broken.activeCalendarGroupID)
    }
}
