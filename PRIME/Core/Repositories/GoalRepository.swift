import Foundation
import SwiftData

protocol GoalRepository: AnyObject {
    func fetchGoals(includeArchived: Bool) throws -> [Goal]
    func save(_ goal: Goal) throws
    func delete(_ goal: Goal) throws
}

@MainActor
final class SwiftDataGoalRepository: GoalRepository {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func fetchGoals(includeArchived: Bool) throws -> [Goal] {
        if includeArchived {
            return try context.fetch(
                FetchDescriptor<Goal>(sortBy: [SortDescriptor(\.updatedAt, order: .reverse)])
            )
        }
        let archived = GoalStatus.archived.rawValue
        let predicate = #Predicate<Goal> { goal in
            goal.statusRaw != archived
        }
        return try context.fetch(
            FetchDescriptor<Goal>(
                predicate: predicate,
                sortBy: [SortDescriptor(\.updatedAt, order: .reverse)]
            )
        )
    }

    func save(_ goal: Goal) throws {
        goal.updatedAt = .now
        if goal.modelContext == nil {
            context.insert(goal)
        }
        try context.save()
    }

    func delete(_ goal: Goal) throws {
        context.delete(goal)
        try context.save()
    }
}
