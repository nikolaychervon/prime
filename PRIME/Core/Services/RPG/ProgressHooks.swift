import Foundation

/// Central post-progress hook: achievements, titles, skills after XP-bearing actions.
@MainActor
final class ProgressHooks {
    private let xpService: XPService
    private let questRepository: QuestRepository
    private let achievementService: AchievementService
    private let skillTreeService: SkillTreeService?
    private let rewardService: RewardService?
    private let bestStreakProvider: () throws -> Int

    init(
        xpService: XPService,
        questRepository: QuestRepository,
        achievementService: AchievementService,
        bestStreakProvider: @escaping () throws -> Int,
        skillTreeService: SkillTreeService? = nil,
        rewardService: RewardService? = nil
    ) {
        self.xpService = xpService
        self.questRepository = questRepository
        self.achievementService = achievementService
        self.bestStreakProvider = bestStreakProvider
        self.skillTreeService = skillTreeService
        self.rewardService = rewardService
    }

    @discardableResult
    func refreshAchievements(at date: Date = .now) throws -> [AchievementDefinition] {
        let snapshot = try xpService.currentSnapshot()
        let streak = try bestStreakProvider()
        let quests = try questRepository.completedCount()

        let achievements = try achievementService.evaluate(
            context: AchievementEvaluationContext(
                level: snapshot.level,
                totalXP: snapshot.totalXP,
                completedQuestCount: quests,
                bestHabitStreak: streak
            ),
            at: date
        )

        _ = try rewardService?.evaluateTitles(level: snapshot.level, at: date)

        if let skillTreeService {
            let unlockedAchievements = Set(try achievementService.allWithStatus().compactMap { pair in
                pair.unlockedAt == nil ? nil : pair.definition.id
            })
            let unlockedSkills = try skillTreeService.unlockedIds()
            _ = try skillTreeService.evaluate(
                context: SkillEvaluationContext(
                    level: snapshot.level,
                    totalXP: snapshot.totalXP,
                    completedQuestCount: quests,
                    bestHabitStreak: streak,
                    unlockedAchievementIds: unlockedAchievements,
                    unlockedSkillIds: unlockedSkills
                ),
                at: date
            )
        }

        return achievements
    }
}
