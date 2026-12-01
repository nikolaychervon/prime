import SwiftUI
import SwiftData

struct RootView: View {
    @Environment(\.appContainer) private var container

    var body: some View {
        RootContent(lock: container.appLockService)
    }
}

private struct RootContent: View {
    @Environment(\.appContainer) private var container
    @Environment(\.scenePhase) private var scenePhase
    @ObservedObject var lock: AppLockService
    @Query private var profiles: [UserProfile]
    @Query private var settingsList: [AppSettings]

    private var settings: AppSettings? { settingsList.first }

    var body: some View {
        ZStack {
            Group {
                if let profile = profiles.first, profile.onboardingCompleted {
                    MainTabView()
                } else {
                    OnboardingFlowView()
                }
            }
            .disabled(isLocked)
            .blur(radius: isLocked ? 12 : 0)

            if isLocked {
                AppLockView()
                    .transition(.opacity)
            }
        }
        .background(PRIMEColor.background.ignoresSafeArea())
        .animation(.easeInOut(duration: PRIMEMotion.normal), value: isLocked)
        .task {
            try? container.seedService.ensureBaselineData()
            if let settings {
                BackupExclusionService.applyDefaultSensitiveExclusions(
                    exclude: settings.excludeSensitiveFromBackup
                )
                if settings.faceIDEnabled {
                    lock.lockIfEnabled(settings: settings)
                }
            }
        }
        .onChange(of: scenePhase) { _, phase in
            guard let settings else { return }
            if phase == .background || phase == .inactive {
                lock.handleScenePhaseBackground(settings: settings)
            }
        }
        .onReceive(Timer.publish(every: 5, on: .main, in: .common).autoconnect()) { now in
            guard let settings else { return }
            lock.checkAutoLock(settings: settings, now: now)
        }
        .simultaneousGesture(
            DragGesture(minimumDistance: 0).onChanged { _ in
                lock.registerInteraction()
            }
        )
    }

    private var isLocked: Bool {
        guard let settings, settings.faceIDEnabled else { return false }
        return !lock.isUnlocked
    }
}
