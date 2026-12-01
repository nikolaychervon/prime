import Foundation
import SwiftData

enum PersistenceController {
    static let schema = Schema([
        UserProfile.self,
        CharacterProgress.self,
        XPAwardLedgerEntry.self,
        LifeAreaRecord.self,
        LifeAreaSignal.self,
        AppSettings.self,
        Quest.self,
        Goal.self,
        Habit.self,
        HabitCompletion.self,
        CalendarEvent.self,
        AchievementUnlock.self,
        Exercise.self,
        WorkoutProgram.self,
        WorkoutProgramItem.self,
        WorkoutSession.self,
        WorkoutSetEntry.self,
        PersonalRecord.self,
        FoodProduct.self,
        MealEntry.self,
        MealItem.self,
        NutritionDayGoal.self,
        FinanceCategory.self,
        FinanceTransaction.self,
        BudgetLimit.self,
        SavingsGoal.self,
        InvestmentHolding.self,
        LearningItem.self,
        StudySession.self,
        AppearanceLog.self,
        SocialLog.self,
        MoodJournalEntry.self,
        SleepLog.self,
        LifestyleRoutine.self,
        RoutineCompletion.self,
        MediaAsset.self,
        ProgressComparison.self,
        AIChatThread.self,
        AIChatMessage.self,
        SkillUnlock.self,
        CharacterTitleUnlock.self,
        PersonalReward.self,
        BodyMeasurement.self,
        StudyNote.self
    ])

    static func makeContainer(inMemory: Bool = false) throws -> ModelContainer {
        let configuration = ModelConfiguration(
            "PRIME",
            schema: schema,
            isStoredInMemoryOnly: inMemory,
            allowsSave: true
        )
        return try ModelContainer(for: schema, configurations: [configuration])
    }
}
