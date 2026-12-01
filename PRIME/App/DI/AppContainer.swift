import Foundation
import SwiftData
import SwiftUI

@MainActor
final class AppContainer: ObservableObject {
    let modelContainer: ModelContainer
    let modelContext: ModelContext

    let profileRepository: ProfileRepository
    let characterRepository: CharacterRepository
    let lifeAreaRepository: LifeAreaRepository
    let settingsRepository: SettingsRepository
    let goalRepository: GoalRepository
    let questRepository: QuestRepository
    let habitRepository: HabitRepository
    let calendarEventRepository: CalendarEventRepository

    let xpService: XPService
    let lifeAreaScoringService: LifeAreaScoringService
    let achievementService: AchievementService
    let skillTreeService: SkillTreeService
    let rewardService: RewardService
    let progressHooks: ProgressHooks
    let goalService: GoalService
    let questService: QuestService
    let habitService: HabitService
    let calendarService: CalendarService
    let fitnessService: FitnessService
    let nutritionService: NutritionService
    let financeService: FinanceService
    let learningService: LearningService
    let wellbeingService: WellbeingService
    let visualProgressService: VisualProgressService
    let analyticsService: AnalyticsService
    let notificationService: NotificationService
    let appLockService: AppLockService
    let aiChatService: AIChatService
    let dataWipeService: DataWipeService
    let aiProvider: AIProvider
    let seedService: SeedService

    init(
        modelContainer: ModelContainer,
        aiProvider: AIProvider = DisconnectedAIProvider()
    ) {
        self.modelContainer = modelContainer
        self.modelContext = modelContainer.mainContext
        self.aiProvider = aiProvider
        self.appLockService = AppLockService()
        self.notificationService = NotificationService()

        self.profileRepository = SwiftDataProfileRepository(context: modelContext)
        self.characterRepository = SwiftDataCharacterRepository(context: modelContext)
        self.lifeAreaRepository = SwiftDataLifeAreaRepository(context: modelContext)
        self.settingsRepository = SwiftDataSettingsRepository(context: modelContext)
        self.goalRepository = SwiftDataGoalRepository(context: modelContext)
        self.questRepository = SwiftDataQuestRepository(context: modelContext)
        self.habitRepository = SwiftDataHabitRepository(context: modelContext)
        self.calendarEventRepository = SwiftDataCalendarEventRepository(context: modelContext)

        self.xpService = XPService(
            characterRepository: characterRepository,
            ledgerStore: SwiftDataXPAwardLedgerStore(context: modelContext)
        )
        self.lifeAreaScoringService = LifeAreaScoringService(repository: lifeAreaRepository)
        self.achievementService = AchievementService(
            unlockStore: SwiftDataAchievementUnlockStore(context: modelContext)
        )
        self.skillTreeService = SkillTreeService(context: modelContext)
        self.rewardService = RewardService(context: modelContext)

        let streakBridge = StreakBridge()
        self.progressHooks = ProgressHooks(
            xpService: xpService,
            questRepository: questRepository,
            achievementService: achievementService,
            bestStreakProvider: { try streakBridge.bestStreak() },
            skillTreeService: skillTreeService,
            rewardService: rewardService
        )
        self.goalService = GoalService(repository: goalRepository)
        self.questService = QuestService(
            repository: questRepository,
            xpService: xpService,
            progressHooks: progressHooks
        )
        self.habitService = HabitService(
            repository: habitRepository,
            xpService: xpService,
            progressHooks: progressHooks
        )
        streakBridge.bind { [habitService] in
            try habitService.bestStreakAcrossHabits()
        }
        self.calendarService = CalendarService(repository: calendarEventRepository)
        self.fitnessService = FitnessService(context: modelContext)
        self.nutritionService = NutritionService(context: modelContext)
        self.financeService = FinanceService(context: modelContext)
        self.learningService = LearningService(
            context: modelContext,
            xpService: xpService,
            progressHooks: progressHooks
        )
        self.wellbeingService = WellbeingService(
            context: modelContext,
            lifeAreaScoring: lifeAreaScoringService
        )
        self.visualProgressService = VisualProgressService(context: modelContext)
        self.analyticsService = AnalyticsService(
            fitness: fitnessService,
            nutrition: nutritionService,
            finance: financeService,
            learning: learningService,
            wellbeing: wellbeingService,
            habitService: habitService,
            lifeAreaRepository: lifeAreaRepository,
            visualProgress: visualProgressService
        )
        self.aiChatService = AIChatService(context: modelContext)
        self.seedService = SeedService(
            profileRepository: profileRepository,
            characterRepository: characterRepository,
            lifeAreaRepository: lifeAreaRepository,
            settingsRepository: settingsRepository,
            questRepository: questRepository,
            habitRepository: habitRepository,
            fitnessService: fitnessService,
            nutritionService: nutritionService,
            financeService: financeService
        )
        self.dataWipeService = DataWipeService(
            context: modelContext,
            seedService: seedService,
            appLockService: appLockService
        )
    }

    static func bootstrap(inMemory: Bool = false) -> AppContainer {
        let container = try! PersistenceController.makeContainer(inMemory: inMemory)
        let app = AppContainer(modelContainer: container)
        try? app.seedService.ensureBaselineData()
        return app
    }
}

@MainActor
final class StreakBridge {
    private var provider: (() throws -> Int)?

    func bind(_ provider: @escaping () throws -> Int) {
        self.provider = provider
    }

    func bestStreak() throws -> Int {
        try provider?() ?? 0
    }
}

private enum AppContainerKey: EnvironmentKey {
    @MainActor static let defaultValue = AppContainer.bootstrap(inMemory: true)
}

extension EnvironmentValues {
    var appContainer: AppContainer {
        get { self[AppContainerKey.self] }
        set { self[AppContainerKey.self] = newValue }
    }
}
