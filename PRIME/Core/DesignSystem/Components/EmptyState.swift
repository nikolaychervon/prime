import SwiftUI

struct EmptyState: View {
    let title: String
    var message: String?
    var systemImage: String = "tray"
    var actionTitle: String?
    var action: (() -> Void)?

    var body: some View {
        VStack(spacing: PRIMESpacing.sm) {
            Image(systemName: systemImage)
                .font(.system(size: 36, weight: .light))
                .foregroundStyle(PRIMEColor.accentElectric.opacity(0.8))
            Text(title)
                .font(PRIMETypography.headline)
                .foregroundStyle(PRIMEColor.textPrimary)
                .multilineTextAlignment(.center)
            if let message {
                Text(message)
                    .font(PRIMETypography.callout)
                    .foregroundStyle(PRIMEColor.textSecondary)
                    .multilineTextAlignment(.center)
            }
            if let actionTitle, let action {
                PRIMEButton(title: actionTitle, style: .secondary, action: action)
                    .frame(maxWidth: 240)
                    .padding(.top, PRIMESpacing.xs)
            }
        }
        .padding(PRIMESpacing.lg)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}
