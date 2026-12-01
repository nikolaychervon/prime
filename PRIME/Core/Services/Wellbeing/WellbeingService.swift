import Foundation
import SwiftData

@MainActor
final class WellbeingService {
    private let context: ModelContext
    private let lifeAreaScoring: LifeAreaScoringService?
    private let calendar: Calendar

    init(
        context: ModelContext,
        lifeAreaScoring: LifeAreaScoringService? = nil,
        calendar: Calendar = .current
    ) {
        self.context = context
        self.lifeAreaScoring = lifeAreaScoring
        self.calendar = calendar
    }

    // MARK: Appearance

    func appearanceLogs() throws -> [AppearanceLog] {
        try context.fetch(FetchDescriptor<AppearanceLog>(sortBy: [SortDescriptor(\.recordedAt, order: .reverse)]))
    }

    func addAppearance(title: String, rating: Int, notes: String) throws -> AppearanceLog {
        let log = AppearanceLog(title: title, notes: notes, rating: rating)
        context.insert(log)
        try context.save()
        try pushSignal(area: .appearance, key: "appearance_rating", value: Double(rating) * 10)
        return log
    }

    // MARK: Social

    func socialLogs() throws -> [SocialLog] {
        try context.fetch(FetchDescriptor<SocialLog>(sortBy: [SortDescriptor(\.recordedAt, order: .reverse)]))
    }

    func addSocial(title: String, peopleCount: Int, energyDelta: Int, notes: String) throws -> SocialLog {
        let log = SocialLog(title: title, notes: notes, peopleCount: peopleCount, energyDelta: energyDelta)
        context.insert(log)
        try context.save()
        let score = min(max(50 + Double(energyDelta) * 8 + Double(min(peopleCount, 5)) * 4, 0), 100)
        try pushSignal(area: .social, key: "social_interaction", value: score)
        return log
    }

    // MARK: Mental / mood

    func moodEntries() throws -> [MoodJournalEntry] {
        try context.fetch(FetchDescriptor<MoodJournalEntry>(sortBy: [SortDescriptor(\.recordedAt, order: .reverse)]))
    }

    func addMood(score: Int, body: String, tags: [String]) throws -> MoodJournalEntry {
        let entry = MoodJournalEntry(moodScore: score, body: body, tags: tags)
        context.insert(entry)
        try context.save()
        try pushSignal(area: .mental, key: "mood_score", value: Double(score) * 10)
        return entry
    }

    func averageMood(last n: Int = 7) throws -> Double? {
        let rows = Array(try moodEntries().prefix(n))
        guard !rows.isEmpty else { return nil }
        return Double(rows.map(\.moodScore).reduce(0, +)) / Double(rows.count)
    }

    // MARK: Lifestyle / sleep / routines

    func sleepLogs() throws -> [SleepLog] {
        try context.fetch(FetchDescriptor<SleepLog>(sortBy: [SortDescriptor(\.dayStart, order: .reverse)]))
    }

    func addSleep(hours: Double, quality: Int, on day: Date = .now, notes: String = "") throws -> SleepLog {
        let dayStart = calendar.startOfDay(for: day)
        let log = SleepLog(dayStart: dayStart, hours: hours, quality: quality, notes: notes)
        context.insert(log)
        try context.save()
        let hoursScore = min(max((hours / 8.0) * 70, 0), 70)
        let qualityScore = Double(quality) * 3
        try pushSignal(area: .lifestyle, key: "sleep", value: min(hoursScore + qualityScore, 100))
        return log
    }

    func routines() throws -> [LifestyleRoutine] {
        let predicate = #Predicate<LifestyleRoutine> { $0.isArchived == false }
        return try context.fetch(
            FetchDescriptor(predicate: predicate, sortBy: [SortDescriptor(\.createdAt, order: .reverse)])
        )
    }

    func addRoutine(title: String, timeOfDay: String, detail: String = "") throws -> LifestyleRoutine {
        let routine = LifestyleRoutine(title: title, detail: detail, timeOfDay: timeOfDay)
        context.insert(routine)
        try context.save()
        return routine
    }

    func completeRoutine(_ routine: LifestyleRoutine, on day: Date = .now) throws {
        let dayStart = calendar.startOfDay(for: day)
        let rid = routine.id
        let predicate = #Predicate<RoutineCompletion> { row in
            row.routineId == rid && row.dayStart == dayStart
        }
        if try context.fetch(FetchDescriptor(predicate: predicate)).first != nil {
            return
        }
        context.insert(RoutineCompletion(routineId: routine.id, dayStart: dayStart))
        try context.save()
        try pushSignal(area: .lifestyle, key: "routine_\(routine.id.uuidString.prefix(8))", value: 80)
    }

    func isRoutineCompleted(_ routine: LifestyleRoutine, on day: Date = .now) throws -> Bool {
        let dayStart = calendar.startOfDay(for: day)
        let rid = routine.id
        let predicate = #Predicate<RoutineCompletion> { row in
            row.routineId == rid && row.dayStart == dayStart
        }
        return try context.fetch(FetchDescriptor(predicate: predicate)).first != nil
    }

    private func pushSignal(area: LifeAreaKind, key: String, value: Double) throws {
        guard let lifeAreaScoring else { return }
        // Insert via scoring's repository path is cleaner; use context insert + recalculate.
        context.insert(
            LifeAreaSignal(area: area, key: key, value: value, weight: 1, isSystemTemplate: false)
        )
        try context.save()
        _ = try lifeAreaScoring.recalculateAndPersist(area: area)
    }
}
