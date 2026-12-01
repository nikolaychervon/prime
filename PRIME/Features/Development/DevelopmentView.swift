import SwiftUI
import SwiftData

struct DevelopmentView: View {
    @Environment(\.appContainer) private var container
    @Query(sort: \LifeAreaRecord.areaRaw) private var areas: [LifeAreaRecord]
    @Query(sort: \LifeAreaSignal.recordedAt, order: .reverse) private var signals: [LifeAreaSignal]
    @State private var selected: LifeAreaKind?

    private var slices: [LifeWheelSlice] {
        LifeAreaKind.allCases.map { kind in
            LifeWheelSlice(
                area: kind,
                score: areas.first(where: { $0.area == kind })?.scoreCache
                    ?? LifeAreaScoringService.baselineScore
            )
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: PRIMESpacing.lg) {
                    SectionHeader(
                        title: "Колесо жизни",
                        subtitle: "Нажмите сектор или карточку области"
                    )

                    LifeWheelView(slices: slices, selected: selected) { area in
                        selected = area
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, PRIMESpacing.sm)

                    if let selected {
                        NavigationLink {
                            LifeAreaDetailView(area: selected)
                        } label: {
                            PRIMECard {
                                HStack {
                                    Text("Открыть: \(selected.titleRU)")
                                        .font(PRIMETypography.headline)
                                        .foregroundStyle(PRIMEColor.textPrimary)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .foregroundStyle(PRIMEColor.textTertiary)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                    }

                    SectionHeader(
                        title: "Восемь областей",
                        subtitle: "Оценки из сигналов, не случайные значения"
                    )

                    LazyVGrid(
                        columns: [GridItem(.flexible()), GridItem(.flexible())],
                        spacing: PRIMESpacing.sm
                    ) {
                        ForEach(LifeAreaKind.allCases) { kind in
                            let score = areas.first(where: { $0.area == kind })?.scoreCache
                                ?? LifeAreaScoringService.baselineScore
                            NavigationLink {
                                LifeAreaDetailView(area: kind)
                            } label: {
                                PRIMECard {
                                    VStack(alignment: .leading, spacing: PRIMESpacing.sm) {
                                        Image(systemName: kind.systemImage)
                                            .foregroundStyle(PRIMEColor.accentElectric)
                                        Text(kind.titleRU)
                                            .font(PRIMETypography.callout)
                                            .foregroundStyle(PRIMEColor.textPrimary)
                                            .multilineTextAlignment(.leading)
                                        ProgressRing(progress: score / 100, size: 64)
                                            .frame(maxWidth: .infinity)
                                    }
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    NavigationLink {
                        HabitsView()
                    } label: {
                        PRIMECard {
                            HStack {
                                Label("Привычки и серии", systemImage: "flame.fill")
                                    .font(PRIMETypography.headline)
                                    .foregroundStyle(PRIMEColor.textPrimary)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundStyle(PRIMEColor.textTertiary)
                            }
                        }
                    }
                    .buttonStyle(.plain)

                    NavigationLink {
                        ToolCatalogView()
                    } label: {
                        PRIMECard {
                            HStack {
                                Label("Каталог центров", systemImage: "square.grid.2x2.fill")
                                    .font(PRIMETypography.headline)
                                    .foregroundStyle(PRIMEColor.textPrimary)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundStyle(PRIMEColor.textTertiary)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
                .padding(PRIMESpacing.md)
            }
            .background(PRIMEColor.background.ignoresSafeArea())
            .navigationTitle("Развитие")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Пересчёт") {
                        recalculate()
                    }
                    .foregroundStyle(PRIMEColor.accentElectric)
                }
            }
        }
    }

    private func recalculate() {
        do {
            _ = try container.lifeAreaScoringService.recalculateAll()
        } catch {
            // Surface later via toast; keep silent for scaffold stability.
        }
    }
}

struct LifeAreaDetailView: View {
    @Environment(\.appContainer) private var container
    @Query private var areas: [LifeAreaRecord]
    @Query private var allSignals: [LifeAreaSignal]
    @Query private var goals: [Goal]

    let area: LifeAreaKind

    @State private var draftKey = "manual_checkin"
    @State private var draftValue: Double = 70
    @State private var message: String?

    private var score: Double {
        areas.first(where: { $0.area == area })?.scoreCache
            ?? LifeAreaScoringService.baselineScore
    }

    private var areaSignals: [LifeAreaSignal] {
        allSignals
            .filter { $0.area == area && !$0.isSystemTemplate }
            .sorted { $0.recordedAt > $1.recordedAt }
    }

    private var areaGoals: [Goal] {
        goals.filter { $0.area == area && $0.status != .archived }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PRIMESpacing.lg) {
                ProgressRing(progress: score / 100, size: 120, label: String(format: "%.0f", score))
                    .frame(maxWidth: .infinity)

                SectionHeader(
                    title: area.titleRU,
                    subtitle: "Сигналы → расчёт через LifeAreaScoringService"
                )

                PRIMECard {
                    VStack(alignment: .leading, spacing: PRIMESpacing.sm) {
                        Text("Добавить сигнал (0…100)")
                            .font(PRIMETypography.callout)
                            .foregroundStyle(PRIMEColor.textSecondary)
                        TextField("Ключ метрики", text: $draftKey)
                            .padding(PRIMESpacing.xs)
                            .background(PRIMEColor.surfaceElevated)
                            .clipShape(RoundedRectangle(cornerRadius: PRIMERadius.sm, style: .continuous))
                            .foregroundStyle(PRIMEColor.textPrimary)
                        HStack {
                            Text("Значение: \(Int(draftValue))")
                                .foregroundStyle(PRIMEColor.textPrimary)
                            Slider(value: $draftValue, in: 0...100, step: 1)
                                .tint(PRIMEColor.accentElectric)
                        }
                        PRIMEButton(title: "Сохранить сигнал", style: .secondary) {
                            saveSignal()
                        }
                        if let message {
                            Text(message)
                                .font(PRIMETypography.caption)
                                .foregroundStyle(PRIMEColor.success)
                        }
                    }
                }

                SectionHeader(title: "История сигналов", subtitle: "Последние пользовательские записи")
                if areaSignals.isEmpty {
                    EmptyState(
                        title: "Сигналов пока нет",
                        message: "Пока нет данных — оценка остаётся нейтральной (50).",
                        systemImage: area.systemImage
                    )
                } else {
                    ForEach(areaSignals.prefix(10), id: \.id) { signal in
                        PRIMECard {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(signal.key)
                                        .font(PRIMETypography.callout)
                                        .foregroundStyle(PRIMEColor.textPrimary)
                                    Text(signal.recordedAt.formatted(date: .abbreviated, time: .shortened))
                                        .font(PRIMETypography.caption)
                                        .foregroundStyle(PRIMEColor.textTertiary)
                                }
                                Spacer()
                                Text(String(format: "%.0f", signal.value))
                                    .font(PRIMETypography.mono)
                                    .foregroundStyle(PRIMEColor.accentElectric)
                            }
                        }
                    }
                }

                SectionHeader(title: "Цели области", subtitle: nil)
                if areaGoals.isEmpty {
                    EmptyState(
                        title: "Целей в этой области нет",
                        message: "Создайте цель во вкладке «Задания».",
                        systemImage: "target"
                    )
                } else {
                    ForEach(areaGoals, id: \.id) { goal in
                        PRIMECard {
                            Text(goal.title)
                                .font(PRIMETypography.headline)
                                .foregroundStyle(PRIMEColor.textPrimary)
                            Text(goal.status.titleRU)
                                .font(PRIMETypography.caption)
                                .foregroundStyle(PRIMEColor.textSecondary)
                        }
                    }
                }
            }
            .padding(PRIMESpacing.md)
        }
        .background(PRIMEColor.background.ignoresSafeArea())
        .navigationTitle(area.titleRU)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func saveSignal() {
        let key = draftKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !key.isEmpty else { return }
        do {
            let signal = LifeAreaSignal(
                area: area,
                key: key,
                value: draftValue,
                weight: 1,
                isSystemTemplate: false
            )
            try container.lifeAreaRepository.insertSignal(signal)
            _ = try container.lifeAreaScoringService.recalculateAndPersist(area: area)
            message = "Сигнал сохранён, оценка пересчитана"
        } catch {
            message = error.localizedDescription
        }
    }
}
