import SwiftUI
import SwiftData

@main
struct PRIMEApp: App {
    private let container: AppContainer

    init() {
        self.container = AppContainer.bootstrap()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(\.appContainer, container)
                .preferredColorScheme(.dark)
        }
        .modelContainer(container.modelContainer)
    }
}
