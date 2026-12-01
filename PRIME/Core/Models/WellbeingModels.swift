import Foundation
import SwiftData

@Model
final class AppearanceLog {
    @Attribute(.unique) var id: UUID
    var title: String
    var notes: String
    var rating: Int
    var recordedAt: Date

    init(
        id: UUID = UUID(),
        title: String,
        notes: String = "",
        rating: Int,
        recordedAt: Date = .now
    ) {
        self.id = id
        self.title = title
        self.notes = notes
        self.rating = min(max(rating, 1), 10)
        self.recordedAt = recordedAt
    }
}

@Model
final class SocialLog {
    @Attribute(.unique) var id: UUID
    var title: String
    var notes: String
    var peopleCount: Int
    var energyDelta: Int
    var recordedAt: Date

    init(
        id: UUID = UUID(),
        title: String,
        notes: String = "",
        peopleCount: Int = 1,
        energyDelta: Int = 0,
        recordedAt: Date = .now
    ) {
        self.id = id
        self.title = title
        self.notes = notes
        self.peopleCount = max(peopleCount, 0)
        self.energyDelta = min(max(energyDelta, -5), 5)
        self.recordedAt = recordedAt
    }
}

@Model
final class MoodJournalEntry {
    @Attribute(.unique) var id: UUID
    var moodScore: Int
    var body: String
    var tagsCSV: String
    var recordedAt: Date

    var tags: [String] {
        tagsCSV.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
    }

    init(
        id: UUID = UUID(),
        moodScore: Int,
        body: String,
        tags: [String] = [],
        recordedAt: Date = .now
    ) {
        self.id = id
        self.moodScore = min(max(moodScore, 1), 10)
        self.body = body
        self.tagsCSV = tags.joined(separator: ",")
        self.recordedAt = recordedAt
    }
}

@Model
final class SleepLog {
    @Attribute(.unique) var id: UUID
    var dayStart: Date
    var hours: Double
    var quality: Int
    var notes: String

    init(
        id: UUID = UUID(),
        dayStart: Date,
        hours: Double,
        quality: Int,
        notes: String = ""
    ) {
        self.id = id
        self.dayStart = dayStart
        self.hours = min(max(hours, 0), 24)
        self.quality = min(max(quality, 1), 10)
        self.notes = notes
    }
}

@Model
final class LifestyleRoutine {
    @Attribute(.unique) var id: UUID
    var title: String
    var detail: String
    var timeOfDay: String
    var isArchived: Bool
    var createdAt: Date

    init(
        id: UUID = UUID(),
        title: String,
        detail: String = "",
        timeOfDay: String = "утро",
        isArchived: Bool = false,
        createdAt: Date = .now
    ) {
        self.id = id
        self.title = title
        self.detail = detail
        self.timeOfDay = timeOfDay
        self.isArchived = isArchived
        self.createdAt = createdAt
    }
}

@Model
final class RoutineCompletion {
    @Attribute(.unique) var id: UUID
    var routineId: UUID
    var dayStart: Date
    var completedAt: Date

    init(
        id: UUID = UUID(),
        routineId: UUID,
        dayStart: Date,
        completedAt: Date = .now
    ) {
        self.id = id
        self.routineId = routineId
        self.dayStart = dayStart
        self.completedAt = completedAt
    }
}
