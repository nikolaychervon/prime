import SwiftUI
import SwiftData

struct AppearanceModuleView: View {
    @Environment(\.appContainer) private var container
    @Query(sort: \AppearanceLog.recordedAt, order: .reverse) private var logs: [AppearanceLog]
    @State private var title = "Уход / образ"
    @State private var rating = 7.0
    @State private var notes = ""
    @State private var banner: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PRIMESpacing.lg) {
                SectionHeader(title: "Внешность", subtitle: "Оценка влияет на сигнал области")
                if let banner { Text(banner).font(PRIMETypography.caption).foregroundStyle(PRIMEColor.success) }
                PRIMECard {
                    VStack(alignment: .leading, spacing: PRIMESpacing.sm) {
                        TextField("Заголовок", text: $title)
                        HStack {
                            Text("Оценка \(Int(rating))/10").foregroundStyle(PRIMEColor.textPrimary)
                            Slider(value: $rating, in: 1...10, step: 1)
                        }
                        TextField("Заметки", text: $notes, axis: .vertical)
                        PRIMEButton(title: "Сохранить") {
                            _ = try? container.wellbeingService.addAppearance(
                                title: title,
                                rating: Int(rating),
                                notes: notes
                            )
                            banner = "Запись сохранена, колесо пересчитано"
                            notes = ""
                        }
                    }
                }
                if logs.isEmpty {
                    EmptyState(title: "Записей нет", message: nil, systemImage: "sparkles")
                } else {
                    ForEach(logs, id: \.id) { log in
                        PRIMECard {
                            Text(log.title).font(PRIMETypography.headline).foregroundStyle(PRIMEColor.textPrimary)
                            Text("Оценка \(log.rating)/10").font(PRIMETypography.caption).foregroundStyle(PRIMEColor.textSecondary)
                            if !log.notes.isEmpty {
                                Text(log.notes).font(PRIMETypography.callout).foregroundStyle(PRIMEColor.textSecondary)
                            }
                        }
                    }
                }
            }
            .padding(PRIMESpacing.md)
        }
        .background(PRIMEColor.background.ignoresSafeArea())
        .navigationTitle("Внешность")
    }
}

struct SocialModuleView: View {
    @Environment(\.appContainer) private var container
    @Query(sort: \SocialLog.recordedAt, order: .reverse) private var logs: [SocialLog]
    @State private var title = "Встреча"
    @State private var people = 2.0
    @State private var energy = 1.0
    @State private var notes = ""
    @State private var banner: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PRIMESpacing.lg) {
                SectionHeader(title: "Социальное", subtitle: "Взаимодействия и энергия")
                if let banner { Text(banner).font(PRIMETypography.caption).foregroundStyle(PRIMEColor.success) }
                PRIMECard {
                    VStack(alignment: .leading, spacing: PRIMESpacing.sm) {
                        TextField("Событие", text: $title)
                        Stepper("Людей: \(Int(people))", value: $people, in: 0...20)
                        Stepper("Энергия: \(Int(energy))", value: $energy, in: -5...5)
                        TextField("Заметки", text: $notes, axis: .vertical)
                        PRIMEButton(title: "Сохранить") {
                            _ = try? container.wellbeingService.addSocial(
                                title: title,
                                peopleCount: Int(people),
                                energyDelta: Int(energy),
                                notes: notes
                            )
                            banner = "Соц. запись сохранена"
                        }
                    }
                }
                ForEach(logs, id: \.id) { log in
                    PRIMECard {
                        Text(log.title).font(PRIMETypography.headline).foregroundStyle(PRIMEColor.textPrimary)
                        Text("Людей \(log.peopleCount) · энергия \(log.energyDelta)")
                            .font(PRIMETypography.caption).foregroundStyle(PRIMEColor.textSecondary)
                    }
                }
            }
            .padding(PRIMESpacing.md)
        }
        .background(PRIMEColor.background.ignoresSafeArea())
        .navigationTitle("Социальное")
    }
}

