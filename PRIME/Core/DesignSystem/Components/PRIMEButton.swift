import SwiftUI

enum PRIMEButtonStyle {
    case primary
    case secondary
    case ghost
    case danger
}

struct PRIMEButton: View {
    let title: String
    var style: PRIMEButtonStyle = .primary
    var isEnabled: Bool = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(PRIMETypography.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, PRIMESpacing.sm)
                .foregroundStyle(foreground)
                .background(background)
                .clipShape(RoundedRectangle(cornerRadius: PRIMERadius.md, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: PRIMERadius.md, style: .continuous)
                        .stroke(border, lineWidth: style == .ghost ? 1 : 0)
                )
        }
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : 0.45)
        .buttonStyle(.plain)
    }

    private var foreground: Color {
        switch style {
        case .primary: return .white
        case .secondary: return PRIMEColor.textPrimary
        case .ghost: return PRIMEColor.accentElectric
        case .danger: return .white
        }
    }

    @ViewBuilder
    private var background: some View {
        switch style {
        case .primary:
            PRIMEColor.gradientAccent
        case .secondary:
            PRIMEColor.surfaceElevated
        case .ghost:
            Color.clear
        case .danger:
            PRIMEColor.danger
        }
    }

    private var border: Color {
        style == .ghost ? PRIMEColor.border : .clear
    }
}
