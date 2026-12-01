import Foundation
import SwiftData

/// Immutable award record. Unique `sourceKey` enforces anti-double-award.
@Model
final class XPAwardLedgerEntry {
    @Attribute(.unique) var id: UUID
    /// Stable idempotency key, e.g. `quest:<uuid>:complete` or `habit:<uuid>:2026-12-01`.
    @Attribute(.unique) var sourceKey: String
    var amount: Int
    var reason: String
    var awardedAt: Date

    init(
        id: UUID = UUID(),
        sourceKey: String,
        amount: Int,
        reason: String,
        awardedAt: Date = .now
    ) {
        self.id = id
        self.sourceKey = sourceKey
        self.amount = amount
        self.reason = reason
        self.awardedAt = awardedAt
    }
}
