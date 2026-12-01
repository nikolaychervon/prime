import XCTest
@testable import PRIME

final class LearningProgressTests: XCTestCase {
    func testProgressFraction() {
        let item = LearningItem(title: "Book", kind: .book, totalUnits: 10, completedUnits: 4)
        XCTAssertEqual(item.progress, 0.4, accuracy: 0.001)
    }

    func testProgressCapsAtOne() {
        let item = LearningItem(title: "Course", kind: .course, totalUnits: 5, completedUnits: 5)
        XCTAssertEqual(item.progress, 1.0, accuracy: 0.001)
    }
}
