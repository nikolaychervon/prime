import Foundation
import SwiftData

protocol QuestRepository: AnyObject {
    func fetchQuests() throws -> [Quest]
    func save(_ quest: Quest) throws
    func delete(_ quest: Quest) throws
    func completedCount() throws -> Int
}

@MainActor
final class SwiftDataQuestRepository: QuestRepository {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func fetchQuests() throws -> [Quest] {
        try context.fetch(
            FetchDescriptor<Quest>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)])
        )
    }

    func save(_ quest: Quest) throws {
        if quest.modelContext == nil {
            context.insert(quest)
        }
        try context.save()
    }

    func delete(_ quest: Quest) throws {
        context.delete(quest)
        try context.save()
    }

    func completedCount() throws -> Int {
        let completed = QuestStatus.completed.rawValue
        let predicate = #Predicate<Quest> { quest in
            quest.statusRaw == completed
        }
        return try context.fetch(FetchDescriptor<Quest>(predicate: predicate)).count
    }
}
