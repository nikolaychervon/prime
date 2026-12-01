import SwiftUI
import SwiftData

struct HabitsView: View {
    @Environment(\.appContainer) private var container
    @Query(
        filter: #Predicate<Habit> { habit in habit.isArchived == false },
        sort: \Habit.createdAt,
        order: .reverse
    )
    private var habits: [Habit]
    @State private var showCreate = false
    @State private var banner: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PRIMESpacing.lg) {
                SectionHeader(
                    title: "Привычки",
                    subtitle: "Серии считаются по реальным отметкам"
                )

                if let banner {
                    Text(banner)
                        .font(PRIMETypography.caption)
                        .foregroundStyle(PRIMEColor.success)
                }

                if habits.isEmpty {
                    EmptyState(
                        title: "Привычек нет",
                        message: "Создайте привычку или используйте системный шаблон после сида.",
                        systemImage: "flame"
                    )
                } else {
                    ForEach(habits, id: \.id) { habit in
                        HabitDetailCard(habit: habit) { text in
                            banner = text
                        }
                    }
                }
            }
            .padding(PRIMESpacing.md)
        }
        .background(PRIMEColor.background.ignoresSafeArea())
        .navigationTitle("Привычки")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showCreate = true
                } label: {
                    Image(systemName: "plus")
                        .foregroundStyle(PRIMEColor.accentElectric)
                }
            }
        }
        .sheet(isPresented: $showCreate) {
            CreateHabitSheet { title, detail, area, schedule, xp in
                do {
                    _ = try container.habitService.create(
                        title: title,
                        detail: detail,
                        area: area,
                        schedule: schedule,
                        xpReward: xp
                    )
                    banner = "Привычка создана"
                } catch {
                    banner = error.localizedDescription
                }
            }
        }
    }
}

private struct HabitDetailCard: View {
    @Environment(\.appContainer) private var container
    let habit: Habit
    var onBanner: (String) -> Void

    @State private var streak = HabitStreakResult(currentStreak: 0, longestStreak: 0)
    @State private var doneToday = false
    @State private var error: String?

    var body: some View {
        PRIMECard {
            VStack(alignment: .leading, spacing: PRIMESpacing.sm) {
                HStack {
                    VStack(alignment: .leading, spacing: PRIMESpacing.xxs) {
                        Text(habit.title)
                            .font(PRIMETypography.headline)
                            .foregroundStyle(PRIMEColor.textPrimary)
                        Text("\(habit.schedule.titleRU) · +\(habit.xpReward) XP")
                            .font(PRIMETypography.caption)
                            .foregroundStyle(PRIMEColor.textSecondary)
                        if habit.isSystemTemplate {
                            Text("Системный шаблон")
                                .font(PRIMETypography.caption)
                                .foregroundStyle(PRIMEColor.textTertiary)
                        }
                    }
                    Spacer()
                    VStack(alignment: .trailing) {
                        Text("\(streak.currentStreak)")
                            .font(PRIMETypography.title)
                            .foregroundStyle(PRIMEColor.accentElectric)
                        Text("серия")
                            .font(PRIMETypography.caption)
                            .foregroundStyle(PRIMEColor.textTertiary)
                    }
                }

                ProgressBar(progress: min(Double(streak.currentStreak) / 7.0, 1))
                Text("Рекорд: \(streak.longestStreak) дн.")
                    .font(PRIMETypography.caption)
                    .foregroundStyle(PRIMEColor.textSecondary)

                if let error {
                    Text(error)
                        .font(PRIMETypography.caption)
                        .foregroundStyle(PRIMEColor.warning)
                }

                HStack {
                    PRIMEButton(
                        title: doneToday ? "Уже сегодня" : "Отметить",
                        style: doneToday ? .ghost : .primary,
                        isEnabled: !doneToday
                    ) {
                        checkIn()
                    }
                    Button("Архив") {
                        try? container.habitService.archive(habit)
                    }
                    .foregroundStyle(PRIMEColor.textSecondary)
                }
            }
        }
        .task { refresh() }
    }

    private func refresh() {
        do {
            streak = try container.habitService.streak(for: habit)
            doneToday = try container.habitService.isCompleted(habit)
            error = nil
        } catch {
            self.error = error.localizedDescription
        }
    }

    private func checkIn() {
        do {
            let result = try container.habitService.checkIn(habit)
            streak = result.streak
            doneToday = true
            var text = "Привычка отмечена"
            if case .awarded(let amount, _, _) = result.xp {
                text += " · +\(amount) XP"
            }
            if !result.newlyUnlocked.isEmpty {
                text += " · ачивки"
            }
            onBanner(text)
            error = nil
        } catch {
            self.error = error.localizedDescription
        }
    }
}

struct CreateHabitSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var detail = ""
    @State private var area: LifeAreaKind = .discipline
    @State private var schedule: HabitSchedule = .daily
    @State private var xp: Double = 10

    let onCreate: (String, String, LifeAreaKind?, HabitSchedule, Int) -> Void

    var body: some View {
        NavigationStack {
            Form {
                TextField("Название", text: $title)
                TextField("Описание", text: $detail, axis: .vertical)
                Picker("Расписание", selection: $schedule) {
                    ForEach(HabitSchedule.allCases, id: \.self) { item in
                        Text(item.titleRU).tag(item)
                    }
                }
                Picker("Область", selection: $area) {
                    ForEach(LifeAreaKind.allCases) { kind in
                        Text(kind.titleRU).tag(kind)
                    }
                }
                Stepper("XP: \(Int(xp))", value: $xp, in: 1...50, step: 1)
            }
            .scrollContentBackground(.hidden)
            .background(PRIMEColor.background)
            .navigationTitle("Новая привычка")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Создать") {
                        onCreate(title, detail, area, schedule, Int(xp))
                        dismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}
