import SwiftUI

enum AppTab: String, CaseIterable, Identifiable {
    case home
    case development
    case quests
    case ai
    case profile

    var id: String { rawValue }

    var title: String {
        switch self {
        case .home: return "Главная"
        case .development: return "Развитие"
        case .quests: return "Задания"
        case .ai: return "ИИ"
        case .profile: return "Профиль"
        }
    }

    var systemImage: String {
        switch self {
        case .home: return "house.fill"
        case .development: return "circle.grid.cross.fill"
        case .quests: return "checkmark.seal.fill"
        case .ai: return "sparkles"
        case .profile: return "person.crop.circle.fill"
        }
    }
}

struct MainTabView: View {
    @State private var selectedTab: AppTab = .home

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem { Label(AppTab.home.title, systemImage: AppTab.home.systemImage) }
                .tag(AppTab.home)

            DevelopmentView()
                .tabItem { Label(AppTab.development.title, systemImage: AppTab.development.systemImage) }
                .tag(AppTab.development)

            QuestsView()
                .tabItem { Label(AppTab.quests.title, systemImage: AppTab.quests.systemImage) }
                .tag(AppTab.quests)

            AICenterView()
                .tabItem { Label(AppTab.ai.title, systemImage: AppTab.ai.systemImage) }
                .tag(AppTab.ai)

            ProfileView()
                .tabItem { Label(AppTab.profile.title, systemImage: AppTab.profile.systemImage) }
                .tag(AppTab.profile)
        }
        .tint(PRIMEColor.accentElectric)
    }
}
