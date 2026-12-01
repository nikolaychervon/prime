import Foundation
import SwiftData

protocol HabitRepository: AnyObject {
    func fetchHabits(includeArchived: Bool) throws -> [Habit]
    func save(_ habit: Habit) throws
    func delete(_ habit: Habit) throws
    func fetchCompletions(habitId: UUID) throws -> [HabitCompletion]
    func fetchCompletion(habitId: UUID, dayStart: Date) throws -> HabitCompletion?
    func saveCompletion(_ completion: HabitCompletion) throws
}

@MainActor
final class SwiftDataHabitRepository: HabitRepository {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func fetchHabits(includeArchived: Bool) throws -> [Habit] {
        if includeArchived {
            return try context.fetch(
                FetchDescriptor<Habit>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)])
            )
        }
        let predicate = #Predicate<Habit> { habit in
            habit.isArchived == false
        }
        return try context.fetch(
            FetchDescriptor<Habit>(
                predicate: predicate,
                sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
            )
        )
    }

    func save(_ habit: Habit) throws {
        habit.updatedAt = .now
        if habit.modelContext == nil {
            context.insert(habit)
        }
        try context.save()
    }

    func delete(_ habit: Habit) throws {
        context.delete(habit)
        try context.save()
    }

    func fetchCompletions(habitId: UUID) throws -> [HabitCompletion] {
        let id = habitId
        let predicate = #Predicate<HabitCompletion> { row in
            row.habitId == id
        }
        return try context.fetch(
            FetchDescriptor<HabitCompletion>(
                predicate: predicate,
                sortBy: [SortDescriptor(\.dayStart, order: .reverse)]
            )
        )
    }

    func fetchCompletion(habitId: UUID, dayStart: Date) throws -> HabitCompletion? {
        let id = habitId
        let day = dayStart
        let predicate = #Predicate<HabitCompletion> { row in
            row.habitId == id && row.dayStart == day
        }
        var descriptor = FetchDescriptor<HabitCompletion>(predicate: predicate)
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first
    }

    func saveCompletion(_ completion: HabitCompletion) throws {
        if completion.modelContext == nil {
            context.insert(completion)
        }
        try context.save()
    }
}
