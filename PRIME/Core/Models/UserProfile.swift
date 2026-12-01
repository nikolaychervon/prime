import Foundation
import SwiftData

@Model
final class UserProfile {
    @Attribute(.unique) var id: UUID
    var displayName: String
    var createdAt: Date
    var onboardingCompleted: Bool
    var sloganAcknowledged: Bool

    init(
        id: UUID = UUID(),
        displayName: String = "",
        createdAt: Date = .now,
        onboardingCompleted: Bool = false,
        sloganAcknowledged: Bool = false
    ) {
        self.id = id
        self.displayName = displayName
        self.createdAt = createdAt
        self.onboardingCompleted = onboardingCompleted
        self.sloganAcknowledged = sloganAcknowledged
    }
}
