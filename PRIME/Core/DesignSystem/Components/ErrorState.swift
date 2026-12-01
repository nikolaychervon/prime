import SwiftUI

struct ErrorState: View {
    let title: String
    var message: String?
    var retryTitle: String = "Повторить"
    var onRetry: (() -> Void)?

    var body: some View {
        VStack(spacing: PRIMESpacing.md) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 32, weight: .light))
                .foregroundStyle(PRIMEColor.warning)
            Text(title)
                .font(PRIMETypography.headline)
                .foregroundStyle(PRIMEColor.textPrimary)
            if let message {
                Text(message)
                    .font(PRIMETypography.callout)
                    .foregroundStyle(PRIMEColor.textSecondary)
                    .multilineTextAlignment(.center)
            }
            if let onRetry {
                PRIMEButton(title: retryTitle, style: .secondary, action: onRetry)
                    .frame(maxWidth: 220)
            }
        }
        .padding(PRIMESpacing.lg)
    }
}
