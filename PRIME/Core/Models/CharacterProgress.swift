import Foundation
import SwiftData

@Model
final class CharacterProgress {
    @Attribute(.unique) var id: UUID
    var level: Int
    var totalXP: Int
    var rankRaw: String
    var strength: Int
    var agility: Int
    var intellect: Int
    var vitality: Int
    var focus: Int
    var updatedAt: Date

    var rank: CharacterRank {
        get { CharacterRank(rawValue: rankRaw) ?? .recruit }
        set { rankRaw = newValue.rawValue }
    }

    init(
        id: UUID = UUID(),
        level: Int = 1,
        totalXP: Int = 0,
        rank: CharacterRank = .recruit,
        strength: Int = 5,
        agility: Int = 5,
        intellect: Int = 5,
        vitality: Int = 5,
        focus: Int = 5,
        updatedAt: Date = .now
    ) {
        self.id = id
        self.level = level
        self.totalXP = totalXP
        self.rankRaw = rank.rawValue
        self.strength = strength
        self.agility = agility
        self.intellect = intellect
        self.vitality = vitality
        self.focus = focus
        self.updatedAt = updatedAt
    }
}
