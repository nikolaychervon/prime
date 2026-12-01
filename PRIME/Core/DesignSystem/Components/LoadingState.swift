import SwiftUI

struct LoadingState: View {
    var message: String = "Загрузка…"

    var body: some View {
        VStack(spacing: PRIMESpacing.sm) {
            ProgressView()
                .tint(PRIMEColor.accentElectric)
            Text(message)
                .font(PRIMETypography.callout)
                .foregroundStyle(PRIMEColor.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
