import SwiftUI

enum PRIMEColor {
    /// Deep black canvas
    static let background = Color(red: 0.04, green: 0.04, blue: 0.06)
    /// Graphite surfaces
    static let surface = Color(red: 0.10, green: 0.10, blue: 0.13)
    static let surfaceElevated = Color(red: 0.14, green: 0.14, blue: 0.18)
    /// Borders / dividers
    static let border = Color.white.opacity(0.08)
    /// Primary text
    static let textPrimary = Color.white.opacity(0.96)
    static let textSecondary = Color.white.opacity(0.62)
    static let textTertiary = Color.white.opacity(0.38)
    /// Accents — purple + electric blue
    static let accentPurple = Color(red: 0.56, green: 0.32, blue: 0.95)
    static let accentElectric = Color(red: 0.20, green: 0.62, blue: 1.0)
    /// Status
    static let success = Color(red: 0.22, green: 0.78, blue: 0.48)
    static let warning = Color(red: 0.95, green: 0.68, blue: 0.22)
    static let danger = Color(red: 0.95, green: 0.32, blue: 0.36)

    static let gradientAccent = LinearGradient(
        colors: [accentPurple, accentElectric],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}
