import Foundation

enum HabitServiceError: Error, LocalizedError, Equatable {
    case alreadyCompletedToday
    case invalidTitle

    var errorDescription: String? {
        switch self {
        case .alreadyCompletedToday: return "Привычка уже отмечена сегодня"
        case .invalidTitle: return "Название привычки пустое"
        }
    }
}

struct HabitCheckInResult: Equatable {
    let streak: HabitStreakResult
    let xp: XPAwardResult
    let newlyUnlocked: [String]
}

@MainActor
final class HabitService {
    private let repository: HabitRepository
    private let xpService: XPService
    private let progressHooks: ProgressHooks
    private let calendar: Calendar

    init(
        repository: HabitRepository,
        xpService: XPService,
        progressHooks: ProgressHooks,
        calendar: Calendar = .current
    ) {
        self.repository = repository
        self.xpService = xpService
        self.progressHooks = progressHooks
        self.calendar = calendar
    }

    func list(includeArchived: Bool = false) throws -> [Habit] {
        try repository.fetchHabits(includeArchived: includeArchived)
    }

    func create(
        title: String,
        detail: String,
        area: LifeAreaKind?,
        schedule: HabitSchedule,
        xpReward: Int
    ) throws -> Habit {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw HabitServiceError.invalidTitle }
        let habit = Habit(
            title: trimmed,
            detail: detail,
            area: area,
            schedule: schedule,
            xpReward: max(xpReward, 1)
        )
        try repository.save(habit)
        return habit
    }

    func archive(_ habit: Habit) throws {
        habit.isArchived = true
        try repository.save(habit)
    }

    func delete(_ habit: Habit) throws {
        try repository.delete(habit)
    }

    func streak(for habit: Habit, asOf date: Date = .now) throws -> HabitStreakResult {
        let completions = try repository.fetchCompletions(habitId: habit.id)
        return HabitStreakCalculator.calculate(
            completionDayStarts: completions.map(\.dayStart),
            asOf: date,
            calendar: calendar,
            schedule: habit.schedule
        )
    }

    func isCompleted(_ habit: Habit, on date: Date = .now) throws -> Bool {
        let day = HabitDayKey.startOfDay(for: date, calendar: calendar)
        return try repository.fetchCompletion(habitId: habit.id, dayStart: day) != nil
    }

    @discardableResult
    func checkIn(_ habit: Habit, on date: Date = .now) throws -> HabitCheckInResult {
        let day = HabitDayKey.startOfDay(for: date, calendar: calendar)
        if try repository.fetchCompletion(habitId: habit.id, dayStart: day) != nil {
            throw HabitServiceError.alreadyCompletedToday
        }

        let completion = HabitCompletion(habitId: habit.id, dayStart: day, completedAt: date)
        try repository.saveCompletion(completion)

        let xpResult = try xpService.award(
            sourceKey: completion.awardSourceKey,
            amount: habit.xpReward,
            reason: "Привычка: \(habit.title)",
            at: date
        )

        let streak = try streak(for: habit, asOf: date)
        let unlocked = try progressHooks.refreshAchievements(at: date)
        return HabitCheckInResult(
            streak: streak,
            xp: xpResult,
            newlyUnlocked: unlocked.map(\.id)
        )
    }

    func bestStreakAcrossHabits(asOf date: Date = .now) throws -> Int {
        let habits = try repository.fetchHabits(includeArchived: true)
        var best = 0
        for habit in habits {
            let result = try streak(for: habit, asOf: date)
            best = max(best, result.currentStreak, result.longestStreak)
        }
        return best
    }
}
