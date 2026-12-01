import Foundation

enum CharacterRank: String, Codable, CaseIterable, Sendable {
    case recruit
    case hunter
    case elite
    case apex
    case legend

    var titleRU: String {
        switch self {
        case .recruit: return "Рекрут"
        case .hunter: return "Охотник"
        case .elite: return "Элита"
        case .apex: return "Апекс"
        case .legend: return "Легенда"
        }
    }

    static func forLevel(_ level: Int) -> CharacterRank {
        RankConfig.rank(forLevel: level)
    }
}
