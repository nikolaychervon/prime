import SwiftUI
import SwiftData

enum QuestsSegment: String, CaseIterable, Identifiable {
    case quests
    case goals

    var id: String { rawValue }

    var title: String {
        switch self {
        case .quests: return "Квесты"
        case .goals: return "Цели"
        }
    }
}

struct QuestsView: View {
    @Environment(\.appContainer) private var container
    @Query(sort: \Quest.createdAt, order: .reverse) private var quests: [Quest]
    @Query(sort: \Goal.updatedAt, order: .reverse) private var goals: [Goal]
    @State private var segment: QuestsSegment = .quests
    @State private var showCreateQuest = false
    @State private var showCreateGoal = false
    @State private var banner: String?

    var body: some View {
        NavigationStack {
            VStack(spacing: PRIMESpacing.md) {
                Picker("Раздел", selection: $segment) {
                    ForEach(QuestsSegment.allCases) { item in
                        Text(item.title).tag(item)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, PRIMESpacing.md)

                if let banner {
                    Text(banner)
                        .font(PRIMETypography.caption)
                        .foregroundStyle(PRIMEColor.success)
                        .padding(.horizontal, PRIMESpacing.md)
                }

                Group {
                    switch segment {
                    case .quests:
                        questsList
                    case .goals:
                        goalsList
                    }
                }
            }
            .background(PRIMEColor.background.ignoresSafeArea())
            .navigationTitle("Задания")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        if segment == .quests {
                            showCreateQuest = true
                        } else {
                            showCreateGoal = true
                        }
                    } label: {
                        Image(systemName: "plus")
                            .foregroundStyle(PRIMEColor.accentElectric)
                    }
                }
            }
            .sheet(isPresented: $showCreateQuest) {
                CreateQuestSheet { title, detail, xp, area in
                    do {
                        _ = try container.questService.create(
                            title: title,
                            detail: detail,
                            xpReward: xp,
                            area: area,
                            dueDate: nil
                        )
                        banner = "Квест создан"
                    } catch {
                        banner = error.localizedDescription
                    }
                }
            }
            .sheet(isPresented: $showCreateGoal) {
                CreateGoalSheet { title, detail, area in
                    do {
                        _ = try container.goalService.create(
                            title: title,
                            detail: detail,
                            area: area,
                            targetDate: nil
                        )
                        banner = "Цель создана"
                    } catch {
                        banner = error.localizedDescription
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var questsList: some View {
        if quests.isEmpty {
            EmptyState(
                title: "Квестов пока нет",
                message: "Создайте задание или дождитесь системных шаблонов после запуска.",
                systemImage: "checkmark.seal"
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            ScrollView {
                LazyVStack(spacing: PRIMESpacing.sm) {
                    ForEach(quests, id: \.id) { quest in
                        questRow(quest)
                    }
                }
                .padding(PRIMESpacing.md)
            }
        }
    }

    private func questRow(_ quest: Quest) -> some View {
        VStack(alignment: .leading, spacing: PRIMESpacing.sm) {
            QuestCard(
                title: quest.title,
                subtitle: quest.detail.isEmpty ? quest.status.titleRU : quest.detail,
                xpReward: quest.xpReward,
                isCompleted: quest.status == .completed
            )

            HStack {
                if quest.isSystemTemplate {
                    Text("Шаблон")
                        .font(PRIMETypography.caption)
                        .foregroundStyle(PRIMEColor.textTertiary)
                }
                Spacer()
                if quest.status != .completed {
                    Button("Выполнить") {
                        complete(quest)
                    }
                    .font(PRIMETypography.callout)
                    .foregroundStyle(PRIMEColor.accentElectric)
                }
                Button("Удалить", role: .destructive) {
                    try? container.questService.delete(quest)
                }
                .font(PRIMETypography.callout)
            }
            .padding(.horizontal, PRIMESpacing.xxs)
        }
    }

    @ViewBuilder
    private var goalsList: some View {
        let visible = goals.filter { $0.status != .archived }
        if visible.isEmpty {
            EmptyState(
                title: "Целей пока нет",
                message: "Добавьте цель — она сохранится локально в SwiftData.",
                systemImage: "target"
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            ScrollView {
                LazyVStack(spacing: PRIMESpacing.sm) {
                    ForEach(visible, id: \.id) { goal in
                        PRIMECard {
                            VStack(alignment: .leading, spacing: PRIMESpacing.sm) {
                                Text(goal.title)
                                    .font(PRIMETypography.headline)
                                    .foregroundStyle(PRIMEColor.textPrimary)
                                Text(goal.detail.isEmpty ? goal.status.titleRU : goal.detail)
                                    .font(PRIMETypography.callout)
                                    .foregroundStyle(PRIMEColor.textSecondary)
                                if let area = goal.area {
                                    Text(area.titleRU)
                                        .font(PRIMETypography.caption)
                                        .foregroundStyle(PRIMEColor.accentPurple)
                                }
                                HStack {
                                    if goal.status == .active {
                                        Button("Выполнить") {
                                            try? container.goalService.complete(goal)
                                            banner = "Цель выполнена"
                                        }
                                        .foregroundStyle(PRIMEColor.accentElectric)
                                    }
                                    Button("В архив") {
                                        try? container.goalService.archive(goal)
                                    }
                                    .foregroundStyle(PRIMEColor.textSecondary)
                                    Spacer()
                                    Button("Удалить", role: .destructive) {
                                        try? container.goalService.delete(goal)
                                    }
                                }
                                .font(PRIMETypography.callout)
                            }
                        }
                    }
                }
                .padding(PRIMESpacing.md)
            }
        }
    }

    private func complete(_ quest: Quest) {
        do {
            let result = try container.questService.complete(quest)
            switch result.xp {
            case .awarded(let amount, _, let level):
                banner = "+\(amount) XP · уровень \(level)"
            case .alreadyAwarded:
                banner = "XP уже был начислен ранее"
            }
            if !result.newlyUnlocked.isEmpty {
                banner = (banner ?? "") + " · достижения: \(result.newlyUnlocked.joined(separator: ", "))"
            }
        } catch {
            banner = error.localizedDescription
        }
    }
}

struct CreateQuestSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var detail = ""
    @State private var xp: Double = 25
    @State private var area: LifeAreaKind = .discipline

    let onCreate: (String, String, Int, LifeAreaKind?) -> Void

    var body: some View {
        NavigationStack {
            Form {
                TextField("Название", text: $title)
                TextField("Описание", text: $detail, axis: .vertical)
                Stepper("XP: \(Int(xp))", value: $xp, in: 5...200, step: 5)
                Picker("Область", selection: $area) {
                    ForEach(LifeAreaKind.allCases) { kind in
                        Text(kind.titleRU).tag(kind)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(PRIMEColor.background)
            .navigationTitle("Новый квест")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Создать") {
                        onCreate(title, detail, Int(xp), area)
                        dismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}

struct CreateGoalSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var detail = ""
    @State private var area: LifeAreaKind = .discipline

    let onCreate: (String, String, LifeAreaKind?) -> Void

    var body: some View {
        NavigationStack {
            Form {
                TextField("Название", text: $title)
                TextField("Описание", text: $detail, axis: .vertical)
                Picker("Область", selection: $area) {
                    ForEach(LifeAreaKind.allCases) { kind in
                        Text(kind.titleRU).tag(kind)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(PRIMEColor.background)
            .navigationTitle("Новая цель")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Создать") {
                        onCreate(title, detail, area)
                        dismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}
