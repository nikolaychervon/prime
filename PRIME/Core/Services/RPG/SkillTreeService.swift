import Foundation
import SwiftData

struct SkillEvaluationContext: Equatable, Sendable {
    var level: Int
    var totalXP: Int
    var completedQuestCount: Int
    var bestHabitStreak: Int
    var unlockedAchievementIds: Set<String>
    var unlockedSkillIds: Set<String>
}

@MainActor
final class SkillTreeService {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func unlockedIds() throws -> Set<String> {
        Set(try context.fetch(FetchDescriptor<SkillUnlock>()).map(\.skillId))
    }

    func unlockDates() throws -> [String: Date] {
        Dictionary(uniqueKeysWithValues: try context.fetch(FetchDescriptor<SkillUnlock>()).map {
            ($0.skillId, $0.unlockedAt)
        })
    }

    @discardableResult
    func evaluate(context eval: SkillEvaluationContext, at date: Date = .now) throws -> [SkillDefinition] {
        var unlocked = eval.unlockedSkillIds
        var newly: [SkillDefinition] = []

        // Multi-pass so prerequisite chains unlock in one evaluation when possible.
        var changed = true
        while changed {
            changed = false
            for skill in SkillDefinition.catalog {
                guard !unlocked.contains(skill.id) else { continue }
                guard skill.prerequisiteSkillIds.allSatisfy({ unlocked.contains($0) }) else { continue }
                guard meets(skill, eval: eval, unlockedAchievements: eval.unlockedAchievementIds) else { continue }

                context.insert(SkillUnlock(skillId: skill.id, unlockedAt: date, note: skill.detailRU))
                unlocked.insert(skill.id)
                newly.append(skill)
                changed = true
            }
        }
        if !newly.isEmpty {
            try context.save()
        }
        return newly
    }

    private func meets(
        _ skill: SkillDefinition,
        eval: SkillEvaluationContext,
        unlockedAchievements: Set<String>
    ) -> Bool {
        switch skill.unlockKind {
        case .reachLevel: return eval.level >= skill.threshold
        case .earnTotalXP: return eval.totalXP >= skill.threshold
        case .habitStreak: return eval.bestHabitStreak >= skill.threshold
        case .completeQuests: return eval.completedQuestCount >= skill.threshold
        case .unlockAchievement:
            guard let achievementId = skill.achievementId else { return false }
            return unlockedAchievements.contains(achievementId)
        }
    }
}
