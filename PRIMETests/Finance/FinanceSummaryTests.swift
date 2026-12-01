import XCTest
@testable import PRIME

final class FinanceSummaryTests: XCTestCase {
    func testNetIsIncomeMinusExpense() {
        let summary = FinanceMonthSummary(income: 100_000, expense: 40_000)
        XCTAssertEqual(summary.net, 60_000, accuracy: 0.01)
    }

    func testInvestmentPnL() {
        let holding = InvestmentHolding(
            name: "Test",
            quantity: 10,
            buyPrice: 100,
            currentPrice: 120
        )
        XCTAssertEqual(holding.marketValue, 1200, accuracy: 0.01)
        XCTAssertEqual(holding.costBasis, 1000, accuracy: 0.01)
        XCTAssertEqual(holding.unrealizedPnL, 200, accuracy: 0.01)
    }

    func testSavingsProgressClamped() {
        let goal = SavingsGoal(title: "X", targetAmount: 100, currentAmount: 150)
        XCTAssertEqual(goal.progress, 1.0, accuracy: 0.001)
    }
}
