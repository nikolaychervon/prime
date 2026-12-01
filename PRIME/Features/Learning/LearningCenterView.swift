import SwiftUI
import SwiftData

struct LearningCenterView: View {
    @Environment(\.appContainer) private var container
    @Query(sort: \LearningItem.updatedAt, order: .reverse) private var items: [LearningItem]
    @Query(sort: \StudySession.startedAt, order: .reverse) private var sessions: [StudySession]
    @Query(sort: \StudyNote.updatedAt, order: .reverse) private var notes: [StudyNote]
    @Environment(\.modelContext) private var modelContext
    @State private var title = ""
    @State private var kind: LearningItemKind = .book
    @State private var units = 10.0
    @State private var sessionTitle = "Фокус-сессия"
    @State private var minutes = 25.0
    @State private var selectedItemId: UUID?
    @State private var noteTitle = ""
    @State private var noteBody = ""
    @State private var banner: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PRIMESpacing.lg) {
                SectionHeader(title: "Обучение", subtitle: "Книги, курсы и учебные сессии")
                if let banner { Text(banner).font(PRIMETypography.caption).foregroundStyle(PRIMEColor.success) }

                StatCard(
                    title: "Минут за 7 дней",
                    value: "\((try? container.learningService.totalMinutes()) ?? 0)"
                )

                SectionHeader(title: "Материалы", subtitle: nil)
                if items.isEmpty {
                    EmptyState(title: "Пока пусто", message: "Добавьте книгу или курс.", systemImage: "book")
                } else {
                    ForEach(items, id: \.id) { item in
                        PRIMECard {
                            VStack(alignment: .leading, spacing: PRIMESpacing.xs) {
                                HStack {
                                    Text(item.title).font(PRIMETypography.headline).foregroundStyle(PRIMEColor.textPrimary)
                                    Spacer()
                                    Text(item.kind.titleRU).font(PRIMETypography.caption).foregroundStyle(PRIMEColor.accentPurple)
                                }
                                ProgressBar(progress: item.progress)
                                Text("\(item.completedUnits)/\(item.totalUnits)")
                                    .font(PRIMETypography.caption).foregroundStyle(PRIMEColor.textSecondary)
                                PRIMEButton(title: "+1 прогресс", style: .secondary) {
                                    try? container.learningService.updateProgress(item, completedUnits: item.completedUnits + 1)
                                    banner = "Прогресс обновлён"
                                }
                            }
                        }
                    }
                }

                PRIMECard {
                    VStack(alignment: .leading, spacing: PRIMESpacing.sm) {
                        TextField("Название", text: $title)
                        Picker("Тип", selection: $kind) {
                            ForEach(LearningItemKind.allCases, id: \.self) { Text($0.titleRU).tag($0) }
                        }
                        Stepper("Единиц: \(Int(units))", value: $units, in: 1...200)
                        PRIMEButton(title: "Добавить материал") {
                            guard !title.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                            _ = try? container.learningService.addItem(
                                title: title,
                                kind: kind,
                                totalUnits: Int(units)
                            )
                            title = ""
                            banner = "Материал сохранён"
                        }
                    }
                }

                SectionHeader(title: "Учебная сессия", subtitle: "Начисляет XP через XPService")
                PRIMECard {
                    VStack(alignment: .leading, spacing: PRIMESpacing.sm) {
                        TextField("Тема", text: $sessionTitle)
                        if !items.isEmpty {
                            Picker("Материал", selection: Binding(
                                get: { selectedItemId },
                                set: { selectedItemId = $0 }
                            )) {
                                Text("Без привязки").tag(Optional<UUID>.none)
                                ForEach(items, id: \.id) { Text($0.title).tag(Optional($0.id)) }
                            }
                        }
                        Stepper("Минут: \(Int(minutes))", value: $minutes, in: 5...180, step: 5)
                        PRIMEButton(title: "Записать сессию") {
                            do {
                                _ = try container.learningService.logSession(
                                    title: sessionTitle,
                                    minutes: Int(minutes),
                                    learningItemId: selectedItemId
                                )
                                banner = "Сессия записана, XP начислен"
                            } catch {
                                banner = error.localizedDescription
                            }
                        }
                    }
                }

                SectionHeader(title: "Заметки по книгам/курсам", subtitle: nil)
                PRIMECard {
                    VStack(alignment: .leading, spacing: PRIMESpacing.sm) {
                        TextField("Заголовок заметки", text: $noteTitle)
                        TextField("Текст", text: $noteBody, axis: .vertical)
                        if !items.isEmpty {
                            Picker("Материал", selection: Binding(
                                get: { selectedItemId },
                                set: { selectedItemId = $0 }
                            )) {
                                Text("Без привязки").tag(Optional<UUID>.none)
                                ForEach(items, id: \.id) { Text($0.title).tag(Optional($0.id)) }
                            }
                        }
                        PRIMEButton(title: "Сохранить заметку", style: .secondary) {
                            guard !noteTitle.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                            modelContext.insert(StudyNote(
                                learningItemId: selectedItemId,
                                title: noteTitle,
                                body: noteBody
                            ))
                            try? modelContext.save()
                            noteTitle = ""
                            noteBody = ""
                            banner = "Заметка сохранена"
                        }
                    }
                }
                ForEach(notes.prefix(8), id: \.id) { note in
                    PRIMECard {
                        Text(note.title).font(PRIMETypography.headline).foregroundStyle(PRIMEColor.textPrimary)
                        Text(note.body).font(PRIMETypography.callout).foregroundStyle(PRIMEColor.textSecondary)
                    }
                }

                SectionHeader(title: "История сессий", subtitle: nil)
                ForEach(sessions.prefix(10), id: \.id) { session in
                    PRIMECard {
                        HStack {
                            VStack(alignment: .leading) {
                                Text(session.title).foregroundStyle(PRIMEColor.textPrimary)
                                Text(session.startedAt.formatted(date: .abbreviated, time: .shortened))
                                    .font(PRIMETypography.caption).foregroundStyle(PRIMEColor.textTertiary)
                            }
                            Spacer()
                            Text("\(session.minutes) мин")
                                .font(PRIMETypography.mono).foregroundStyle(PRIMEColor.accentElectric)
                        }
                    }
                }
            }
            .padding(PRIMESpacing.md)
        }
        .background(PRIMEColor.background.ignoresSafeArea())
        .navigationTitle("Обучение")
        .navigationBarTitleDisplayMode(.inline)
    }
}
