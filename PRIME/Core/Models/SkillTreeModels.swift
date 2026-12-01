import Foundation
import SwiftData

enum SkillUnlockKind: String, Codable, Sendable {
    case reachLevel
    case earnTotalXP
    case unlockAchievement
    case habitStreak
    case completeQuests
}

struct SkillDefinition: Identifiable, Equatable, Sendable {
    let id: String
    let titleRU: String
    let detailRU: String
    let branchRU: String
    let unlockKind: SkillUnlockKind
    let threshold: Int
    /// Optional achievement definition id when unlockKind == .unlockAchievement
    let achievementId: String?
    let prerequisiteSkillIds: [String]

    static let catalog: [SkillDefinition] = [
        .init(id: "focus_1", titleRU: "Ясный фокус", detailRU: "Базовая концентрация", branchRU: "Разум", unlockKind: .reachLevel, threshold: 2, achievementId: nil, prerequisiteSkillIds: []),
        .init(id: "focus_2", titleRU: "Глубокий фокус", detailRU: "Усиленная концентрация", branchRU: "Разум", unlockKind: .earnTotalXP, threshold: 200, achievementId: nil, prerequisiteSkillIds: ["focus_1"]),
        .init(id: "body_1", titleRU: "Стальной каркас", detailRU: "Основа физической силы", branchRU: "Тело", unlockKind: .reachLevel, threshold: 3, achievementId: nil, prerequisiteSkillIds: []),
        .init(id: "body_2", titleRU: "Выносливый охотник", detailRU: "Серия привычек", branchRU: "Тело", unlockKind: .habitStreak, threshold: 3, achievementId: nil, prerequisiteSkillIds: ["body_1"]),
        .init(id: "will_1", titleRU: "Железная воля", detailRU: "Первый квест", branchRU: "Воля", unlockKind: .completeQuests, threshold: 1, achievementId: nil, prerequisiteSkillIds: []),
        .init(id: "will_2", titleRU: "Несгибаемый", detailRU: "Достижение «Первый шаг»", branchRU: "Воля", unlockKind: .unlockAchievement, threshold: 1, achievementId: "level_2", prerequisiteSkillIds: ["will_1"]),
        .init(id: "craft_1", titleRU: "Ремесло знаний", detailRU: "Уровень наставника", branchRU: "Мастерство", unlockKind: .reachLevel, threshold: 5, achievementId: nil, prerequisiteSkillIds: ["focus_1"]),
        .init(id: "craft_2", titleRU: "Мастер пути", detailRU: "5 квестов", branchRU: "Мастерство", unlockKind: .completeQuests, threshold: 5, achievementId: nil, prerequisiteSkillIds: ["craft_1", "will_1"])
    ]

    static func definition(id: String) -> SkillDefinition? {
        catalog.first { $0.id == id }
    }
}

@Model
final class SkillUnlock {
    @Attribute(.unique) var id: UUID
    @Attribute(.unique) var skillId: String
    var unlockedAt: Date
    var note: String

    init(id: UUID = UUID(), skillId: String, unlockedAt: Date = .now, note: String = "") {
        self.id = id
        self.skillId = skillId
        self.unlockedAt = unlockedAt
        self.note = note
    }
}
