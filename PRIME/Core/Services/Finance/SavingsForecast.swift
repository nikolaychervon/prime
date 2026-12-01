import Foundation

struct SavingsForecast: Equatable, Sendable {
    /// Labeled estimate — not a guaranteed projection.
    let estimatedDaysToGoal: Int?
    let dailyRequired: Double?
    let noteRU: String

    static func estimate(
        current: Double,
        target: Double,
        averageDailyContribution: Double
    ) -> SavingsForecast {
        let remaining = max(target - current, 0)
        guard remaining > 0 else {
            return SavingsForecast(
                estimatedDaysToGoal: 0,
                dailyRequired: 0,
                noteRU: "Цель достигнута. Оценка, не прогноз-гарантия."
            )
        }
        if averageDailyContribution <= 0 {
            return SavingsForecast(
                estimatedDaysToGoal: nil,
                dailyRequired: nil,
                noteRU: "Недостаточно данных о взносах. Оценка недоступна."
            )
        }
        let days = Int(ceil(remaining / averageDailyContribution))
        return SavingsForecast(
            estimatedDaysToGoal: days,
            dailyRequired: averageDailyContribution,
            noteRU: "Оценка по среднему дневному взносу. Это не финансовый прогноз."
        )
    }
}
