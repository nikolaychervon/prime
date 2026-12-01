import Foundation

struct AnalyticsSnapshot: Equatable, Sendable {
    var workoutSessionsCount: Int
    var totalWorkoutSets: Int
    var personalRecordsCount: Int
    var todayNutritionKcal: Double
    var nutritionGoalKcal: Double
    var monthIncome: Double
    var monthExpense: Double
    var studyMinutesLast7Days: Int
    var learningItemsInProgress: Int
    var averageMood: Double?
    var averageLifeWheel: Double
    var habitActiveCount: Int
    var mediaAssetsCount: Int
    /// Explicitly labeled as estimate / aggregate — not a forecast model.
    var noteRU: String
}

@MainActor
final class AnalyticsService {
    private let fitness: FitnessService
    private let nutrition: NutritionService
    private let finance: FinanceService
    private let learning: LearningService
    private let wellbeing: WellbeingService
    private let habitService: HabitService
    private let lifeAreaRepository: LifeAreaRepository
    private let visualProgress: VisualProgressService

    init(
        fitness: FitnessService,
        nutrition: NutritionService,
        finance: FinanceService,
        learning: LearningService,
        wellbeing: WellbeingService,
        habitService: HabitService,
        lifeAreaRepository: LifeAreaRepository,
        visualProgress: VisualProgressService
    ) {
        self.fitness = fitness
        self.nutrition = nutrition
        self.finance = finance
        self.learning = learning
        self.wellbeing = wellbeing
        self.habitService = habitService
        self.lifeAreaRepository = lifeAreaRepository
        self.visualProgress = visualProgress
    }

    func snapshot(now: Date = .now) throws -> AnalyticsSnapshot {
        let sessions = try fitness.sessions()
        let setsCount = try sessions.map { try fitness.sets(sessionId: $0.id).count }.reduce(0, +)
        let nutritionProgress = try nutrition.progress(on: now)
        let month = try finance.monthSummary(for: now)
        let areas = try lifeAreaRepository.fetchAreas()
        let averageWheel = areas.isEmpty
            ? LifeAreaScoringService.baselineScore
            : areas.map(\.scoreCache).reduce(0, +) / Double(areas.count)

        return AnalyticsSnapshot(
            workoutSessionsCount: sessions.count,
            totalWorkoutSets: setsCount,
            personalRecordsCount: try fitness.personalRecords().count,
            todayNutritionKcal: nutritionProgress.actual.kcal,
            nutritionGoalKcal: nutritionProgress.goal.kcal,
            monthIncome: month.income,
            monthExpense: month.expense,
            studyMinutesLast7Days: try learning.totalMinutes(inLastDays: 7),
            learningItemsInProgress: try learning.items().filter { $0.progress < 1 }.count,
            averageMood: try wellbeing.averageMood(last: 7),
            averageLifeWheel: averageWheel,
            habitActiveCount: try habitService.list().count,
            mediaAssetsCount: try visualProgress.assets().count,
            noteRU: "Агрегаты из локальных данных. Это не прогноз."
        )
    }
}
