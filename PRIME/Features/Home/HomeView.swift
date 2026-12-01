import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.appContainer) private var container
    @Query private var profiles: [UserProfile]
    @Query private var characters: [CharacterProgress]
    @Query private var areas: [LifeAreaRecord]
    @Query private var settingsList: [AppSettings]
    @Query(sort: \Quest.createdAt, order: .reverse) private var quests: [Quest]
    @Query(filter: #Predicate<Habit> { habit in habit.isArchived == false }, sort: \Habit.createdAt)
    private var habits: [Habit]
    @Query(filter: #Predicate<Goal> { goal in goal.statusRaw == "active" }, sort: \Goal.updatedAt, order: .reverse)
    private var activeGoals: [Goal]

    private var settings: AppSettings? { settingsList.first }

    private var greetingName: String {
        let name = profiles.first?.displayName.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return name.isEmpty ? "охотник" : name
    }

    private var todayQuests: [Quest] {
        quests.filter { $0.status == .active || $0.status == .available }.prefix(3).map { $0 }
    }

    private var wheelSlices: [LifeWheelSlice] {
        LifeAreaKind.allCases.map { kind in
            LifeWheelSlice(
                area: kind,
                score: areas.first(where: { $0.area == kind })?.scoreCache
                    ?? LifeAreaScoringService.baselineScore
            )
        }
    }

    private var averageScore: Double {
        guard !wheelSlices.isEmpty else { return LifeAreaScoringService.baselineScore }
        return wheelSlices.map(\.score).reduce(0, +) / Double(wheelSlices.count)
    }

    private var cardOrder: [DashboardCardID] {
        DashboardOrderStore.parse(settings?.dashboardCardOrderJSON ?? "")
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: PRIMESpacing.lg) {
                    header
                    ForEach(cardOrder) { card in
                        cardView(card)
                    }
                }
                .padding(PRIMESpacing.md)
            }
            .background(PRIMEColor.background.ignoresSafeArea())
            .navigationTitle("Главная")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink {
                        DashboardOrderEditorView()
                    } label: {
                        Image(systemName: "slider.horizontal.3")
                            .foregroundStyle(PRIMEColor.accentElectric)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func cardView(_ card: DashboardCardID) -> some View {
        switch card {
        case .character: characterCard
        case .lifeWheel: lifeWheelCard
        case .todayQuests: questsCard
        case .todayHabits: habitsCard
        case .goals: goalsCard
        case .quickLinks: quickLinks
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: PRIMESpacing.xs) {
            Text("PRIME")
                .font(PRIMETypography.display)
                .foregroundStyle(PRIMEColor.gradientAccent)
            Text(greetingText)
                .font(PRIMETypography.headline)
                .foregroundStyle(PRIMEColor.textPrimary)
            if let titleId = settings?.activeTitleId,
               let title = TitleDefinition.catalog.first(where: { $0.id == titleId }) {
                Text(title.titleRU)
                    .font(PRIMETypography.caption)
                    .foregroundStyle(PRIMEColor.accentPurple)
            }
            Text("BECOME YOUR BEST VERSION")
                .font(PRIMETypography.caption)
                .foregroundStyle(PRIMEColor.textTertiary)
                .tracking(1.2)
        }
    }

    private var greetingText: String {
        let hour = Calendar.current.component(.hour, from: Date())
        let part: String
        switch hour {
        case 5..<12: part = "Доброе утро"
        case 12..<18: part = "Добрый день"
        case 18..<23: part = "Добрый вечер"
        default: part = "Доброй ночи"
        }
        return "\(part), \(greetingName)"
    }

    @ViewBuilder
    private var characterCard: some View {
        if let character = characters.first {
            let breakdown = container.xpService.progressBreakdown(forTotalXP: character.totalXP)
            CharacterStatusCard(
                level: character.level,
                rankTitle: RankConfig.tier(for: character.rank).titleRU,
                xpIntoLevel: breakdown.intoLevel,
                xpForNextLevel: breakdown.forNext
            )
        } else {
            LoadingState(message: "Загрузка персонажа…").frame(height: 120)
        }
    }

    private var lifeWheelCard: some View {
        VStack(alignment: .leading, spacing: PRIMESpacing.sm) {
            SectionHeader(
                title: "Колесо жизни",
                subtitle: String(format: "Средняя оценка %.0f из реальных сигналов", averageScore)
            )
            LifeWheelView(slices: wheelSlices)
                .frame(maxWidth: .infinity)
        }
    }

    private var questsCard: some View {
        VStack(alignment: .leading, spacing: PRIMESpacing.sm) {
            SectionHeader(title: "Квесты сегодня", subtitle: nil)
            if todayQuests.isEmpty {
                EmptyState(title: "Нет активных заданий", message: "Создайте квест во вкладке «Задания».", systemImage: "checkmark.seal")
            } else {
                ForEach(todayQuests, id: \.id) { quest in
                    QuestCard(
                        title: quest.title,
                        subtitle: quest.detail.isEmpty ? quest.status.titleRU : quest.detail,
                        xpReward: quest.xpReward,
                        isCompleted: quest.status == .completed
                    )
                }
            }
        }
    }

    private var habitsCard: some View {
        VStack(alignment: .leading, spacing: PRIMESpacing.sm) {
            SectionHeader(title: "Привычки сегодня", subtitle: nil)
            if habits.isEmpty {
                EmptyState(title: "Привычек нет", message: "Добавьте привычку или используйте шаблон.", systemImage: "flame")
            } else {
                ForEach(habits.prefix(3), id: \.id) { habit in
                    HabitRowCard(habit: habit)
                }
            }
        }
    }

    private var goalsCard: some View {
        VStack(alignment: .leading, spacing: PRIMESpacing.sm) {
            SectionHeader(title: "Цели", subtitle: nil)
            if activeGoals.isEmpty {
                EmptyState(title: "Активных целей нет", message: "Добавьте цель в «Задания».", systemImage: "target")
            } else {
                ForEach(activeGoals.prefix(2), id: \.id) { goal in
                    PRIMECard {
                        Text(goal.title).font(PRIMETypography.headline).foregroundStyle(PRIMEColor.textPrimary)
                        Text(goal.area?.titleRU ?? "Без области")
                            .font(PRIMETypography.caption).foregroundStyle(PRIMEColor.textSecondary)
                    }
                }
            }
        }
    }

    private var quickLinks: some View {
        VStack(alignment: .leading, spacing: PRIMESpacing.sm) {
            SectionHeader(title: "Быстрые ссылки", subtitle: nil)
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: PRIMESpacing.sm) {
                NavigationLink { HabitsView() } label: { quickLinkCard(title: "Привычки", systemImage: "flame.fill") }
                NavigationLink { CalendarHomeView() } label: { quickLinkCard(title: "Календарь", systemImage: "calendar") }
                NavigationLink { ToolCatalogView() } label: { quickLinkCard(title: "Центры", systemImage: "square.grid.2x2.fill") }
                NavigationLink { AnalyticsView() } label: { quickLinkCard(title: "Аналитика", systemImage: "chart.xyaxis.line") }
                NavigationLink { SkillTreeView() } label: { quickLinkCard(title: "Навыки", systemImage: "point.3.connected.trianglepath.dotted") }
                NavigationLink { RewardsView() } label: { quickLinkCard(title: "Награды", systemImage: "gift.fill") }
            }
            .buttonStyle(.plain)
        }
    }

    private func quickLinkCard(title: String, systemImage: String) -> some View {
        PRIMECard {
            HStack(spacing: PRIMESpacing.sm) {
                Image(systemName: systemImage).foregroundStyle(PRIMEColor.accentElectric)
                Text(title).font(PRIMETypography.callout).foregroundStyle(PRIMEColor.textPrimary)
                Spacer(minLength: 0)
            }
        }
    }
}

