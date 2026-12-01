import SwiftUI

struct CharacterStatusCard: View {
    let level: Int
    let rankTitle: String
    let xpIntoLevel: Int
    let xpForNextLevel: Int

    private var progress: Double {
        guard xpForNextLevel > 0 else { return 0 }
        return Double(xpIntoLevel) / Double(xpForNextLevel)
    }

    var body: some View {
        PRIMECard {
            VStack(alignment: .leading, spacing: PRIMESpacing.sm) {
                HStack {
                    Text("Уровень \(level)")
                        .font(PRIMETypography.headline)
                        .foregroundStyle(PRIMEColor.textPrimary)
                    Spacer()
                    Text(rankTitle)
                        .font(PRIMETypography.callout)
                        .foregroundStyle(PRIMEColor.accentElectric)
                }
                ProgressBar(progress: progress)
                Text("\(xpIntoLevel) / \(xpForNextLevel) XP")
                    .font(PRIMETypography.caption)
                    .foregroundStyle(PRIMEColor.textSecondary)
            }
        }
    }
}
