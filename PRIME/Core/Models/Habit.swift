import Foundation
import SwiftData

enum HabitSchedule: String, Codable, CaseIterable, Sendable {
    case daily
    case weekdays

    var titleRU: String {
        switch self {
        case .daily: return "Ежедневно"
        case .weekdays: return "Будни"
        }
    }
}

@Model
final class Habit {
    @Attribute(.unique) var id: UUID
    var title: String
    var detail: String
    var areaRaw: String?
    var scheduleRaw: String
    var xpReward: Int
    var isArchived: Bool
    var isSystemTemplate: Bool
    var createdAt: Date
    var updatedAt: Date

    var schedule: HabitSchedule {
        get { HabitSchedule(rawValue: scheduleRaw) ?? .daily }
        set { scheduleRaw = newValue.rawValue }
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
        schedule: HabitSchedule = .daily,
        xpReward: Int = 10,
        isArchived: Bool = false,
        isSystemTemplate: Bool = false,
        createdAt: Date = .now,
        updatedAt: Date = .now
    ) {
        self.id = id
        self.title = title
        self.detail = detail
        self.areaRaw = area?.rawValue
        self.scheduleRaw = schedule.rawValue
        self.xpReward = xpReward
        self.isArchived = isArchived
        self.isSystemTemplate = isSystemTemplate
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

@Model
final class HabitCompletion {
    @Attribute(.unique) var id: UUID
    var habitId: UUID
    /// Start-of-day timestamp in local calendar for idempotent daily completion.
    var dayStart: Date
    var completedAt: Date
    var awardSourceKey: String

    init(
        id: UUID = UUID(),
        habitId: UUID,
        dayStart: Date,
        completedAt: Date = .now,
        awardSourceKey: String? = nil
    ) {
        self.id = id
        self.habitId = habitId
        self.dayStart = dayStart
        self.completedAt = completedAt
        let dayKey = HabitDayKey.string(from: dayStart)
        self.awardSourceKey = awardSourceKey ?? "habit:\(habitId.uuidString):\(dayKey)"
    }
}

enum HabitDayKey {
    static func string(from dayStart: Date, calendar: Calendar = .current) -> String {
        let parts = calendar.dateComponents([.year, .month, .day], from: dayStart)
        let y = parts.year ?? 0
        let m = parts.month ?? 0
        let d = parts.day ?? 0
        return String(format: "%04d-%02d-%02d", y, m, d)
    }

    static func startOfDay(for date: Date, calendar: Calendar = .current) -> Date {
        calendar.startOfDay(for: date)
    }
}
