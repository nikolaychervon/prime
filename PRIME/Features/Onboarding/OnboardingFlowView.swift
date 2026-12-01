import SwiftUI
import SwiftData

@MainActor
final class OnboardingViewModel: ObservableObject {
    @Published var step: Int = 0
    @Published var displayName: String = ""
    @Published var isSaving = false
    @Published var errorMessage: String?

    private let container: AppContainer

    init(container: AppContainer) {
        self.container = container
    }

    var canContinueName: Bool {
        !displayName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    func complete() async {
        isSaving = true
        errorMessage = nil
        defer { isSaving = false }

        do {
            try container.seedService.ensureBaselineData()
            guard let profile = try container.profileRepository.fetchProfile() else {
                errorMessage = "Не удалось создать профиль"
                return
            }
            profile.displayName = displayName.trimmingCharacters(in: .whitespacesAndNewlines)
            profile.onboardingCompleted = true
            profile.sloganAcknowledged = true
            try container.profileRepository.saveProfile(profile)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

struct OnboardingFlowView: View {
    @Environment(\.appContainer) private var container
    @StateObject private var box = OnboardingVMBox()

    var body: some View {
        NavigationStack {
            VStack(spacing: PRIMESpacing.lg) {
                Spacer(minLength: PRIMESpacing.lg)

                Text("PRIME")
                    .font(PRIMETypography.display)
                    .foregroundStyle(PRIMEColor.gradientAccent)

                Text("BECOME YOUR BEST VERSION")
                    .font(PRIMETypography.caption)
                    .foregroundStyle(PRIMEColor.textTertiary)
                    .tracking(1.2)

                Group {
                    switch box.viewModel.step {
                    case 0:
                        welcomeStep
                    case 1:
                        nameStep
                    default:
                        dossierStep
                    }
                }
                .animation(.easeInOut(duration: PRIMEMotion.normal), value: box.viewModel.step)

                if let errorMessage = box.viewModel.errorMessage {
                    Text(errorMessage)
                        .font(PRIMETypography.caption)
                        .foregroundStyle(PRIMEColor.danger)
                }

                Spacer()
            }
            .padding(PRIMESpacing.lg)
            .background(PRIMEColor.background.ignoresSafeArea())
            .onAppear { box.bindIfNeeded(container: container) }
        }
    }

    private var welcomeStep: some View {
        VStack(spacing: PRIMESpacing.md) {
            SectionHeader(
                title: "Добро пожаловать",
                subtitle: "Личная система эволюции. Данные только на этом iPhone."
            )
            PRIMEButton(title: "Начать") {
                box.viewModel.step = 1
            }
        }
    }

    private var nameStep: some View {
        VStack(spacing: PRIMESpacing.md) {
            SectionHeader(
                title: "Как вас называть?",
                subtitle: "Имя останется локально в профиле"
            )
            TextField("Имя", text: $box.viewModel.displayName)
                .textInputAutocapitalization(.words)
                .padding(PRIMESpacing.sm)
                .background(PRIMEColor.surface)
                .clipShape(RoundedRectangle(cornerRadius: PRIMERadius.md, style: .continuous))
                .foregroundStyle(PRIMEColor.textPrimary)

            PRIMEButton(
                title: "Продолжить",
                isEnabled: box.viewModel.canContinueName
            ) {
                box.viewModel.step = 2
            }
        }
    }

    private var dossierStep: some View {
        VStack(spacing: PRIMESpacing.md) {
            SectionHeader(
                title: "Стартовое досье",
                subtitle: "Создадим профиль, персонажа и 8 областей. Без фейковой истории достижений."
            )
            PRIMECard {
                VStack(alignment: .leading, spacing: PRIMESpacing.xs) {
                    Text("Имя: \(box.viewModel.displayName)")
                        .foregroundStyle(PRIMEColor.textPrimary)
                    Text("Уровень: 1 · Ранг: Рекрут")
                        .foregroundStyle(PRIMEColor.textSecondary)
                    Text("Области: 8 × нейтральный старт 50")
                        .foregroundStyle(PRIMEColor.textSecondary)
                }
                .font(PRIMETypography.callout)
            }
            PRIMEButton(
                title: box.viewModel.isSaving ? "Сохранение…" : "Войти в PRIME",
                isEnabled: !box.viewModel.isSaving
            ) {
                Task { await box.viewModel.complete() }
            }
        }
    }
}

@MainActor
private final class OnboardingVMBox: ObservableObject {
    @Published var viewModel: OnboardingViewModel
    private var bound = false

    init() {
        // Temporary until environment binds real container.
        self.viewModel = OnboardingViewModel(container: AppContainer.bootstrap(inMemory: true))
    }

    func bindIfNeeded(container: AppContainer) {
        guard !bound else { return }
        viewModel = OnboardingViewModel(container: container)
        bound = true
    }
}
