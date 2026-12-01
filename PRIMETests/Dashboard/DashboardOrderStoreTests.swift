import XCTest
@testable import PRIME

final class DashboardOrderStoreTests: XCTestCase {
    func testParseFallsBackToDefault() {
        let order = DashboardOrderStore.parse("")
        XCTAssertEqual(order, DashboardCardID.defaultOrder)
    }

    func testSerializeRoundTrip() {
        let original: [DashboardCardID] = [.quickLinks, .character, .lifeWheel]
        let csv = DashboardOrderStore.serialize(original)
        let parsed = DashboardOrderStore.parse(csv)
        XCTAssertEqual(parsed.first, .quickLinks)
        XCTAssertTrue(parsed.contains(.todayHabits))
    }

    func testMoveReorders() {
        var order = DashboardCardID.defaultOrder
        let first = order[0]
        DashboardOrderStore.move(order: &order, from: IndexSet(integer: 0), to: 2)
        XCTAssertNotEqual(order[0], first)
    }
}
