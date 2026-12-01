import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.appContainer) private var container
    @Query private var settingsList: [AppSettings]
    @State private var banner: String?
    @State private var showWipeStep1 = false
    @State private var showWipeStep2 = false
    @State private var wipeConfirmationText = ""
    @State private var isWiping = false

    private var settings: AppSettings? { settingsList.first }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PRIMESpacing.lg) {
                SectionHeader(title: "Безопасность", subtitle: "Локальная защита на устройстве")
                if let banner {
                    Text(banner)
                        .font(PRIMETypography.caption)
                        .foregroundStyle(PRIMEColor.success)
                }

                if let settings {
                    PRIMECard {
                        VStack(alignment: .leading, spacing: PRIMESpacing.md) {
                            Toggle(isOn: Binding(
                                get: { settings.faceIDEnabled },
                                set: { newValue in
                                    settings.faceIDEnabled = newValue
                                    save(settings)
                                    if newValue {
                                        container.appLockService.lockIfEnabled(settings: settings)
                                    } else {
                                        container.appLockService.clearLock()
                                    }
                                }
                            )) {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Блокировка приложения")
                                        .foregroundStyle(PRIMEColor.textPrimary)
                                    Text(container.appLockService.biometryDisplayName() + " / код устройства")
                                        .font(PRIMETypography.caption)
                                        .foregroundStyle(PRIMEColor.textSecondary)
                                }
                            }
                            .tint(PRIMEColor.accentElectric)

                            VStack(alignment: .leading, spacing: PRIMESpacing.xs) {
                                Text("Автоблокировка: \(settings.autoLockSeconds == 0 ? "только фон" : "\(settings.autoLockSeconds) сек")")
                                    .font(PRIMETypography.callout)
                                    .foregroundStyle(PRIMEColor.textSecondary)
                                Slider(
                                    value: Binding(
                                        get: { Double(settings.autoLockSeconds) },
                                        set: {
                                            settings.autoLockSeconds = Int($0)
                                            save(settings)
                                        }
                                    ),
                                    in: 0...300,
                                    step: 15
                                )
                                .tint(PRIMEColor.accentElectric)
                                .disabled(!settings.faceIDEnabled)
                            }
                        }
                    }

                    SectionHeader(title: "Уведомления", subtitle: "Локальные напоминания UserNotifications")
                    PRIMECard {
                        VStack(alignment: .leading, spacing: PRIMESpacing.sm) {
                            PRIMEButton(title: "Разрешить уведомления", style: .secondary) {
                                Task {
                                    _ = try? await container.notificationService.requestAuthorization()
                                    banner = "Статус уведомлений обновлён"
                                }
                            }
                            shareToggle("Привычки", settings.notifyHabits) {
                                settings.notifyHabits = $0; save(settings)
                            }
                            shareToggle("Задания", settings.notifyTasks) {
                                settings.notifyTasks = $0; save(settings)
                            }
                            shareToggle("Тренировки", settings.notifyWorkouts) {
                                settings.notifyWorkouts = $0; save(settings)
                            }
                            shareToggle("События", settings.notifyEvents) {
                                settings.notifyEvents = $0; save(settings)
                            }
                        }
                    }

                    NavigationLink {
                        DashboardOrderEditorView()
                    } label: {
                        PRIMECard {
                            HStack {
                                Text("Порядок карточек главной")
                                    .font(PRIMETypography.headline)
                                    .foregroundStyle(PRIMEColor.textPrimary)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundStyle(PRIMEColor.textTertiary)
                            }
                        }
                    }
                    .buttonStyle(.plain)

                    SectionHeader(title: "Резервные копии", subtitle: nil)
                    PRIMECard {
                        VStack(alignment: .leading, spacing: PRIMESpacing.sm) {
                            Toggle(isOn: Binding(
                                get: { settings.excludeSensitiveFromBackup },
                                set: { newValue in
                                    settings.excludeSensitiveFromBackup = newValue
                                    save(settings)
                                    applyBackup(exclude: newValue)
                                }
                            )) {
                                Text("Исключать медиа/финансы из бэкапа")
                                    .foregroundStyle(PRIMEColor.textPrimary)
                            }
                            .tint(PRIMEColor.accentElectric)

                            Text(BackupExclusionService.dataLossWarningRU)
                                .font(PRIMETypography.caption)
                                .foregroundStyle(PRIMEColor.warning)
                        }
                    }

                    SectionHeader(
                        title: "Разрешения для будущего ИИ",
                        subtitle: "По умолчанию выключено. Без сервера данные никуда не уходят."
                    )
                    PRIMECard {
                        VStack(alignment: .leading, spacing: PRIMESpacing.sm) {
                            shareToggle("Фитнес", settings.aiShareFitnessAllowed) {
                                settings.aiShareFitnessAllowed = $0; save(settings)
                            }
                            shareToggle("Питание", settings.aiShareNutritionAllowed) {
                                settings.aiShareNutritionAllowed = $0; save(settings)
                            }
                            shareToggle("Финансы", settings.aiShareFinanceAllowed) {
                                settings.aiShareFinanceAllowed = $0; save(settings)
                            }
                            shareToggle("Дневник", settings.aiShareJournalAllowed) {
                                settings.aiShareJournalAllowed = $0; save(settings)
                            }
                        }
                    }

                    SectionHeader(title: "Конфиденциальность", subtitle: nil)
                    PRIMECard {
                        VStack(alignment: .leading, spacing: PRIMESpacing.sm) {
                            Text(PrivacyCopy.bodyRU)
                                .font(PRIMETypography.callout)
                                .foregroundStyle(PRIMEColor.textSecondary)
                            Toggle(isOn: Binding(
                                get: { settings.privacyPolicyAcknowledged },
                                set: { settings.privacyPolicyAcknowledged = $0; save(settings) }
                            )) {
                                Text("Ознакомлен с политикой локальных данных")
                                    .foregroundStyle(PRIMEColor.textPrimary)
                            }
                            .tint(PRIMEColor.accentElectric)
                        }
                    }

                    SectionHeader(title: "Опасная зона", subtitle: DataWipeService.uxNoteRU)
                    PRIMEButton(
                        title: isWiping ? "Удаление…" : "Стереть все данные",
                        style: .danger,
                        isEnabled: !isWiping
                    ) {
                        wipeConfirmationText = ""
                        showWipeStep1 = true
                    }
                } else {
                    LoadingState(message: "Загрузка настроек…")
                        .frame(height: 120)
                }
            }
            .padding(PRIMESpacing.md)
        }
        .background(PRIMEColor.background.ignoresSafeArea())
        .navigationTitle("Настройки")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Удалить все данные PRIME?", isPresented: $showWipeStep1) {
            Button("Продолжить", role: .destructive) { showWipeStep2 = true }
            Button("Отмена", role: .cancel) {}
        } message: {
            Text("Шаг 1 из 2. Будут удалены база SwiftData, медиа, чаты ИИ и прогресс. Затем откроется онбординг.")
        }
        .sheet(isPresented: $showWipeStep2) {
            WipeConfirmationSheet(
                confirmationText: $wipeConfirmationText,
                isWiping: isWiping,
                onCancel: { showWipeStep2 = false },
                onConfirm: { performWipe() }
            )
            .presentationDetents([.medium])
            .preferredColorScheme(.dark)
        }
        .onAppear {
            if let settings {
                applyBackup(exclude: settings.excludeSensitiveFromBackup)
            }
        }
    }

    private func shareToggle(_ title: String, _ value: Bool, onChange: @escaping (Bool) -> Void) -> some View {
        Toggle(isOn: Binding(get: { value }, set: onChange)) {
            Text(title).foregroundStyle(PRIMEColor.textPrimary)
        }
        .tint(PRIMEColor.accentElectric)
    }

    private func save(_ settings: AppSettings) {
        do {
            try container.settingsRepository.saveSettings(settings)
            banner = "Сохранено"
        } catch {
            banner = error.localizedDescription
        }
    }

    private func applyBackup(exclude: Bool) {
        let results = BackupExclusionService.applyDefaultSensitiveExclusions(exclude: exclude)
        if results.contains(where: { $0.errorDescription != nil }) {
            banner = results.compactMap(\.errorDescription).joined(separator: "; ")
        } else {
            banner = exclude ? "Исключение из бэкапа включено" : "Исключение из бэкапа выключено"
        }
    }

    private func performWipe() {
        isWiping = true
        defer { isWiping = false }
        do {
            try container.dataWipeService.wipeAllLocalData()
            showWipeStep2 = false
            wipeConfirmationText = ""
            banner = "Все данные удалены. Пройдите онбординг заново."
        } catch {
            banner = error.localizedDescription
        }
    }
}

