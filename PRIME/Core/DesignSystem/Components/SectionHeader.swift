import SwiftUI

struct SectionHeader: View {
    let title: String
    var subtitle: String?

    var body: some View {
        VStack(alignment: .leading, spacing: PRIMESpacing.xxs) {
            Text(title)
                .font(PRIMETypography.headline)
                .foregroundStyle(PRIMEColor.textPrimary)
            if let subtitle {
                Text(subtitle)
                    .font(PRIMETypography.callout)
                    .foregroundStyle(PRIMEColor.textSecondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
