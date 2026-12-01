import Foundation
import SwiftData

/// Personal / virtual rewards — no shop currency.
enum RewardKind: String, Codable, CaseIterable, Sendable {
    case title
    case personalTreat
    case restDay
    case custom

    var titleRU: String {
        switch self {
        case .title: return "Титул"
        case .personalTreat: return "Личная награда"
        case .restDay: return "День отдыха"
        case .custom: return "Своя"
        }
    }
}

struct TitleDefinition: Identifiable, Equatable, Sendable {
    let id: String
    let titleRU: String
    let detailRU: String
    let minLevel: Int

    static let catalog: [TitleDefinition] = [
        .init(id: "novice", titleRU: "Новичок пути", detailRU: "Стартовый титул", minLevel: 1),
        .init(id: "disciplined", titleRU: "Дисциплинированный", detailRU: "Уровень 3+", minLevel: 3),
        .init(id: "hunter_title", titleRU: "Охотник рассвета", detailRU: "Уровень 5+", minLevel: 5),
        .init(id: "ascendant", titleRU: "Восходящий", detailRU: "Уровень 15+", minLevel: 15),
        .init(id: "legend_title", titleRU: "Легенда PRIME", detailRU: "Уровень 50+", minLevel: 50)
    ]
}

@Model
final class CharacterTitleUnlock {
    @Attribute(.unique) var id: UUID
    @Attribute(.unique) var titleId: String
    var unlockedAt: Date

    init(id: UUID = UUID(), titleId: String, unlockedAt: Date = .now) {
        self.id = id
        self.titleId = titleId
        self.unlockedAt = unlockedAt
    }
}

@Model
final class PersonalReward {
    @Attribute(.unique) var id: UUID
    var title: String
    var detail: String
    var kindRaw: String
    var isClaimed: Bool
    var createdAt: Date
    var claimedAt: Date?

    var kind: RewardKind {
        get { RewardKind(rawValue: kindRaw) ?? .custom }
        set { kindRaw = newValue.rawValue }
    }

    init(
        id: UUID = UUID(),
        title: String,
        detail: String = "",
        kind: RewardKind = .personalTreat,
        isClaimed: Bool = false,
        createdAt: Date = .now,
        claimedAt: Date? = nil
    ) {
        self.id = id
        self.title = title
        self.detail = detail
        self.kindRaw = kind.rawValue
        self.isClaimed = isClaimed
        self.createdAt = createdAt
        self.claimedAt = claimedAt
    }
}
