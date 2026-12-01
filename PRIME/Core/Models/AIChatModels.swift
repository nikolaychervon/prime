import Foundation
import SwiftData

enum AIMentorMode: String, Codable, CaseIterable, Identifiable, Sendable {
    case strategist
    case coach
    case nutritionist
    case financeAdvisor
    case psychologist
    case learningMentor

    var id: String { rawValue }

    var titleRU: String {
        switch self {
        case .strategist: return "Стратег"
        case .coach: return "Тренер"
        case .nutritionist: return "Нутрициолог"
        case .financeAdvisor: return "Финансовый советник"
        case .psychologist: return "Психолог"
        case .learningMentor: return "Наставник по обучению"
        }
    }

    var systemRoleHint: String {
        switch self {
        case .strategist: return "life-strategist"
        case .coach: return "fitness-coach"
        case .nutritionist: return "nutritionist"
        case .financeAdvisor: return "finance-advisor"
        case .psychologist: return "psychologist"
        case .learningMentor: return "learning-mentor"
        }
    }

    var requiredShareGate: AIDataShareGate? {
        switch self {
        case .strategist: return nil
        case .coach: return .fitness
        case .nutritionist: return .nutrition
        case .financeAdvisor: return .finance
        case .psychologist: return .journal
        case .learningMentor: return nil
        }
    }
}

enum AIDataShareGate: String, Codable, CaseIterable, Sendable {
    case fitness
    case nutrition
    case finance
    case journal

    var titleRU: String {
        switch self {
        case .fitness: return "Данные фитнеса"
        case .nutrition: return "Данные питания"
        case .finance: return "Финансовые данные"
        case .journal: return "Дневник / настроение"
        }
    }
}

enum AIChatRole: String, Codable, Sendable {
    case user
    case assistant
    case system
}

@Model
final class AIChatThread {
    @Attribute(.unique) var id: UUID
    var modeRaw: String
    var title: String
    var createdAt: Date
    var updatedAt: Date

    var mode: AIMentorMode {
        get { AIMentorMode(rawValue: modeRaw) ?? .strategist }
        set { modeRaw = newValue.rawValue }
    }

    init(
        id: UUID = UUID(),
        mode: AIMentorMode,
        title: String? = nil,
        createdAt: Date = .now,
        updatedAt: Date = .now
    ) {
        self.id = id
        self.modeRaw = mode.rawValue
        self.title = title ?? mode.titleRU
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

@Model
final class AIChatMessage {
    @Attribute(.unique) var id: UUID
    var threadId: UUID
    var roleRaw: String
    var body: String
    /// True when message records a failed/disconnected attempt (not a fabricated answer).
    var isSystemNotice: Bool
    var createdAt: Date

    var role: AIChatRole {
        get { AIChatRole(rawValue: roleRaw) ?? .user }
        set { roleRaw = newValue.rawValue }
    }

    init(
        id: UUID = UUID(),
        threadId: UUID,
        role: AIChatRole,
        body: String,
        isSystemNotice: Bool = false,
        createdAt: Date = .now
    ) {
        self.id = id
        self.threadId = threadId
        self.roleRaw = role.rawValue
        self.body = body
        self.isSystemNotice = isSystemNotice
        self.createdAt = createdAt
    }
}
