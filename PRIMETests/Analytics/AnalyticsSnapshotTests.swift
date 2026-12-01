import XCTest
@testable import PRIME

final class AnalyticsSnapshotTests: XCTestCase {
    func testSnapshotNoteDeclaresNonForecast() {
        let snapshot = AnalyticsSnapshot(
            workoutSessionsCount: 1,
            totalWorkoutSets: 2,
            personalRecordsCount: 0,
            todayNutritionKcal: 500,
            nutritionGoalKcal: 2200,
            monthIncome: 10,
            monthExpense: 5,
            studyMinutesLast7Days: 25,
            learningItemsInProgress: 1,
            averageMood: 6,
            averageLifeWheel: 50,
            habitActiveCount: 2,
            mediaAssetsCount: 0,
            noteRU: "Агрегаты из локальных данных. Это не прогноз."
        )
        XCTAssertTrue(snapshot.noteRU.lowercased().contains("не прогноз") || snapshot.noteRU.contains("не прогноз"))
        XCTAssertEqual(snapshot.todayNutritionKcal, 500, accuracy: 0.01)
    }
}
