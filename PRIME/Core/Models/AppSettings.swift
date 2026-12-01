import Foundation
import SwiftData

enum DashboardCardID: String, Codable, CaseIterable, Identifiable, Sendable {
    case character
    case lifeWheel
    case todayQuests
    case todayHabits
    case goals
    case quickLinks

    var id: String { rawValue }

    var titleRU: String {
        switch self {
        case .character: return "Персонаж"
        case .lifeWheel: return "Колесо жизни"
        case .todayQuests: return "Квесты сегодня"
        case .todayHabits: return "Привычки сегодня"
        case .goals: return "Цели"
        case .quickLinks: return "Быстрые ссылки"
        }
    }

    static let defaultOrder: [DashboardCardID] = Array(DashboardCardID.allCases)
}

@Model
final class AppSettings {
    @Attribute(.unique) var id: UUID
    var faceIDEnabled: Bool
    var autoLockSeconds: Int
    var dashboardCardOrderJSON: String
    var excludeSensitiveFromBackup: Bool
    var aiShareFitnessAllowed: Bool
    var aiShareNutritionAllowed: Bool
    var aiShareFinanceAllowed: Bool
    var aiShareJournalAllowed: Bool
    var privacyPolicyAcknowledged: Bool
    /// Notification toggles
    var notifyHabits: Bool
    var notifyTasks: Bool
    var notifyWorkouts: Bool
    var notifyEvents: Bool
    var activeTitleId: String
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        faceIDEnabled: Bool = false,
        autoLockSeconds: Int = 60,
        dashboardCardOrderJSON: String = "",
        excludeSensitiveFromBackup: Bool = true,
        aiShareFitnessAllowed: Bool = false,
        aiShareNutritionAllowed: Bool = false,
        aiShareFinanceAllowed: Bool = false,
        aiShareJournalAllowed: Bool = false,
        privacyPolicyAcknowledged: Bool = false,
        notifyHabits: Bool = true,
        notifyTasks: Bool = true,
        notifyWorkouts: Bool = true,
        notifyEvents: Bool = true,
        activeTitleId: String = "novice",
        updatedAt: Date = .now
    ) {
        self.id = id
        self.faceIDEnabled = faceIDEnabled
        self.autoLockSeconds = autoLockSeconds
        self.dashboardCardOrderJSON = dashboardCardOrderJSON.isEmpty
            ? DashboardCardID.defaultOrder.map(\.rawValue).joined(separator: ",")
            : dashboardCardOrderJSON
        self.excludeSensitiveFromBackup = excludeSensitiveFromBackup
        self.aiShareFitnessAllowed = aiShareFitnessAllowed
        self.aiShareNutritionAllowed = aiShareNutritionAllowed
        self.aiShareFinanceAllowed = aiShareFinanceAllowed
        self.aiShareJournalAllowed = aiShareJournalAllowed
        self.privacyPolicyAcknowledged = privacyPolicyAcknowledged
        self.notifyHabits = notifyHabits
        self.notifyTasks = notifyTasks
        self.notifyWorkouts = notifyWorkouts
        self.notifyEvents = notifyEvents
        self.activeTitleId = activeTitleId
        self.updatedAt = updatedAt
    }

    var dashboardCardOrder: [DashboardCardID] {
        get {
            let parts = dashboardCardOrderJSON.split(separator: ",").compactMap { DashboardCardID(rawValue: String($0)) }
            return parts.isEmpty ? DashboardCardID.defaultOrder : parts
        }
        set {
            dashboardCardOrderJSON = newValue.map(\.rawValue).joined(separator: ",")
        }
    }
}
