import SwiftUI

struct AppLockView: View {
    @Environment(\.appContainer) private var container
    @State private var isUnlocking = false
    @State private var errorText: String?

    var body: some View {
        ZStack {
            PRIMEColor.background.ignoresSafeArea()
            VStack(spacing: PRIMESpacing.lg) {
                Text("PRIME")
                    .font(PRIMETypography.display)
                    .foregroundStyle(PRIMEColor.gradientAccent)
                Text("Приложение заблокировано")
                    .font(PRIMETypography.headline)
                    .foregroundStyle(PRIMEColor.textPrimary)
                Text("Используйте \(container.appLockService.biometryDisplayName()) или код устройства")
                    .font(PRIMETypography.callout)
                    .foregroundStyle(PRIMEColor.textSecondary)
                    .multilineTextAlignment(.center)

                if let errorText {
                    Text(errorText)
                        .font(PRIMETypography.caption)
                        .foregroundStyle(PRIMEColor.warning)
                        .multilineTextAlignment(.center)
                }

                PRIMEButton(
                    title: isUnlocking ? "Проверка…" : "Разблокировать",
                    isEnabled: !isUnlocking
                ) {
                    Task { await unlock() }
                }
                .frame(maxWidth: 280)
            }
            .padding(PRIMESpacing.lg)
        }
    }

    private func unlock() async {
        isUnlocking = true
        defer { isUnlocking = false }
        do {
            try await container.appLockService.unlock()
            errorText = nil
        } catch {
            errorText = error.localizedDescription
        }
    }
}
