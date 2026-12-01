import Foundation
import SwiftData

enum QuestStatus: String, Codable, CaseIterable, Sendable {
    case available
    case active
    case completed
    case failed

    var titleRU: String {
        switch self {
        case .available: return "Доступен"
        case .active: return "Активен"
        case .completed: return "Выполнен"
        case .failed: return "Провален"
        }
    }
}

@Model
final class Quest {
    @Attribute(.unique) var id: UUID
    var title: String
    var detail: String
    var statusRaw: String
    var xpReward: Int
    /// Used when completing to award XP exactly once.
    var awardSourceKey: String
    var areaRaw: String?
    var isSystemTemplate: Bool
    var dueDate: Date?
    var createdAt: Date
    var completedAt: Date?

    var status: QuestStatus {
        get { QuestStatus(rawValue: statusRaw) ?? .available }
        set { statusRaw = newValue.rawValue }
    }

    var area: LifeAreaKind? {
        get {
            guard let areaRaw else { return nil }
            return LifeAreaKind(rawValue: areaRaw)
        }
        set { areaRaw = newValue?.rawValue }
    }

    init(
        id: UUID = UUID(),
        title: String,
        detail: String = "",
        status: QuestStatus = .available,
        xpReward: Int = 25,
        awardSourceKey: String? = nil,
        area: LifeAreaKind? = nil,
        isSystemTemplate: Bool = false,
        dueDate: Date? = nil,
        createdAt: Date = .now,
        completedAt: Date? = nil
    ) {
        self.id = id
        self.title = title
        self.detail = detail
        self.statusRaw = status.rawValue
        self.xpReward = xpReward
        self.awardSourceKey = awardSourceKey ?? "quest:\(id.uuidString):complete"
        self.areaRaw = area?.rawValue
        self.isSystemTemplate = isSystemTemplate
        self.dueDate = dueDate
        self.createdAt = createdAt
        self.completedAt = completedAt
    }
}
