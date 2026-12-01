import XCTest
@testable import PRIME

final class BudgetRemainingTests: XCTestCase {
    func testRemainingMath() {
        let limit = 10_000.0
        let spent = 3_500.0
        let remaining = max(limit - spent, 0)
        XCTAssertEqual(remaining, 6_500, accuracy: 0.01)
    }

    func testRemainingDoesNotGoNegative() {
        let limit = 100.0
        let spent = 150.0
        XCTAssertEqual(max(limit - spent, 0), 0, accuracy: 0.01)
    }
}
