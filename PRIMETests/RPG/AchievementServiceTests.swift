import XCTest
@testable import PRIME

@MainActor
final class AchievementServiceTests: XCTestCase {
    func testUnlocksReachLevelOnce() throws {
        let store = InMemoryAchievementUnlockStore()
        let service = AchievementService(unlockStore: store)

        let first = try service.evaluate(
            context: AchievementEvaluationContext(
                level: 2,
                totalXP: 110,
                completedQuestCount: 0,
                bestHabitStreak: 0
            )
        )
        XCTAssertTrue(first.contains(where: { $0.id == "level_2" }))
        XCTAssertTrue(first.contains(where: { $0.id == "xp_100" }))

        let second = try service.evaluate(
            context: AchievementEvaluationContext(
                level: 2,
                totalXP: 110,
                completedQuestCount: 0,
                bestHabitStreak: 0
            )
        )
        XCTAssertTrue(second.isEmpty)
    }

    func testQuestAndStreakCriteria() throws {
        let store = InMemoryAchievementUnlockStore()
        let service = AchievementService(unlockStore: store)

        let unlocked = try service.evaluate(
            context: AchievementEvaluationContext(
                level: 1,
                totalXP: 10,
                completedQuestCount: 1,
                bestHabitStreak: 3
            )
        )
        let ids = Set(unlocked.map(\.id))
        XCTAssertTrue(ids.contains("quests_1"))
        XCTAssertTrue(ids.contains("streak_3"))
        XCTAssertFalse(ids.contains("quests_5"))
    }
}
