import Foundation
import SwiftData

@Model
final class StudyNote {
    @Attribute(.unique) var id: UUID
    var learningItemId: UUID?
    var title: String
    var body: String
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        learningItemId: UUID? = nil,
        title: String,
        body: String,
        createdAt: Date = .now,
        updatedAt: Date = .now
    ) {
        self.id = id
        self.learningItemId = learningItemId
        self.title = title
        self.body = body
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}
