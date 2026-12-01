import SwiftUI

struct PRIMECard<Content: View>: View {
    private let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(PRIMESpacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(PRIMEColor.surface)
            .clipShape(RoundedRectangle(cornerRadius: PRIMERadius.lg, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: PRIMERadius.lg, style: .continuous)
                    .stroke(PRIMEColor.border, lineWidth: 1)
            )
    }
}
