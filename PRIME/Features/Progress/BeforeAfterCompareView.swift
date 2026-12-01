import SwiftUI

struct BeforeAfterCompareView: View {
    let title: String
    let beforeName: String
    let afterName: String
    let notes: String

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PRIMESpacing.lg) {
                SectionHeader(title: title, subtitle: "Локальное сравнение до/после")
                HStack(alignment: .top, spacing: PRIMESpacing.sm) {
                    comparePane(label: "До", name: beforeName)
                    comparePane(label: "После", name: afterName)
                }
                if !notes.isEmpty {
                    Text(notes)
                        .font(PRIMETypography.callout)
                        .foregroundStyle(PRIMEColor.textSecondary)
                }
                Text("Превью файлов открывается из локального хранилища на устройстве (Mac smoke).")
                    .font(PRIMETypography.caption)
                    .foregroundStyle(PRIMEColor.textTertiary)
            }
            .padding(PRIMESpacing.md)
        }
        .background(PRIMEColor.background.ignoresSafeArea())
        .navigationTitle("Сравнение")
    }

    private func comparePane(label: String, name: String) -> some View {
        PRIMECard {
            VStack(spacing: PRIMESpacing.sm) {
                Text(label)
                    .font(PRIMETypography.caption)
                    .foregroundStyle(PRIMEColor.accentElectric)
                RoundedRectangle(cornerRadius: PRIMERadius.md, style: .continuous)
                    .fill(PRIMEColor.surfaceElevated)
                    .frame(height: 160)
                    .overlay {
                        Image(systemName: "photo")
                            .foregroundStyle(PRIMEColor.textTertiary)
                    }
                Text(name)
                    .font(PRIMETypography.callout)
                    .foregroundStyle(PRIMEColor.textPrimary)
                    .multilineTextAlignment(.center)
            }
        }
    }
}
