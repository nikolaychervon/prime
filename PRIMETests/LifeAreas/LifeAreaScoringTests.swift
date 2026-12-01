import XCTest
@testable import PRIME

@MainActor
final class LifeAreaScoringTests: XCTestCase {
    private let service = LifeAreaScoringService()

    func testBaselineWhenNoSignals() {
        let result = service.calculate(area: .discipline, signals: [])
        XCTAssertEqual(result.score, LifeAreaScoringService.baselineScore)
        XCTAssertTrue(result.usedBaseline)
        XCTAssertTrue(result.contributingKeys.isEmpty)
    }

    func testWeightedAverageUsesLatestPerKey() {
        let older = Date(timeIntervalSince1970: 1_000)
        let newer = Date(timeIntervalSince1970: 2_000)

        let signals = [
            LifeAreaSignalInput(key: "workouts", value: 40, weight: 1, recordedAt: older),
            LifeAreaSignalInput(key: "workouts", value: 80, weight: 1, recordedAt: newer),
            LifeAreaSignalInput(key: "sleep", value: 60, weight: 1, recordedAt: newer)
        ]

        let result = service.calculate(area: .physical, signals: signals)

        // Latest workouts=80, sleep=60 → average 70
        XCTAssertEqual(result.score, 70)
        XCTAssertEqual(result.contributingKeys, ["sleep", "workouts"])
        XCTAssertFalse(result.usedBaseline)
    }

    func testWeightsAffectScore() {
        let signals = [
            LifeAreaSignalInput(key: "a", value: 100, weight: 3),
            LifeAreaSignalInput(key: "b", value: 0, weight: 1)
        ]
        let result = service.calculate(area: .intellect, signals: signals)
        // (100*3 + 0*1) / 4 = 75
        XCTAssertEqual(result.score, 75)
    }

    func testIgnoresNonPositiveWeights() {
        let signals = [
            LifeAreaSignalInput(key: "dead", value: 10, weight: 0),
            LifeAreaSignalInput(key: "alive", value: 90, weight: 2)
        ]
        let result = service.calculate(area: .mental, signals: signals)
        XCTAssertEqual(result.score, 90)
        XCTAssertEqual(result.contributingKeys, ["alive"])
    }

    func testClampsOutOfRangeValues() {
        let signals = [
            LifeAreaSignalInput(key: "overflow", value: 150, weight: 1),
            LifeAreaSignalInput(key: "underflow", value: -20, weight: 1)
        ]
        let result = service.calculate(area: .lifestyle, signals: signals)
        // clamp → 100 and 0 → average 50
        XCTAssertEqual(result.score, 50)
    }

    func testSelectLatestPerKeyPreferNewest() {
        let a = LifeAreaSignalInput(key: "x", value: 1, recordedAt: Date(timeIntervalSince1970: 1))
        let b = LifeAreaSignalInput(key: "x", value: 2, recordedAt: Date(timeIntervalSince1970: 5))
        let selected = LifeAreaScoringService.selectLatestPerKey([a, b])
        XCTAssertEqual(selected.count, 1)
        XCTAssertEqual(selected.first?.value, 2)
    }
}
