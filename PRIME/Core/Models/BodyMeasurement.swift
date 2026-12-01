import Foundation
import SwiftData

@Model
final class BodyMeasurement {
    @Attribute(.unique) var id: UUID
    var recordedAt: Date
    var weightKg: Double?
    var bodyFatPercent: Double?
    var chestCm: Double?
    var waistCm: Double?
    var hipsCm: Double?
    var notes: String

    init(
        id: UUID = UUID(),
        recordedAt: Date = .now,
        weightKg: Double? = nil,
        bodyFatPercent: Double? = nil,
        chestCm: Double? = nil,
        waistCm: Double? = nil,
        hipsCm: Double? = nil,
        notes: String = ""
    ) {
        self.id = id
        self.recordedAt = recordedAt
        self.weightKg = weightKg
        self.bodyFatPercent = bodyFatPercent
        self.chestCm = chestCm
        self.waistCm = waistCm
        self.hipsCm = hipsCm
        self.notes = notes
    }
}
