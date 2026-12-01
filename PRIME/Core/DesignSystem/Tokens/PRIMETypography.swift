import SwiftUI

/// Dynamic Type–aware text styles for premium dark UI.
enum PRIMETypography {
    static let display = Font.system(.largeTitle, design: .rounded).weight(.bold)
    static let title = Font.system(.title2, design: .rounded).weight(.semibold)
    static let headline = Font.system(.headline, design: .rounded).weight(.semibold)
    static let body = Font.system(.body, design: .default)
    static let callout = Font.system(.callout, design: .default).weight(.medium)
    static let caption = Font.system(.caption, design: .default).weight(.medium)
    static let mono = Font.system(.footnote, design: .monospaced).weight(.medium)
}
