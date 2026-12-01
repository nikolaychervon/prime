import Foundation
import SwiftData

enum AchievementCriterion: String, Codable, Sendable {
    case reachLevel
    case earnTotalXP
    case completeQuests
    case habitStreak
}

/// Catalog definition (not persisted). Unlocks are persisted separately.
struct AchievementDefinition: Identifiable, Equatable, Sendable {
    let id: String
    let titleRU: String
    let subtitleRU: String
    let criterion: AchievementCriterion
    let threshold: Int
    let xpReward: Int

    static let catalog: [AchievementDefinition] = [
        .init(
            id: "level_2",
            titleRU: "Первый шаг",
            subtitleRU: "Достигните 2 уровня",
            criterion: .reachLevel,
            threshold: 2,
            xpReward: 0
        ),
        .init(
            id: "level_5",
            titleRU: "Охотник",
            subtitleRU: "Достигните 5 уровня",
            criterion: .reachLevel,
            threshold: 5,
            xpReward: 0
        ),
        .init(
            id: "xp_100",
            titleRU: "Сотня опыта",
            subtitleRU: "Наберите 100 XP суммарно",
            criterion: .earnTotalXP,
            threshold: 100,
            xpReward: 0
        ),
        .init(
            id: "quests_1",
            titleRU: "Первый квест",
            subtitleRU: "Завершите 1 задание",
            criterion: .completeQuests,
            threshold: 1,
            xpReward: 0
        ),
        .init(
            id: "quests_5",
            titleRU: "Исполнитель",
            subtitleRU: "Завершите 5 заданий",
            criterion: .completeQuests,
            threshold: 5,
            xpReward: 0
        ),
        .init(
            id: "streak_3",
            titleRU: "Три дня подряд",
            subtitleRU: "Серия привычки 3 дня",
            criterion: .habitStreak,
            threshold: 3,
            xpReward: 0
        ),
        .init(
            id: "streak_7",
            titleRU: "Неделя дисциплины",
            subtitleRU: "Серия привычки 7 дней",
            criterion: .habitStreak,
            threshold: 7,
            xpReward: 0
        )
    ]

    static func definition(id: String) -> AchievementDefinition? {
        catalog.first { $0.id == id }
    }
}

@Model
final class AchievementUnlock {
    @Attribute(.unique) var id: UUID
    /// Matches `AchievementDefinition.id`.
    @Attribute(.unique) var definitionId: String
    var unlockedAt: Date
    var note: String

    init(
        id: UUID = UUID(),
        definitionId: String,
        unlockedAt: Date = .now,
        note: String = ""
    ) {
        self.id = id
        self.definitionId = definitionId
        self.unlockedAt = unlockedAt
        self.note = note
    }
}
