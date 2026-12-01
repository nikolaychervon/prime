import Foundation
import SwiftData

@Model
final class LifeAreaRecord {
    @Attribute(.unique) var id: UUID
    var areaRaw: String
    var scoreCache: Double
    var updatedAt: Date

    var area: LifeAreaKind {
        get { LifeAreaKind(rawValue: areaRaw) ?? .discipline }
        set { areaRaw = newValue.rawValue }
    }

    init(
        id: UUID = UUID(),
        area: LifeAreaKind,
        scoreCache: Double = 50,
        updatedAt: Date = .now
    ) {
        self.id = id
        self.areaRaw = area.rawValue
        self.scoreCache = scoreCache
        self.updatedAt = updatedAt
    }
}
