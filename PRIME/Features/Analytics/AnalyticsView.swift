import SwiftUI

struct AnalyticsView: View {
    @Environment(\.appContainer) private var container
    @State private var snapshot: AnalyticsSnapshot?
    @State private var errorText: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PRIMESpacing.lg) {
                SectionHeader(
                    title: "Аналитика",
                    subtitle: "Только агрегаты из локальных данных"
                )

                if let errorText {
                    ErrorState(title: "Ошибка агрегации", message: errorText) {
                        refresh()
                    }
                } else if let snapshot {
                    Text(snapshot.noteRU)
                        .font(PRIMETypography.caption)
                        .foregroundStyle(PRIMEColor.warning)

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: PRIMESpacing.sm) {
                        StatCard(title: "Тренировки", value: "\(snapshot.workoutSessionsCount)")
                        StatCard(title: "Подходы", value: "\(snapshot.totalWorkoutSets)")
                        StatCard(title: "PR", value: "\(snapshot.personalRecordsCount)")
                        StatCard(
                            title: "Ккал сегодня",
                            value: String(format: "%.0f", snapshot.todayNutritionKcal),
                            subtitle: String(format: "цель %.0f", snapshot.nutritionGoalKcal)
                        )
                        StatCard(title: "Доход мес.", value: String(format: "%.0f", snapshot.monthIncome))
                        StatCard(title: "Расход мес.", value: String(format: "%.0f", snapshot.monthExpense))
                        StatCard(title: "Учёба 7д, мин", value: "\(snapshot.studyMinutesLast7Days)")
                        StatCard(title: "В обучении", value: "\(snapshot.learningItemsInProgress)")
                        StatCard(title: "Привычки", value: "\(snapshot.habitActiveCount)")
                        StatCard(title: "Медиа", value: "\(snapshot.mediaAssetsCount)")
                        StatCard(
                            title: "Колесо жизни",
                            value: String(format: "%.0f", snapshot.averageLifeWheel)
                        )
                        StatCard(
                            title: "Настроение",
                            value: snapshot.averageMood.map { String(format: "%.1f", $0) } ?? "—"
                        )
                    }

                    MetricChart(
                        title: "Сводка (нормализованные точки)",
                        points: [
                            Double(snapshot.workoutSessionsCount),
                            snapshot.todayNutritionKcal / max(snapshot.nutritionGoalKcal, 1) * 10,
                            snapshot.monthExpense / 10_000,
                            Double(snapshot.studyMinutesLast7Days) / 10,
                            snapshot.averageLifeWheel / 10
                        ]
                    )
                } else {
                    LoadingState(message: "Считаем агрегаты…")
                        .frame(height: 160)
                }
            }
            .padding(PRIMESpacing.md)
        }
        .background(PRIMEColor.background.ignoresSafeArea())
        .navigationTitle("Аналитика")
        .navigationBarTitleDisplayMode(.inline)
        .task { refresh() }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Обновить") { refresh() }
                    .foregroundStyle(PRIMEColor.accentElectric)
            }
        }
    }

    private func refresh() {
        do {
            snapshot = try container.analyticsService.snapshot()
            errorText = nil
        } catch {
            errorText = error.localizedDescription
        }
    }
}
