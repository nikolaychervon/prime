import Foundation

/// Configurable rank thresholds (RPG Stage 4).
struct RankTier: Equatable, Sendable, Identifiable {
    let rank: CharacterRank
    let minLevel: Int
    let titleRU: String
    let summaryRU: String

    var id: String { rank.rawValue }
}

enum RankConfig {
    static let tiers: [RankTier] = [
        .init(rank: .recruit, minLevel: 1, titleRU: "Рекрут", summaryRU: "Старт пути"),
        .init(rank: .hunter, minLevel: 5, titleRU: "Охотник", summaryRU: "Стабильный прогресс"),
        .init(rank: .elite, minLevel: 15, titleRU: "Элита", summaryRU: "Высокая дисциплина"),
        .init(rank: .apex, minLevel: 30, titleRU: "Апекс", summaryRU: "Верхний эшелон"),
        .init(rank: .legend, minLevel: 50, titleRU: "Легенда", summaryRU: "Эталон эволюции")
    ]

    static func rank(forLevel level: Int) -> CharacterRank {
        let sorted = tiers.sorted { $0.minLevel > $1.minLevel }
        return sorted.first(where: { level >= $0.minLevel })?.rank ?? .recruit
    }

    static func tier(for rank: CharacterRank) -> RankTier {
        tiers.first(where: { $0.rank == rank }) ?? tiers[0]
    }
}