struct DashboardOrderEditorView: View {
    @Environment(\.appContainer) private var container
    @Query private var settingsList: [AppSettings]
    @State private var order: [DashboardCardID] = DashboardCardID.defaultOrder

    var body: some View {
        List {
            Section("Порядок карточек главной") {
                ForEach(order) { card in
                    Text(card.titleRU).foregroundStyle(PRIMEColor.textPrimary)
                }
                .onMove { from, to in
                    DashboardOrderStore.move(order: &order, from: from, to: to)
                    save()
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(PRIMEColor.background.ignoresSafeArea())
        .navigationTitle("Дашборд")
        .toolbar { EditButton().foregroundStyle(PRIMEColor.accentElectric) }
        .onAppear {
            order = DashboardOrderStore.parse(settingsList.first?.dashboardCardOrderJSON ?? "")
        }
    }

    private func save() {
        guard let settings = settingsList.first else { return }
        settings.dashboardCardOrder = order
        try? container.settingsRepository.saveSettings(settings)
    }
}

struct HabitRowCard: View {
    @Environment(\.appContainer) private var container
    let habit: Habit
    @State private var completedToday = false
    @State private var streakText = "Серия: —"
    @State private var errorText: String?

    var body: some View {
        PRIMECard {
            VStack(alignment: .leading, spacing: PRIMESpacing.sm) {
                HStack {
                    VStack(alignment: .leading, spacing: PRIMESpacing.xxs) {
                        Text(habit.title).font(PRIMETypography.headline).foregroundStyle(PRIMEColor.textPrimary)
                        Text(streakText).font(PRIMETypography.caption).foregroundStyle(PRIMEColor.textSecondary)
                    }
                    Spacer()
                    Text("+\(habit.xpReward) XP").font(PRIMETypography.mono).foregroundStyle(PRIMEColor.accentPurple)
                }
                if let errorText {
                    Text(errorText).font(PRIMETypography.caption).foregroundStyle(PRIMEColor.warning)
                }
                PRIMEButton(
                    title: completedToday ? "Выполнено сегодня" : "Отметить сегодня",
                    style: completedToday ? .ghost : .secondary,
                    isEnabled: !completedToday
                ) {
                    do {
                        _ = try container.habitService.checkIn(habit)
                        if let settings = try? container.settingsRepository.fetchSettings() {
                            let prefs = NotificationPreferences.from(settings: settings)
                            let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: Date()) ?? Date()
                            Task {
                                try? await container.notificationService.scheduleHabitReminder(
                                    habitId: habit.id,
                                    title: habit.title,
                                    at: Calendar.current.date(bySettingHour: 9, minute: 0, second: 0, of: tomorrow) ?? tomorrow,
                                    prefs: prefs
                                )
                            }
                        }
                        Task { await refresh() }
                    } catch {
                        errorText = error.localizedDescription
                    }
                }
            }
        }
        .task { await refresh() }
    }

    @MainActor
    private func refresh() async {
        do {
            completedToday = try container.habitService.isCompleted(habit)
            let streak = try container.habitService.streak(for: habit)
            streakText = "Серия: \(streak.currentStreak) · рекорд \(streak.longestStreak)"
        } catch {
            errorText = error.localizedDescription
        }
    }
}
