import SwiftUI

struct ProgressBar: View {
    let progress: Double
    var height: CGFloat = 8

    private var clamped: Double {
        min(max(progress, 0), 1)
    }

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(PRIMEColor.surfaceElevated)
                Capsule()
                    .fill(PRIMEColor.gradientAccent)
                    .frame(width: geo.size.width * clamped)
                    .animation(.easeInOut(duration: PRIMEMotion.normal), value: clamped)
            }
        }
        .frame(height: height)
        .accessibilityLabel("Прогресс \(Int((clamped * 100).rounded())) процентов")
    }
}
