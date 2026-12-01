import XCTest

/// Die nächsten Aufgaben im großen Widget (Michael 2026-12-01). `now` = Di 22.09.2026, 12:00.
final class NextTasksTests: XCTestCase {

    private let cal = Fixture.calendar
    private func day(_ offset: Int) -> Date {
        cal.date(byAdding: .day, value: offset, to: cal.startOfDay(for: Fixture.now))!
    }

    func testPicksOpenRemindersByDueDateThenUndatedAndLimits() {
        let items = [
            Fixture.reminder(id: "ohne-b", title: "Beta", due: nil),
            Fixture.reminder(id: "morgen", due: day(1), hasTime: false),
            Fixture.reminder(id: "erledigt", due: day(-5), completed: true),
            Fixture.event(id: "termin", start: Fixture.at(30), end: Fixture.at(60)),
            Fixture.reminder(id: "ueberfaellig", due: day(-2), hasTime: false),
            Fixture.reminder(id: "ohne-a", title: "Alpha", due: nil),
        ]
        XCTAssertEqual(NextTasks.pick(items, limit: 3).map(\.id), ["ueberfaellig", "morgen", "ohne-a"])
        XCTAssertEqual(NextTasks.pick(items, limit: 10).map(\.id), ["ueberfaellig", "morgen", "ohne-a", "ohne-b"])
        XCTAssertEqual(NextTasks.pick(items, limit: 0), [])
    }

    func testDueLabels() {
        func label(_ due: Date?, time: Bool) -> String {
            NextTasks.dueLabel(Fixture.reminder(due: due, hasTime: time), now: Fixture.now, calendar: cal)
        }
        XCTAssertEqual(label(nil, time: false), "")
        XCTAssertEqual(label(day(-1), time: false), "ÜBERFÄLLIG")
        XCTAssertEqual(label(Fixture.at(-30), time: true), "ÜBERFÄLLIG")
        // Heute ohne Uhrzeit ist Mitternacht, aber nicht überfällig.
        XCTAssertEqual(label(day(0), time: false), "HEUTE")
        XCTAssertEqual(label(Fixture.at(150), time: true), "14:30")
        XCTAssertEqual(label(day(1), time: false), "MORGEN")
        XCTAssertEqual(label(day(3), time: false), "FR")
        XCTAssertEqual(label(day(6), time: false), "MO")
        XCTAssertEqual(label(day(7), time: false), "29.9.")
    }
}
