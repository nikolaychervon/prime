import Foundation
import SwiftData

enum DataWipeError: Error, LocalizedError {
    case saveFailed(String)

    var errorDescription: String? {
        switch self {
        case .saveFailed(let message): return message
        }
    }
}

/// Complete local wipe: all SwiftData entities, on-disk media/finance folders, then fresh seed.
/// UX: after wipe, `UserProfile.onboardingCompleted = false` → RootView shows onboarding again.
@MainActor
final class DataWipeService {
    private let context: ModelContext
    private let seedService: SeedService
    private let appLockService: AppLockService
    private let fileManager: FileManager

    /// Confirmation phrase the user must type (Russian).
    static let confirmationPhrase = "УДАЛИТЬ"

    static let uxNoteRU = """
    После полного сброса удаляются все сущности SwiftData, локальные медиа, финансы на диске и чаты ИИ. \
    Системные шаблоны создаются заново; онбординг запускается снова (имя и прогресс не сохраняются).
    """

    init(
        context: ModelContext,
        seedService: SeedService,
        appLockService: AppLockService,
        fileManager: FileManager = .default
    ) {
        self.context = context
        self.seedService = seedService
        self.appLockService = appLockService
        self.fileManager = fileManager
    }

    func wipeAllLocalData() throws {
        try deleteAllEntities()
        do {
            try context.save()
        } catch {
            throw DataWipeError.saveFailed(error.localizedDescription)
        }

        removeDirectoryIfExists(BackupExclusionService.mediaDirectoryURL(fileManager: fileManager))
        removeDirectoryIfExists(BackupExclusionService.financeDirectoryURL(fileManager: fileManager))

        appLockService.clearLock()

        try seedService.ensureBaselineData()

        if let profile = try context.fetch(FetchDescriptor<UserProfile>()).first {
            profile.displayName = ""
            profile.onboardingCompleted = false
            profile.sloganAcknowledged = false
            try context.save()
        }
    }

    private func deleteAllEntities() throws {
        try deleteFetched(FetchDescriptor<AIChatMessage>())
        try deleteFetched(FetchDescriptor<AIChatThread>())
        try deleteFetched(FetchDescriptor<StudyNote>())
        try deleteFetched(FetchDescriptor<BodyMeasurement>())
        try deleteFetched(FetchDescriptor<PersonalReward>())
        try deleteFetched(FetchDescriptor<CharacterTitleUnlock>())
        try deleteFetched(FetchDescriptor<SkillUnlock>())
        try deleteFetched(FetchDescriptor<ProgressComparison>())
        try deleteFetched(FetchDescriptor<MediaAsset>())
        try deleteFetched(FetchDescriptor<WorkoutSetEntry>())
        try deleteFetched(FetchDescriptor<WorkoutSession>())
        try deleteFetched(FetchDescriptor<WorkoutProgramItem>())
        try deleteFetched(FetchDescriptor<WorkoutProgram>())
        try deleteFetched(FetchDescriptor<PersonalRecord>())
        try deleteFetched(FetchDescriptor<Exercise>())
        try deleteFetched(FetchDescriptor<MealItem>())
        try deleteFetched(FetchDescriptor<MealEntry>())
        try deleteFetched(FetchDescriptor<FoodProduct>())
        try deleteFetched(FetchDescriptor<NutritionDayGoal>())
        try deleteFetched(FetchDescriptor<FinanceTransaction>())
        try deleteFetched(FetchDescriptor<BudgetLimit>())
        try deleteFetched(FetchDescriptor<SavingsGoal>())
        try deleteFetched(FetchDescriptor<InvestmentHolding>())
        try deleteFetched(FetchDescriptor<FinanceCategory>())
        try deleteFetched(FetchDescriptor<StudySession>())
        try deleteFetched(FetchDescriptor<LearningItem>())
        try deleteFetched(FetchDescriptor<HabitCompletion>())
        try deleteFetched(FetchDescriptor<Habit>())
        try deleteFetched(FetchDescriptor<RoutineCompletion>())
        try deleteFetched(FetchDescriptor<LifestyleRoutine>())
        try deleteFetched(FetchDescriptor<SleepLog>())
        try deleteFetched(FetchDescriptor<MoodJournalEntry>())
        try deleteFetched(FetchDescriptor<SocialLog>())
        try deleteFetched(FetchDescriptor<AppearanceLog>())
        try deleteFetched(FetchDescriptor<CalendarEvent>())
        try deleteFetched(FetchDescriptor<AchievementUnlock>())
        try deleteFetched(FetchDescriptor<Quest>())
        try deleteFetched(FetchDescriptor<Goal>())
        try deleteFetched(FetchDescriptor<LifeAreaSignal>())
        try deleteFetched(FetchDescriptor<LifeAreaRecord>())
        try deleteFetched(FetchDescriptor<XPAwardLedgerEntry>())
        try deleteFetched(FetchDescriptor<CharacterProgress>())
        try deleteFetched(FetchDescriptor<AppSettings>())
        try deleteFetched(FetchDescriptor<UserProfile>())
    }

    private func deleteFetched<T: PersistentModel>(_ descriptor: FetchDescriptor<T>) throws {
        for row in try context.fetch(descriptor) {
            context.delete(row)
        }
    }

    private func removeDirectoryIfExists(_ url: URL) {
        if fileManager.fileExists(atPath: url.path) {
            try? fileManager.removeItem(at: url)
        }
    }
}
