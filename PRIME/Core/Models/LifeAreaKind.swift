import Foundation

/// Eight life areas — canonical product map.
enum LifeAreaKind: String, Codable, CaseIterable, Identifiable, Sendable {
    case physical
    case intellect
    case financeCareer
    case appearance
    case social
    case mental
    case lifestyle
    case discipline

    var id: String { rawValue }

    var titleRU: String {
        switch self {
        case .physical: return "Физическое"
        case .intellect: return "Интеллект"
        case .financeCareer: return "Финансы и карьера"
        case .appearance: return "Внешность"
        case .social: return "Социальное"
        case .mental: return "Ментальное"
        case .lifestyle: return "Образ жизни"
        case .discipline: return "Дисциплина"
        }
    }

    var systemImage: String {
        switch self {
        case .physical: return "figure.strengthtraining.traditional"
        case .intellect: return "brain.head.profile"
        case .financeCareer: return "chart.line.uptrend.xyaxis"
        case .appearance: return "sparkles"
        case .social: return "person.2.fill"
        case .mental: return "heart.circle"
        case .lifestyle: return "leaf.fill"
        case .discipline: return "flame.fill"
        }
    }
}
