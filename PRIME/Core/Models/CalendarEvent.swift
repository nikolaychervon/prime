import Foundation
import SwiftData

enum CalendarEventKind: String, Codable, CaseIterable, Sendable {
    case general
    case habit
    case quest
    case goal

    var titleRU: String {
        switch self {
        case .general: return "Событие"
        case .habit: return "Привычка"
        case .quest: return "Квест"
        case .goal: return "Цель"
        }
    }
}

@Model
final class CalendarEvent {
    @Attribute(.unique) var id: UUID
    var title: String
    var detail: String
    var kindRaw: String
    var startsAt: Date
    var endsAt: Date?
    var isAllDay: Bool
    var relatedEntityId: UUID?
    var createdAt: Date

    var kind: CalendarEventKind {
        get { CalendarEventKind(rawValue: kindRaw) ?? .general }
        set { kindRaw = newValue.rawValue }
    }

    init(
        id: UUID = UUID(),
        title: String,
        detail: String = "",
        kind: CalendarEventKind = .general,
        startsAt: Date,
        endsAt: Date? = nil,
        isAllDay: Bool = false,
        relatedEntityId: UUID? = nil,
        createdAt: Date = .now
    ) {
        self.id = id
        self.title = title
        self.detail = detail
        self.kindRaw = kind.rawValue
        self.startsAt = startsAt
        self.endsAt = endsAt
        self.isAllDay = isAllDay
        self.relatedEntityId = relatedEntityId
        self.createdAt = createdAt
    }
}
