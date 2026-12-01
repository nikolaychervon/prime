import Foundation
import SwiftData

protocol CalendarEventRepository: AnyObject {
    func fetchEvents(from start: Date, to end: Date) throws -> [CalendarEvent]
    func save(_ event: CalendarEvent) throws
    func delete(_ event: CalendarEvent) throws
}

@MainActor
final class SwiftDataCalendarEventRepository: CalendarEventRepository {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func fetchEvents(from start: Date, to end: Date) throws -> [CalendarEvent] {
        let predicate = #Predicate<CalendarEvent> { event in
            event.startsAt >= start && event.startsAt < end
        }
        return try context.fetch(
            FetchDescriptor<CalendarEvent>(
                predicate: predicate,
                sortBy: [SortDescriptor(\.startsAt, order: .forward)]
            )
        )
    }

    func save(_ event: CalendarEvent) throws {
        if event.modelContext == nil {
            context.insert(event)
        }
        try context.save()
    }

    func delete(_ event: CalendarEvent) throws {
        context.delete(event)
        try context.save()
    }
}
