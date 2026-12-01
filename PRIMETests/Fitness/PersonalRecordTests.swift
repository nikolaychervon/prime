import XCTest
@testable import PRIME

final class PersonalRecordTests: XCTestCase {
    func testEpleyEstimate() {
        let pr = PersonalRecord(exerciseId: UUID(), weightKg: 100, reps: 5)
        // 100 * (1 + 5/30) = 116.666...
        XCTAssertEqual(pr.estimatedOneRepMax, 100 * (1 + 5.0 / 30.0), accuracy: 0.001)
    }

    func testOneRepUsesWeight() {
        let pr = PersonalRecord(exerciseId: UUID(), weightKg: 140, reps: 1)
        XCTAssertEqual(pr.estimatedOneRepMax, 140, accuracy: 0.001)
    }
}