private struct WipeConfirmationSheet: View {
    @Binding var confirmationText: String
    let isWiping: Bool
    let onCancel: () -> Void
    let onConfirm: () -> Void

    private var canConfirm: Bool {
        confirmationText.trimmingCharacters(in: .whitespacesAndNewlines) == DataWipeService.confirmationPhrase
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: PRIMESpacing.lg) {
                SectionHeader(
                    title: "Шаг 2 из 2 — подтверждение",
                    subtitle: "Введите \(DataWipeService.confirmationPhrase) заглавными буквами"
                )
                Text(DataWipeService.uxNoteRU)
                    .font(PRIMETypography.callout)
                    .foregroundStyle(PRIMEColor.warning)
                TextField(DataWipeService.confirmationPhrase, text: $confirmationText)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                    .padding(PRIMESpacing.sm)
                    .background(PRIMEColor.surfaceElevated)
                    .clipShape(RoundedRectangle(cornerRadius: PRIMERadius.md, style: .continuous))
                    .foregroundStyle(PRIMEColor.textPrimary)
                PRIMEButton(
                    title: isWiping ? "Удаление…" : "Стереть безвозвратно",
                    style: .danger,
                    isEnabled: canConfirm && !isWiping,
                    action: onConfirm
                )
                PRIMEButton(title: "Отмена", style: .ghost, action: onCancel)
                Spacer()
            }
            .padding(PRIMESpacing.lg)
            .background(PRIMEColor.background.ignoresSafeArea())
            .navigationTitle("Сброс данных")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

enum PrivacyCopy {
    static let bodyRU = """
    PRIME хранит данные только на этом iPhone (SwiftData + локальные файлы). В v1 нет аккаунта, облака, HealthKit и OpenAI. \
    ИИ-провайдер не подключён: история чата может сохраняться локально, но ответы не симулируются. \
    Разрешения на «доступ ИИ к модулям» нужны только для будущего серверного подключения и по умолчанию выключены.
    """
}
