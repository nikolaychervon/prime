import XCTest
@testable import PRIME

@MainActor
final class XPServiceIdempotencyTests: XCTestCase {
    private func makeService(totalXP: Int = 0) -> (XPService, InMemoryXPAwardLedgerStore) {
        let ledger = InMemoryXPAwardLedgerStore()
        let service = XPService(
            initialCharacter: .init(level: 1, totalXP: totalXP, rank: .recruit),
            ledgerStore: ledger,
            curve: .standard
        )
        return (service, ledger)
    }

    func testAwardIncreasesXPOnce() throws {
        let (service, ledger) = makeService()

        let first = try service.award(
            sourceKey: "quest:alpha:complete",
            amount: 50,
            reason: "Тестовый квест"
        )
        let second = try service.award(
            sourceKey: "quest:alpha:complete",
            amount: 50,
            reason: "Повтор"
        )

        XCTAssertEqual(first, .awarded(amount: 50, newTotalXP: 50, newLevel: 1))
        XCTAssertEqual(second, .alreadyAwarded)
        XCTAssertEqual(try service.currentSnapshot().totalXP, 50)
        XCTAssertEqual(ledger.recordedKeys, ["quest:alpha:complete"])
    }

    func testDifferentSourceKeysStack() throws {
        let (service, _) = makeService()

        _ = try service.award(sourceKey: "habit:run:2026-12-01", amount: 10, reason: "Бег")
        _ = try service.award(sourceKey: "habit:run:2026-12-02", amount: 10, reason: "Бег")

        XCTAssertEqual(try service.currentSnapshot().totalXP, 20)
    }

    func testInvalidAmountRejected() {
        let (service, ledger) = makeService()

        XCTAssertThrowsError(
            try service.award(sourceKey: "bad", amount: 0, reason: "noop")
        ) { error in
            XCTAssertEqual(error as? XPServiceError, .invalidAmount(0))
        }
        XCTAssertTrue(ledger.recordedKeys.isEmpty)
    }

    func testLevelUpUsesCurve() throws {
        let (service, _) = makeService(totalXP: 90)
        // Level 1→2 needs 100 XP on standard curve.
        let result = try service.award(
            sourceKey: "quest:level-up",
            amount: 20,
            reason: "Прорыв"
        )

        guard case let .awarded(_, total, level) = result else {
            return XCTFail("Expected awarded")
        }
        XCTAssertEqual(total, 110)
        XCTAssertEqual(level, 2)
        XCTAssertEqual(try service.currentSnapshot().rank, .recruit)
    }
}
