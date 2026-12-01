import SwiftUI

struct StatCard: View {
    let title: String
    let value: String
    var subtitle: String?

    var body: some View {
        PRIMECard {
            VStack(alignment: .leading, spacing: PRIMESpacing.xs) {
                Text(title)
                    .font(PRIMETypography.caption)
                    .foregroundStyle(PRIMEColor.textSecondary)
                Text(value)
                    .font(PRIMETypography.title)
                    .foregroundStyle(PRIMEColor.textPrimary)
                if let subtitle {
                    Text(subtitle)
                        .font(PRIMETypography.caption)
                        .foregroundStyle(PRIMEColor.textTertiary)
                }
            }
        }
    }
}
