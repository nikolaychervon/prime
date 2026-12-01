import Foundation
import SwiftData

protocol ProfileRepository: AnyObject {
    func fetchProfile() throws -> UserProfile?
    func saveProfile(_ profile: UserProfile) throws
}

@MainActor
final class SwiftDataProfileRepository: ProfileRepository {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func fetchProfile() throws -> UserProfile? {
        var descriptor = FetchDescriptor<UserProfile>(
            sortBy: [SortDescriptor(\.createdAt, order: .forward)]
        )
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first
    }

    func saveProfile(_ profile: UserProfile) throws {
        if profile.modelContext == nil {
            context.insert(profile)
        }
        try context.save()
    }
}
