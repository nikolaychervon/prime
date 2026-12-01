import Foundation

@MainActor
final class GoalService {
    private let repository: GoalRepository

    init(repository: GoalRepository) {
        self.repository = repository
    }

    func list(includeArchived: Bool = false) throws -> [Goal] {
        try repository.fetchGoals(includeArchived: includeArchived)
    }

    func create(title: String, detail: String, area: LifeAreaKind?, targetDate: Date?) throws -> Goal {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        precondition(!trimmed.isEmpty)
        let goal = Goal(title: trimmed, detail: detail, area: area, targetDate: targetDate)
        try repository.save(goal)
        return goal
    }

    func update(_ goal: Goal, title: String, detail: String, area: LifeAreaKind?, targetDate: Date?) throws {
        goal.title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        goal.detail = detail
        goal.area = area
        goal.targetDate = targetDate
        try repository.save(goal)
    }

    func complete(_ goal: Goal) throws {
        goal.status = .completed
        goal.completedAt = .now
        try repository.save(goal)
    }

    func archive(_ goal: Goal) throws {
        goal.status = .archived
        try repository.save(goal)
    }

    func delete(_ goal: Goal) throws {
        try repository.delete(goal)
    }
}
