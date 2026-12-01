import Foundation
import SwiftData

@MainActor
final class FitnessService {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func exercises() throws -> [Exercise] {
        try context.fetch(FetchDescriptor<Exercise>(sortBy: [SortDescriptor(\.name)]))
    }

    func programs() throws -> [WorkoutProgram] {
        try context.fetch(FetchDescriptor<WorkoutProgram>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)]))
    }

    func sessions() throws -> [WorkoutSession] {
        try context.fetch(FetchDescriptor<WorkoutSession>(sortBy: [SortDescriptor(\.startedAt, order: .reverse)]))
    }

    func personalRecords() throws -> [PersonalRecord] {
        try context.fetch(FetchDescriptor<PersonalRecord>(sortBy: [SortDescriptor(\.recordedAt, order: .reverse)]))
    }

    func programItems(programId: UUID) throws -> [WorkoutProgramItem] {
        let id = programId
        let predicate = #Predicate<WorkoutProgramItem> { $0.programId == id }
        return try context.fetch(
            FetchDescriptor(predicate: predicate, sortBy: [SortDescriptor(\.sortOrder)])
        )
    }

    func sets(sessionId: UUID) throws -> [WorkoutSetEntry] {
        let id = sessionId
        let predicate = #Predicate<WorkoutSetEntry> { $0.sessionId == id }
        return try context.fetch(
            FetchDescriptor(predicate: predicate, sortBy: [SortDescriptor(\.setIndex)])
        )
    }

    func addExercise(name: String, muscle: MuscleGroup, equipment: String = "") throws -> Exercise {
        let exercise = Exercise(name: name, muscle: muscle, equipment: equipment)
        context.insert(exercise)
        try context.save()
        return exercise
    }

    func createProgram(title: String, detail: String, exerciseIds: [UUID]) throws -> WorkoutProgram {
        let program = WorkoutProgram(title: title, detail: detail)
        context.insert(program)
        for (index, exerciseId) in exerciseIds.enumerated() {
            context.insert(
                WorkoutProgramItem(
                    programId: program.id,
                    exerciseId: exerciseId,
                    sortOrder: index
                )
            )
        }
        try context.save()
        return program
    }

    func startSession(title: String, programId: UUID? = nil) throws -> WorkoutSession {
        let session = WorkoutSession(title: title, programId: programId)
        context.insert(session)
        try context.save()
        return session
    }

    @discardableResult
    func logSet(
        sessionId: UUID,
        exerciseId: UUID,
        setIndex: Int,
        reps: Int,
        weightKg: Double
    ) throws -> (WorkoutSetEntry, PersonalRecord?) {
        let entry = WorkoutSetEntry(
            sessionId: sessionId,
            exerciseId: exerciseId,
            setIndex: setIndex,
            reps: reps,
            weightKg: weightKg
        )
        context.insert(entry)

        let pr = try maybeUpdatePR(exerciseId: exerciseId, reps: reps, weightKg: weightKg, sourceSetId: entry.id)
        try context.save()
        return (entry, pr)
    }

    func finishSession(_ session: WorkoutSession) throws {
        session.endedAt = .now
        try context.save()
    }

    /// PR if estimated 1RM improves vs best existing for exercise.
    private func maybeUpdatePR(
        exerciseId: UUID,
        reps: Int,
        weightKg: Double,
        sourceSetId: UUID
    ) throws -> PersonalRecord? {
        let id = exerciseId
        let predicate = #Predicate<PersonalRecord> { $0.exerciseId == id }
        let existing = try context.fetch(FetchDescriptor(predicate: predicate))
        let candidate = PersonalRecord(
            exerciseId: exerciseId,
            weightKg: weightKg,
            reps: reps,
            sourceSetId: sourceSetId
        )
        let bestExisting = existing.map(\.estimatedOneRepMax).max() ?? 0
        guard candidate.estimatedOneRepMax > bestExisting + 0.01 else { return nil }
        context.insert(candidate)
        return candidate
    }

    func seedLibraryIfNeeded() throws {
        let existing = try exercises()
        guard !existing.contains(where: \.isSystemTemplate) else { return }

        let templates: [(String, MuscleGroup, String)] = [
            ("Жим лёжа", .chest, "штанга"),
            ("Приседания со штангой", .legs, "штанга"),
            ("Тяга в наклоне", .back, "штанга"),
            ("Жим стоя", .shoulders, "штанга"),
            ("Подтягивания", .back, "турник"),
            ("Отжимания", .chest, "вес тела"),
            ("Планка", .core, "вес тела"),
            ("Выпады", .legs, "гантели"),
            ("Сгибания на бицепс", .arms, "гантели"),
            ("Бёрпи", .cardio, "вес тела")
        ]

        var created: [Exercise] = []
        for item in templates {
            let exercise = Exercise(
                name: item.0,
                muscle: item.1,
                equipment: item.2,
                isSystemTemplate: true
            )
            context.insert(exercise)
            created.append(exercise)
        }

        let program = WorkoutProgram(
            title: "Базовый фуллбади",
            detail: "Системный шаблон программы",
            isSystemTemplate: true
        )
        context.insert(program)
        let picks = Array(created.prefix(5))
        for (index, exercise) in picks.enumerated() {
            context.insert(
                WorkoutProgramItem(
                    programId: program.id,
                    exerciseId: exercise.id,
                    targetSets: 3,
                    targetReps: index == 4 ? 12 : 8,
                    sortOrder: index
                )
            )
        }
        try context.save()
    }
}
