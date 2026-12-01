import Foundation
import SwiftData

enum MuscleGroup: String, Codable, CaseIterable, Sendable {
    case chest, back, legs, shoulders, arms, core, fullBody, cardio

    var titleRU: String {
        switch self {
        case .chest: return "Грудь"
        case .back: return "Спина"
        case .legs: return "Ноги"
        case .shoulders: return "Плечи"
        case .arms: return "Руки"
        case .core: return "Кор"
        case .fullBody: return "Всё тело"
        case .cardio: return "Кардио"
        }
    }
}

@Model
final class Exercise {
    @Attribute(.unique) var id: UUID
    var name: String
    var muscleRaw: String
    var equipment: String
    var isSystemTemplate: Bool
    var createdAt: Date

    var muscle: MuscleGroup {
        get { MuscleGroup(rawValue: muscleRaw) ?? .fullBody }
        set { muscleRaw = newValue.rawValue }
    }

    init(
        id: UUID = UUID(),
        name: String,
        muscle: MuscleGroup,
        equipment: String = "",
        isSystemTemplate: Bool = false,
        createdAt: Date = .now
    ) {
        self.id = id
        self.name = name
        self.muscleRaw = muscle.rawValue
        self.equipment = equipment
        self.isSystemTemplate = isSystemTemplate
        self.createdAt = createdAt
    }
}

@Model
final class WorkoutProgram {
    @Attribute(.unique) var id: UUID
    var title: String
    var detail: String
    var isSystemTemplate: Bool
    var createdAt: Date

    init(
        id: UUID = UUID(),
        title: String,
        detail: String = "",
        isSystemTemplate: Bool = false,
        createdAt: Date = .now
    ) {
        self.id = id
        self.title = title
        self.detail = detail
        self.isSystemTemplate = isSystemTemplate
        self.createdAt = createdAt
    }
}

@Model
final class WorkoutProgramItem {
    @Attribute(.unique) var id: UUID
    var programId: UUID
    var exerciseId: UUID
    var targetSets: Int
    var targetReps: Int
    var sortOrder: Int

    init(
        id: UUID = UUID(),
        programId: UUID,
        exerciseId: UUID,
        targetSets: Int = 3,
        targetReps: Int = 10,
        sortOrder: Int = 0
    ) {
        self.id = id
        self.programId = programId
        self.exerciseId = exerciseId
        self.targetSets = targetSets
        self.targetReps = targetReps
        self.sortOrder = sortOrder
    }
}

@Model
final class WorkoutSession {
    @Attribute(.unique) var id: UUID
    var title: String
    var programId: UUID?
    var startedAt: Date
    var endedAt: Date?
    var notes: String

    init(
        id: UUID = UUID(),
        title: String,
        programId: UUID? = nil,
        startedAt: Date = .now,
        endedAt: Date? = nil,
        notes: String = ""
    ) {
        self.id = id
        self.title = title
        self.programId = programId
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.notes = notes
    }
}

@Model
final class WorkoutSetEntry {
    @Attribute(.unique) var id: UUID
    var sessionId: UUID
    var exerciseId: UUID
    var setIndex: Int
    var reps: Int
    var weightKg: Double
    var completedAt: Date

    init(
        id: UUID = UUID(),
        sessionId: UUID,
        exerciseId: UUID,
        setIndex: Int,
        reps: Int,
        weightKg: Double,
        completedAt: Date = .now
    ) {
        self.id = id
        self.sessionId = sessionId
        self.exerciseId = exerciseId
        self.setIndex = setIndex
        self.reps = reps
        self.weightKg = weightKg
        self.completedAt = completedAt
    }
}

@Model
final class PersonalRecord {
    @Attribute(.unique) var id: UUID
    var exerciseId: UUID
    var weightKg: Double
    var reps: Int
    var recordedAt: Date
    var sourceSetId: UUID?

    init(
        id: UUID = UUID(),
        exerciseId: UUID,
        weightKg: Double,
        reps: Int,
        recordedAt: Date = .now,
        sourceSetId: UUID? = nil
    ) {
        self.id = id
        self.exerciseId = exerciseId
        self.weightKg = weightKg
        self.reps = reps
        self.recordedAt = recordedAt
        self.sourceSetId = sourceSetId
    }

    /// Simple estimated 1RM (Epley): weight * (1 + reps/30)
    var estimatedOneRepMax: Double {
        guard reps > 0 else { return weightKg }
        return weightKg * (1 + Double(reps) / 30.0)
    }
}
