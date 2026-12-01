import Foundation
import SwiftData

@MainActor
final class RewardService {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func titleUnlocks() throws -> [CharacterTitleUnlock] {
        try context.fetch(FetchDescriptor<CharacterTitleUnlock>(sortBy: [SortDescriptor(\.unlockedAt)]))
    }

    func personalRewards() throws -> [PersonalReward] {
        try context.fetch(FetchDescriptor<PersonalReward>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)]))
    }

    @discardableResult
    func evaluateTitles(level: Int, at date: Date = .now) throws -> [TitleDefinition] {
        let existing = Set(try titleUnlocks().map(\.titleId))
        var newly: [TitleDefinition] = []
        for title in TitleDefinition.catalog where level >= title.minLevel && !existing.contains(title.id) {
            context.insert(CharacterTitleUnlock(titleId: title.id, unlockedAt: date))
            newly.append(title)
        }
        if !newly.isEmpty { try context.save() }
        return newly
    }

    func addPersonalReward(title: String, detail: String, kind: RewardKind) throws -> PersonalReward {
        let reward = PersonalReward(title: title, detail: detail, kind: kind)
        context.insert(reward)
        try context.save()
        return reward
    }

    func claim(_ reward: PersonalReward) throws {
        reward.isClaimed = true
        reward.claimedAt = .now
        try context.save()
    }
}
