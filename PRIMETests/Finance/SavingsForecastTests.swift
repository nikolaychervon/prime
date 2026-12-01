import XCTest
@testable import PRIME

final class SavingsForecastTests: XCTestCase {
    func testReachedGoal() {
        let f = SavingsForecast.estimate(current: 100, target: 100, averageDailyContribution: 10)
        XCTAssertEqual(f.estimatedDaysToGoal, 0)
    }

    func testDaysEstimate() {
        let f = SavingsForecast.estimate(current: 0, target: 1000, averageDailyContribution: 100)
        XCTAssertEqual(f.estimatedDaysToGoal, 10)
        XCTAssertTrue(f.noteRU.contains("не") || f.noteRU.contains("Оценка"))
    }

    func testNoContribution() {
        let f = SavingsForecast.estimate(current: 0, target: 1000, averageDailyContribution: 0)
        XCTAssertNil(f.estimatedDaysToGoal)
    }
}
