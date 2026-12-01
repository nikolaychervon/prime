import Foundation
import SwiftData

enum GoalStatus: String, Codable, CaseIterable, Sendable {
    case active
    case completed
    case archived

    var titleRU: String {
        switch self {
        case .active: return "Активна"
        case .completed: return "Выполнена"
        case .archived: return "Архив"
        }
    }
}

@Model
final class Goal {
    @Attribute(.unique) var id: UUID
    var title: String
    var detail: String
    var areaRaw: String?
    var statusRaw: String
    var targetDate: Date?
    var createdAt: Date
    var updatedAt: Date
    var completedAt: Date?

    var status: GoalStatus {
        get { GoalStatus(rawValue: statusRaw) ?? .active }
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
        area: LifeAreaKind? = nil,
        status: GoalStatus = .active,
        targetDate: Date? = nil,
        createdAt: Date = .now,
        updatedAt: Date = .now,
        completedAt: Date? = nil
    ) {
        self.id = id
        self.title = title
        self.detail = detail
        self.areaRaw = area?.rawValue
        self.statusRaw = status.rawValue
        self.targetDate = targetDate
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.completedAt = completedAt
    }
}
