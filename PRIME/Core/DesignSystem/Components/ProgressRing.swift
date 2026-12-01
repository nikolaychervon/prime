import SwiftUI

struct ProgressRing: View {
    let progress: Double
    var lineWidth: CGFloat = 10
    var size: CGFloat = 88
    var label: String?

    private var clamped: Double {
        min(max(progress, 0), 1)
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(PRIMEColor.surfaceElevated, lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: clamped)
                .stroke(
                    PRIMEColor.gradientAccent,
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: PRIMEMotion.normal), value: clamped)

            if let label {
                Text(label)
                    .font(PRIMETypography.headline)
                    .foregroundStyle(PRIMEColor.textPrimary)
            } else {
                Text("\(Int((clamped * 100).rounded()))")
                    .font(PRIMETypography.headline)
                    .foregroundStyle(PRIMEColor.textPrimary)
            }
        }
        .frame(width: size, height: size)
        .accessibilityLabel("Прогресс \(Int((clamped * 100).rounded())) процентов")
    }
}
