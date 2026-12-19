import XCTest

/// datewlr-Verbindung (0.26.0): Kalli baut die Adresse nur aus eigenen Werten; eine Kennung darf die
/// Abfrage nicht aufbrechen.
final class DatewlrTests: XCTestCase {
    private var berlin: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return c
    }

    private func day(_ y: Int, _ m: Int, _ d: Int) -> Date {
        berlin.date(from: DateComponents(year: y, month: m, day: d, hour: 12))!
    }

    func testDayOnly() {
        let url = Datewlr.url(day: day(2026, 12, 24), calendar: berlin)
        XCTAssertEqual(url?.absoluteString, "datewlr://tag/2026-12-24")
    }

    func testEventWithStart() {
        let start = Date(timeIntervalSince1970: 1_797_000_000)
        let url = Datewlr.url(day: day(2026, 12, 5), eventID: "ABC:123", start: start, calendar: berlin)
        let items = URLComponents(url: url!, resolvingAgainstBaseURL: false)?.queryItems ?? []
        XCTAssertEqual(url?.host, "tag")
        XCTAssertEqual(url?.path, "/2026-12-05")
        XCTAssertEqual(items.first { $0.name == "termin" }?.value, "ABC:123")
        XCTAssertEqual(items.first { $0.name == "start" }?.value, "1797000000")
    }

    /// Eine Kennung mit `&`, `=`, `+`, `#` darf keinen zweiten Parameter einschleusen.
    func testHostileIDStaysOneValue() {
        let id = "x&start=0+y#z=1"
        let url = Datewlr.url(day: day(2026, 1, 1), eventID: id, calendar: berlin)!
        let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []
        XCTAssertEqual(items.count, 1)
        XCTAssertEqual(items.first?.value, id)
        XCTAssertNil(url.fragment)
    }

    func testSplitItemID() {
        let parts = Datewlr.split(itemID: "AB|CD:1|1797000000")
        XCTAssertEqual(parts.eventID, "AB|CD:1")
        XCTAssertEqual(parts.start, Date(timeIntervalSince1970: 1_797_000_000))
        XCTAssertEqual(Datewlr.split(itemID: "ohne-start").eventID, "ohne-start")
        XCTAssertNil(Datewlr.split(itemID: "ohne-start").start)
    }
}
