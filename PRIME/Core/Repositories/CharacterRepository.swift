import Foundation
import SwiftData

protocol CharacterRepository: AnyObject {
    func fetchCharacter() throws -> CharacterProgress?
    func saveCharacter(_ character: CharacterProgress) throws
}

@MainActor
final class SwiftDataCharacterRepository: CharacterRepository {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func fetchCharacter() throws -> CharacterProgress? {
        var descriptor = FetchDescriptor<CharacterProgress>(
            sortBy: [SortDescriptor(\.updatedAt, order: .forward)]
        )
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first
    }

    func saveCharacter(_ character: CharacterProgress) throws {
        character.updatedAt = .now
        if character.modelContext == nil {
            context.insert(character)
        }
        try context.save()
    }
}
