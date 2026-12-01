import Foundation
import SwiftData

enum LearningItemKind: String, Codable, CaseIterable, Sendable {
    case book
    case course
    case article

    var titleRU: String {
        switch self {
        case .book: return "Книга"
        case .course: return "Курс"
        case .article: return "Статья"
        }
    }
}

@Model
final class LearningItem {
    @Attribute(.unique) var id: UUID
    var title: String
    var kindRaw: String
    var detail: String
    var totalUnits: Int
    var completedUnits: Int
    var areaRaw: String?
    var createdAt: Date
    var updatedAt: Date

    var kind: LearningItemKind {
        get { LearningItemKind(rawValue: kindRaw) ?? .book }
        set { kindRaw = newValue.rawValue }
    }

    var progress: Double {
        guard totalUnits > 0 else { return 0 }
        return min(max(Double(completedUnits) / Double(totalUnits), 0), 1)
    }

    init(
        id: UUID = UUID(),
        title: String,
        kind: LearningItemKind,
        detail: String = "",
        totalUnits: Int,
        completedUnits: Int = 0,
        area: LifeAreaKind? = .intellect,
        createdAt: Date = .now,
        updatedAt: Date = .now
    ) {
        self.id = id
        self.title = title
        self.kindRaw = kind.rawValue
        self.detail = detail
        let total = max(totalUnits, 1)
        self.totalUnits = total
        self.completedUnits = min(max(completedUnits, 0), total)
        self.areaRaw = area?.rawValue
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

@Model
final class StudySession {
    @Attribute(.unique) var id: UUID
    var learningItemId: UUID?
    var title: String
    var minutes: Int
    var notes: String
    var startedAt: Date
    var awardSourceKey: String

    init(
        id: UUID = UUID(),
        learningItemId: UUID? = nil,
        title: String,
        minutes: Int,
        notes: String = "",
        startedAt: Date = .now,
        awardSourceKey: String? = nil
    ) {
        self.id = id
        self.learningItemId = learningItemId
        self.title = title
        self.minutes = max(minutes, 1)
        self.notes = notes
        self.startedAt = startedAt
        self.awardSourceKey = awardSourceKey ?? "study:\(id.uuidString)"
    }
}
