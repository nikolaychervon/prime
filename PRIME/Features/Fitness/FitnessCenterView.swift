import SwiftUI
import SwiftData

struct FitnessCenterView: View {
    @Environment(\.appContainer) private var container
    @Query(sort: \Exercise.name) private var exercises: [Exercise]
    @Query(sort: \WorkoutProgram.createdAt, order: .reverse) private var programs: [WorkoutProgram]
    @Query(sort: \WorkoutSession.startedAt, order: .reverse) private var sessions: [WorkoutSession]
    @Query(sort: \PersonalRecord.recordedAt, order: .reverse) private var prs: [PersonalRecord]
    @State private var banner: String?
    @State private var selectedExerciseId: UUID?
    @State private var reps = 8
    @State private var weight = 60.0

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PRIMESpacing.lg) {
                SectionHeader(title: "Фитнес-центр", subtitle: "Библиотека, программы, журнал и PR")
                if let banner { Text(banner).font(PRIMETypography.caption).foregroundStyle(PRIMEColor.success) }

                SectionHeader(title: "Программы", subtitle: nil)
                if programs.isEmpty {
                    EmptyState(title: "Программ нет", message: "Сиды появятся при запуске.", systemImage: "list.bullet.rectangle")
                } else {
                    ForEach(programs, id: \.id) { program in
                        PRIMECard {
                            VStack(alignment: .leading, spacing: PRIMESpacing.sm) {
                                Text(program.title).font(PRIMETypography.headline).foregroundStyle(PRIMEColor.textPrimary)
                                Text(program.detail.isEmpty ? (program.isSystemTemplate ? "Системный шаблон" : "Без описания") : program.detail)
                                    .font(PRIMETypography.caption).foregroundStyle(PRIMEColor.textSecondary)
                                PRIMEButton(title: "Начать тренировку", style: .secondary) {
                                    start(program)
                                }
                            }
                        }
                    }
                }

                SectionHeader(title: "Журнал подходов", subtitle: "Активная / последняя сессия")
                if let session = sessions.first {
                    workoutLogger(session: session)
                } else {
                    EmptyState(title: "Сессий ещё нет", message: "Запустите программу выше.", systemImage: "figure.strengthtraining.traditional")
                }

                SectionHeader(title: "Личные рекорды", subtitle: "По оценке 1ПМ (Epley)")
                if prs.isEmpty {
                    EmptyState(title: "PR пока нет", message: "Рекорд появится при улучшении оценки 1ПМ.", systemImage: "trophy")
                } else {
                    ForEach(prs.prefix(8), id: \.id) { pr in
                        let name = exercises.first(where: { $0.id == pr.exerciseId })?.name ?? "Упражнение"
                        PRIMECard {
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(name).font(PRIMETypography.headline).foregroundStyle(PRIMEColor.textPrimary)
                                    Text("\(Int(pr.weightKg)) кг × \(pr.reps)")
                                        .font(PRIMETypography.caption).foregroundStyle(PRIMEColor.textSecondary)
                                }
                                Spacer()
                                Text(String(format: "~%.0f 1ПМ", pr.estimatedOneRepMax))
                                    .font(PRIMETypography.mono).foregroundStyle(PRIMEColor.accentElectric)
                            }
                        }
                    }
                }

                SectionHeader(title: "Библиотека", subtitle: "\(exercises.count) упражнений")
                ForEach(exercises.prefix(12), id: \.id) { exercise in
                    PRIMECard {
                        HStack {
                            VStack(alignment: .leading) {
                                Text(exercise.name).foregroundStyle(PRIMEColor.textPrimary)
                                Text("\(exercise.muscle.titleRU) · \(exercise.equipment)")
                                    .font(PRIMETypography.caption).foregroundStyle(PRIMEColor.textSecondary)
                            }
                            Spacer()
                            if exercise.isSystemTemplate {
                                Text("шаблон").font(PRIMETypography.caption).foregroundStyle(PRIMEColor.textTertiary)
                            }
                        }
                    }
                }

                NavigationLink {
                    BodyMeasurementsView()
                } label: {
                    PRIMECard {
                        HStack {
                            Text("Замеры тела")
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
        .navigationTitle("Фитнес")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if selectedExerciseId == nil { selectedExerciseId = exercises.first?.id }
        }
    }

    @ViewBuilder
    private func workoutLogger(session: WorkoutSession) -> some View {
        PRIMECard {
            VStack(alignment: .leading, spacing: PRIMESpacing.sm) {
                Text(session.title).font(PRIMETypography.headline).foregroundStyle(PRIMEColor.textPrimary)
                Text(session.endedAt == nil ? "В процессе" : "Завершена")
                    .font(PRIMETypography.caption).foregroundStyle(PRIMEColor.textSecondary)

                if !exercises.isEmpty {
                    Picker("Упражнение", selection: Binding(
                        get: { selectedExerciseId ?? exercises[0].id },
                        set: { selectedExerciseId = $0 }
                    )) {
                        ForEach(exercises, id: \.id) { ex in
                            Text(ex.name).tag(Optional(ex.id))
                        }
                    }
                    .tint(PRIMEColor.accentElectric)

                    Stepper("Повторы: \(reps)", value: $reps, in: 1...30)
                    HStack {
                        Text("Вес: \(Int(weight)) кг").foregroundStyle(PRIMEColor.textPrimary)
                        Slider(value: $weight, in: 0...200, step: 2.5).tint(PRIMEColor.accentElectric)
                    }

                    if session.endedAt == nil {
                        PRIMEButton(title: "Записать подход") { logSet(session: session) }
                        PRIMEButton(title: "Завершить сессию", style: .ghost) {
                            try? container.fitnessService.finishSession(session)
                            banner = "Сессия завершена"
                        }
                    }
                }
            }
        }
    }

    private func start(_ program: WorkoutProgram) {
        do {
            _ = try container.fitnessService.startSession(title: program.title, programId: program.id)
            banner = "Тренировка начата"
        } catch {
            banner = error.localizedDescription
        }
    }

    private func logSet(session: WorkoutSession) {
        guard let exerciseId = selectedExerciseId ?? exercises.first?.id else { return }
        do {
            let existing = try container.fitnessService.sets(sessionId: session.id)
            let nextIndex = (existing.map(\.setIndex).max() ?? 0) + 1
            let result = try container.fitnessService.logSet(
                sessionId: session.id,
                exerciseId: exerciseId,
                setIndex: nextIndex,
                reps: reps,
                weightKg: weight
            )
            banner = result.1 == nil ? "Подход сохранён" : "Новый PR!"
        } catch {
            banner = error.localizedDescription
        }
    }
}
