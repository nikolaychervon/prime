import XCTest
@testable import PRIME

final class LevelCurveTests: XCTestCase {
    func testStandardFirstStepIs100() {
        XCTAssertEqual(LevelCurve.standard.xpToAdvance(from: 1), 100)
    }

    func testCumulativeAndLevelRoundTrip() {
        let curve = LevelCurve.standard
        let xpToReach3 = curve.cumulativeXP(toReach: 3)
        XCTAssertEqual(curve.level(forTotalXP: xpToReach3), 3)
        XCTAssertEqual(curve.level(forTotalXP: xpToReach3 - 1), 2)
    }

    func testProgressBreakdown() {
        let curve = LevelCurve.standard
        let progress = curve.progress(forTotalXP: 50)
        XCTAssertEqual(progress.level, 1)
        XCTAssertEqual(progress.intoLevel, 50)
        XCTAssertEqual(progress.forNext, 100)
    }
}