struct MentalModuleView: View {
    @Environment(\.appContainer) private var container
    @Query(sort: \MoodJournalEntry.recordedAt, order: .reverse) private var entries: [MoodJournalEntry]
    @State private var score = 6.0
    @State private var bodyText = ""
    @State private var tagsText = "спокойствие,фокус"
    @State private var banner: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PRIMESpacing.lg) {
                SectionHeader(title: "Ментальное", subtitle: "Дневник настроения")
                if let avg = try? container.wellbeingService.averageMood() {
                    StatCard(title: "Среднее за 7 записей", value: String(format: "%.1f", avg))
                }
                if let banner { Text(banner).font(PRIMETypography.caption).foregroundStyle(PRIMEColor.success) }
                PRIMECard {
                    VStack(alignment: .leading, spacing: PRIMESpacing.sm) {
                        HStack {
                            Text("Настроение \(Int(score))/10").foregroundStyle(PRIMEColor.textPrimary)
                            Slider(value: $score, in: 1...10, step: 1)
                        }
                        TextField("Запись", text: $bodyText, axis: .vertical)
                        TextField("Теги через запятую", text: $tagsText)
                        PRIMEButton(title: "Сохранить в дневник") {
                            let tags = tagsText.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }
                            _ = try? container.wellbeingService.addMood(
                                score: Int(score),
                                body: bodyText,
                                tags: tags
                            )
                            banner = "Запись дневника сохранена"
                            bodyText = ""
                        }
                    }
                }
                if entries.isEmpty {
                    EmptyState(title: "Дневник пуст", message: "Нет случайных демо-записей.", systemImage: "heart.circle")
                } else {
                    if entries.count >= 2 {
                    MetricChart(
                        title: "Настроение (последние записи)",
                        points: entries.prefix(10).reversed().map { Double($0.moodScore) }
                    )
                }
                ForEach(entries, id: \.id) { entry in
                        PRIMECard {
                            Text("Настроение \(entry.moodScore)/10")
                                .font(PRIMETypography.headline).foregroundStyle(PRIMEColor.textPrimary)
                            Text(entry.body).font(PRIMETypography.callout).foregroundStyle(PRIMEColor.textSecondary)
                            if !entry.tags.isEmpty {
                                Text(entry.tags.joined(separator: " · "))
                                    .font(PRIMETypography.caption)
                                    .foregroundStyle(PRIMEColor.accentPurple)
                            }
                            Text(entry.recordedAt.formatted(date: .abbreviated, time: .shortened))
                                .font(PRIMETypography.caption).foregroundStyle(PRIMEColor.textTertiary)
                        }
                    }
                }
            }
            .padding(PRIMESpacing.md)
        }
        .background(PRIMEColor.background.ignoresSafeArea())
        .navigationTitle("Ментальное")
    }
}

struct LifestyleModuleView: View {
    @Environment(\.appContainer) private var container
    @Query(sort: \SleepLog.dayStart, order: .reverse) private var sleeps: [SleepLog]
    @Query(filter: #Predicate<LifestyleRoutine> { $0.isArchived == false }, sort: \LifestyleRoutine.createdAt, order: .reverse)
    private var routines: [LifestyleRoutine]
    @State private var hours = 7.5
    @State private var quality = 7.0
    @State private var routineTitle = "Вечерний wind-down"
    @State private var banner: String?
    @State private var completedIds: Set<UUID> = []

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PRIMESpacing.lg) {
                SectionHeader(title: "Образ жизни", subtitle: "Сон и рутины")
                if let banner { Text(banner).font(PRIMETypography.caption).foregroundStyle(PRIMEColor.success) }

                PRIMECard {
                    VStack(alignment: .leading, spacing: PRIMESpacing.sm) {
                        Text("Сон сегодня").font(PRIMETypography.headline).foregroundStyle(PRIMEColor.textPrimary)
                        HStack {
                            Text(String(format: "%.1f ч", hours)).foregroundStyle(PRIMEColor.textPrimary)
                            Slider(value: $hours, in: 0...12, step: 0.5)
                        }
                        Stepper("Качество \(Int(quality))/10", value: $quality, in: 1...10)
                        PRIMEButton(title: "Сохранить сон") {
                            _ = try? container.wellbeingService.addSleep(hours: hours, quality: Int(quality))
                            banner = "Сон записан"
                        }
                    }
                }

                SectionHeader(title: "Рутины", subtitle: nil)
                ForEach(routines, id: \.id) { routine in
                    PRIMECard {
                        HStack {
                            VStack(alignment: .leading) {
                                Text(routine.title).font(PRIMETypography.headline).foregroundStyle(PRIMEColor.textPrimary)
                                Text(routine.timeOfDay).font(PRIMETypography.caption).foregroundStyle(PRIMEColor.textSecondary)
                            }
                            Spacer()
                            PRIMEButton(
                                title: completedIds.contains(routine.id) ? "Готово" : "Сделать",
                                style: completedIds.contains(routine.id) ? .ghost : .secondary,
                                isEnabled: !completedIds.contains(routine.id)
                            ) {
                                try? container.wellbeingService.completeRoutine(routine)
                                completedIds.insert(routine.id)
                                banner = "Рутина отмечена"
                            }
                            .frame(width: 120)
                        }
                    }
                }
                PRIMECard {
                    VStack(alignment: .leading, spacing: PRIMESpacing.sm) {
                        TextField("Новая рутина", text: $routineTitle)
                        PRIMEButton(title: "Добавить рутину", style: .secondary) {
                            _ = try? container.wellbeingService.addRoutine(title: routineTitle, timeOfDay: "вечер")
                            banner = "Рутина создана"
                        }
                    }
                }

                SectionHeader(title: "История сна", subtitle: nil)
                ForEach(sleeps.prefix(10), id: \.id) { sleep in
                    PRIMECard {
                        Text(String(format: "%.1f ч · качество %d/10", sleep.hours, sleep.quality))
                            .foregroundStyle(PRIMEColor.textPrimary)
                        Text(sleep.dayStart.formatted(date: .abbreviated, time: .omitted))
                            .font(PRIMETypography.caption).foregroundStyle(PRIMEColor.textTertiary)
                    }
                }
            }
            .padding(PRIMESpacing.md)
        }
        .background(PRIMEColor.background.ignoresSafeArea())
        .navigationTitle("Образ жизни")
        .task {
            for routine in routines {
                if (try? container.wellbeingService.isRoutineCompleted(routine)) == true {
                    completedIds.insert(routine.id)
                }
            }
        }
    }
}
