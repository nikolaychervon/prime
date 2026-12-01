import SwiftUI

struct QuestCard: View {
    let title: String
    var subtitle: String?
    var xpReward: Int
    var isCompleted: Bool = false

    var body: some View {
        PRIMECard {
            HStack(alignment: .top, spacing: PRIMESpacing.sm) {
                Image(systemName: isCompleted ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isCompleted ? PRIMEColor.success : PRIMEColor.textTertiary)
                    .font(.title3)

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

                Spacer(minLength: 0)

                Text("+\(xpReward) XP")
                    .font(PRIMETypography.mono)
                    .foregroundStyle(PRIMEColor.accentPurple)
            }
        }
    }
}
