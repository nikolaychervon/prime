import Foundation

/// Seeds baseline local rows. Templates are marked; no fake achievement/history.
@MainActor
final class SeedService {
    private let profileRepository: ProfileRepository
    private let characterRepository: CharacterRepository
    private let lifeAreaRepository: LifeAreaRepository
    private let settingsRepository: SettingsRepository
    private let questRepository: QuestRepository
    private let habitRepository: HabitRepository
    private let fitnessService: FitnessService
    private let nutritionService: NutritionService
    private let financeService: FinanceService

    init(
        profileRepository: ProfileRepository,
        characterRepository: CharacterRepository,
        lifeAreaRepository: LifeAreaRepository,
        settingsRepository: SettingsRepository,
        questRepository: QuestRepository,
        habitRepository: HabitRepository,
        fitnessService: FitnessService,
        nutritionService: NutritionService,
        financeService: FinanceService
    ) {
        self.profileRepository = profileRepository
        self.characterRepository = characterRepository
        self.lifeAreaRepository = lifeAreaRepository
        self.settingsRepository = settingsRepository
        self.questRepository = questRepository
        self.habitRepository = habitRepository
        self.fitnessService = fitnessService
        self.nutritionService = nutritionService
        self.financeService = financeService
    }

    func ensureBaselineData() throws {
        if try profileRepository.fetchProfile() == nil {
            try profileRepository.saveProfile(UserProfile())
        }

        if try characterRepository.fetchCharacter() == nil {
            try characterRepository.saveCharacter(CharacterProgress())
        }

        if try settingsRepository.fetchSettings() == nil {
            try settingsRepository.saveSettings(AppSettings())
        }

        let existingAreas = try lifeAreaRepository.fetchAreas()
        let existingKinds = Set(existingAreas.map(\.area))
        for kind in LifeAreaKind.allCases where !existingKinds.contains(kind) {
            try lifeAreaRepository.upsertArea(
                LifeAreaRecord(area: kind, scoreCache: LifeAreaScoringService.baselineScore)
            )
        }

        try seedSystemTemplatesIfNeeded()
        try fitnessService.seedLibraryIfNeeded()
        try nutritionService.seedProductsIfNeeded()
        try financeService.seedCategoriesIfNeeded()
    }

    private func seedSystemTemplatesIfNeeded() throws {
        let quests = try questRepository.fetchQuests()
        if !quests.contains(where: { $0.isSystemTemplate }) {
            try questRepository.save(
                Quest(
                    title: "Собрать стартовое досье",
                    detail: "Заполните имя и отметьте первую привычку. Системный шаблон.",
                    status: .available,
                    xpReward: 30,
                    area: .discipline,
                    isSystemTemplate: true
                )
            )
            try questRepository.save(
                Quest(
                    title: "Отметить область развития",
                    detail: "Откройте «Развитие» и просмотрите колесо жизни.",
                    status: .available,
                    xpReward: 20,
                    area: .lifestyle,
                    isSystemTemplate: true
                )
            )
        }

        let habits = try habitRepository.fetchHabits(includeArchived: true)
        if !habits.contains(where: { $0.isSystemTemplate }) {
            try habitRepository.save(
                Habit(
                    title: "Вода утром",
                    detail: "Системный шаблон привычки",
                    area: .physical,
                    schedule: .daily,
                    xpReward: 8,
                    isSystemTemplate: true
                )
            )
            try habitRepository.save(
                Habit(
                    title: "25 минут фокуса",
                    detail: "Системный шаблон привычки",
                    area: .intellect,
                    schedule: .weekdays,
                    xpReward: 12,
                    isSystemTemplate: true
                )
            )
        }
    }
}
