import Foundation
import SwiftData

@Model
final class LifeAreaSignal {
    @Attribute(.unique) var id: UUID
    var areaRaw: String
    /// Stable metric key within area, e.g. `workouts_per_week`.
    var key: String
    /// Normalized contribution 0...100 before weight.
    var value: Double
    var weight: Double
    var recordedAt: Date
    var isSystemTemplate: Bool

    var area: LifeAreaKind {
        get { LifeAreaKind(rawValue: areaRaw) ?? .discipline }
        set { areaRaw = newValue.rawValue }
    }

    init(
        id: UUID = UUID(),
        area: LifeAreaKind,
        key: String,
        value: Double,
        weight: Double = 1,
        recordedAt: Date = .now,
        isSystemTemplate: Bool = false
    ) {
        self.id = id
        self.areaRaw = area.rawValue
        self.key = key
        self.value = value
        self.weight = weight
        self.recordedAt = recordedAt
        self.isSystemTemplate = isSystemTemplate
    }
}
