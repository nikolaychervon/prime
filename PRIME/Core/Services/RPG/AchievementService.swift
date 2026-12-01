import Foundation
import SwiftData

struct AchievementEvaluationContext: Equatable, Sendable {
    var level: Int
    var totalXP: Int
    var completedQuestCount: Int
    var bestHabitStreak: Int
}

protocol AchievementUnlockStore: AnyObject {
    func unlockedDefinitionIds() throws -> [String]
    func unlockDatesByDefinitionId() throws -> [String: Date]
    func unlock(definitionId: String, at date: Date, note: String) throws
}

final class InMemoryAchievementUnlockStore: AchievementUnlockStore, @unchecked Sendable {
    private var unlocks: [String: Date] = [:]
    private let lock = NSLock()

    func unlockedDefinitionIds() throws -> [String] {
        lock.lock(); defer { lock.unlock() }
        return Array(unlocks.keys)
    }

    func unlockDatesByDefinitionId() throws -> [String: Date] {
        lock.lock(); defer { lock.unlock() }
        return unlocks
    }

    func unlock(definitionId: String, at date: Date, note: String) throws {
        _ = note
        lock.lock(); defer { lock.unlock() }
        if unlocks[definitionId] == nil {
            unlocks[definitionId] = date
        }
    }
}

@MainActor
final class SwiftDataAchievementUnlockStore: AchievementUnlockStore {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func unlockedDefinitionIds() throws -> [String] {
        try context.fetch(FetchDescriptor<AchievementUnlock>()).map(\.definitionId)
    }

    func unlockDatesByDefinitionId() throws -> [String: Date] {
        Dictionary(uniqueKeysWithValues: try context.fetch(FetchDescriptor<AchievementUnlock>()).map {
            ($0.definitionId, $0.unlockedAt)
        })
    }

    func unlock(definitionId: String, at date: Date, note: String) throws {
        let id = definitionId
        let predicate = #Predicate<AchievementUnlock> { row in
            row.definitionId == id
        }
        var descriptor = FetchDescriptor<AchievementUnlock>(predicate: predicate)
        descriptor.fetchLimit = 1
        if try context.fetch(descriptor).first != nil {
            return
        }
        context.insert(AchievementUnlock(definitionId: definitionId, unlockedAt: date, note: note))
        try context.save()
    }
}

@MainActor
final class AchievementService {
    private let unlockStore: AchievementUnlockStore

    init(unlockStore: AchievementUnlockStore) {
        self.unlockStore = unlockStore
    }

    /// Evaluates catalog against context; unlocks newly met achievements only.
    @discardableResult
    func evaluate(context: AchievementEvaluationContext, at date: Date = .now) throws -> [AchievementDefinition] {
        let unlockedIds = Set(try unlockStore.unlockedDefinitionIds())
        var newly: [AchievementDefinition] = []

        for definition in AchievementDefinition.catalog {
            guard !unlockedIds.contains(definition.id) else { continue }
            guard meets(definition, context: context) else { continue }
            try unlockStore.unlock(definitionId: definition.id, at: date, note: definition.subtitleRU)
            newly.append(definition)
        }
        return newly
    }

    func allWithStatus() throws -> [(definition: AchievementDefinition, unlockedAt: Date?)] {
        let map = try unlockStore.unlockDatesByDefinitionId()
        return AchievementDefinition.catalog.map { def in
            (def, map[def.id])
        }
    }

    private func meets(_ definition: AchievementDefinition, context: AchievementEvaluationContext) -> Bool {
        switch definition.criterion {
        case .reachLevel:
            return context.level >= definition.threshold
        case .earnTotalXP:
            return context.totalXP >= definition.threshold
        case .completeQuests:
            return context.completedQuestCount >= definition.threshold
        case .habitStreak:
            return context.bestHabitStreak >= definition.threshold
        }
    }
}
