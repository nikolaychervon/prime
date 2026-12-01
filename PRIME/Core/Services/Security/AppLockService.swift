import Foundation
import LocalAuthentication

enum AppLockError: Error, LocalizedError, Equatable {
    case notAvailable
    case cancelled
    case failed(String)

    var errorDescription: String? {
        switch self {
        case .notAvailable: return "Биометрия / код недоступны на устройстве"
        case .cancelled: return "Разблокировка отменена"
        case .failed(let message): return message
        }
    }
}

/// Face ID / Touch ID with device passcode fallback via LocalAuthentication.
@MainActor
final class AppLockService: ObservableObject {
    @Published private(set) var isUnlocked: Bool = true
    @Published private(set) var lastUnlockAt: Date?
    @Published private(set) var lastError: String?

    private var lastInteractionAt: Date = .now
    private let contextFactory: () -> LAContext

    init(contextFactory: @escaping () -> LAContext = { LAContext() }) {
        self.contextFactory = contextFactory
    }

    func registerInteraction() {
        lastInteractionAt = .now
    }

    func lockIfEnabled(settings: AppSettings) {
        guard settings.faceIDEnabled else {
            clearLock()
            return
        }
        isUnlocked = false
    }

    /// Used when the user disables app lock in Settings.
    func clearLock() {
        isUnlocked = true
        lastInteractionAt = .now
    }

    /// Call on scene phase background / inactive.
    func handleScenePhaseBackground(settings: AppSettings) {
        lockIfEnabled(settings: settings)
    }

    /// Auto-lock after inactivity while app is active.
    func checkAutoLock(settings: AppSettings, now: Date = .now) {
        guard settings.faceIDEnabled, isUnlocked else { return }
        let timeout = max(settings.autoLockSeconds, 0)
        guard timeout > 0 else { return }
        if now.timeIntervalSince(lastInteractionAt) >= Double(timeout) {
            isUnlocked = false
        }
    }

    func biometryDisplayName() -> String {
        let context = contextFactory()
        var error: NSError?
        _ = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
        switch context.biometryType {
        case .faceID: return "Face ID"
        case .touchID: return "Touch ID"
        case .opticID: return "Optic ID"
        default: return "Код устройства"
        }
    }

    func canAuthenticate() -> Bool {
        let context = contextFactory()
        var error: NSError?
        return context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error)
    }

    func unlock(reason: String = "Разблокируйте PRIME") async throws {
        lastError = nil
        let context = contextFactory()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) else {
            let message = error?.localizedDescription ?? AppLockError.notAvailable.localizedDescription
            lastError = message
            throw AppLockError.notAvailable
        }

        do {
            let success = try await context.evaluatePolicy(
                .deviceOwnerAuthentication,
                localizedReason: reason
            )
            guard success else {
                throw AppLockError.failed("Не удалось разблокировать")
            }
            isUnlocked = true
            lastUnlockAt = .now
            lastInteractionAt = .now
        } catch let laError as LAError {
            switch laError.code {
            case .userCancel, .appCancel, .systemCancel:
                throw AppLockError.cancelled
            default:
                lastError = laError.localizedDescription
                throw AppLockError.failed(laError.localizedDescription)
            }
        }
    }
}
