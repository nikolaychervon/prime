import XCTest
@testable import PRIME

final class HabitStreakCalculatorTests: XCTestCase {
    private var calendar: Calendar {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(secondsFromGMT: 0)!
        return cal
    }

    private func day(_ y: Int, _ m: Int, _ d: Int) -> Date {
        calendar.date(from: DateComponents(year: y, month: m, day: d))!
    }

    func testEmptyCompletions() {
        let result = HabitStreakCalculator.calculate(
            completionDayStarts: [],
            asOf: day(2026, 12, 1),
            calendar: calendar
        )
        XCTAssertEqual(result.currentStreak, 0)
        XCTAssertEqual(result.longestStreak, 0)
    }

    func testCurrentStreakIncludingToday() {
        let days = [day(2026, 11, 29), day(2026, 11, 30), day(2026, 12, 1)]
        let result = HabitStreakCalculator.calculate(
            completionDayStarts: days,
            asOf: day(2026, 12, 1),
            calendar: calendar,
            schedule: .daily
        )
        XCTAssertEqual(result.currentStreak, 3)
        XCTAssertEqual(result.longestStreak, 3)
    }

    func testCurrentStreakBroken() {
        let days = [day(2026, 11, 28), day(2026, 11, 29), day(2026, 12, 1)]
        let result = HabitStreakCalculator.calculate(
            completionDayStarts: days,
            asOf: day(2026, 12, 1),
            calendar: calendar
        )
        XCTAssertEqual(result.currentStreak, 1)
        XCTAssertEqual(result.longestStreak, 2)
    }

    func testYesterdayKeepsStreakAlive() {
        let days = [day(2026, 11, 29), day(2026, 11, 30)]
        let result = HabitStreakCalculator.calculate(
            completionDayStarts: days,
            asOf: day(2026, 12, 1),
            calendar: calendar
        )
        XCTAssertEqual(result.currentStreak, 2)
    }

    func testWeekdayScheduleSkipsWeekendGap() {
        // Fri 27, Mon 30 Nov 2026 (Sat/Sun not required for weekdays schedule)
        let friday = day(2026, 11, 27)
        let monday = day(2026, 11, 30)
        XCTAssertEqual(calendar.component(.weekday, from: friday), 6)
        XCTAssertEqual(calendar.component(.weekday, from: monday), 2)

        let result = HabitStreakCalculator.calculate(
            completionDayStarts: [friday, monday],
            asOf: monday,
            calendar: calendar,
            schedule: .weekdays
        )
        XCTAssertEqual(result.currentStreak, 2)
        XCTAssertEqual(result.longestStreak, 2)
    }
}
