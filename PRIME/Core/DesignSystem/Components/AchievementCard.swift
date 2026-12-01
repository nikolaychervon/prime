import SwiftUI

struct AchievementCard: View {
    let title: String
    var subtitle: String?
    var isUnlocked: Bool = false

    var body: some View {
        PRIMECard {
            HStack(spacing: PRIMESpacing.sm) {
                Image(systemName: isUnlocked ? "trophy.fill" : "lock.fill")
                    .foregroundStyle(isUnlocked ? PRIMEColor.warning : PRIMEColor.textTertiary)
                VStack(alignment: .leading, spacing: PRIMESpacing.xxs) {
                    Text(title)
                        .font(PRIMETypography.headline)
                        .foregroundStyle(PRIMEColor.textPrimary)
                    if let subtitle {
                        Text(subtitle)
                            .font(PRIMETypography.caption)
                            .foregroundStyle(PRIMEColor.textSecondary)
                    }
                }
                Spacer(minLength: 0)
            }
            .opacity(isUnlocked ? 1 : 0.7)
        }
    }
}
