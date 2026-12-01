import Foundation

@MainActor
final class CalendarService {
    private let repository: CalendarEventRepository
    private let calendar: Calendar

    init(repository: CalendarEventRepository, calendar: Calendar = .current) {
        self.repository = repository
        self.calendar = calendar
    }

    func events(on day: Date) throws -> [CalendarEvent] {
        let start = calendar.startOfDay(for: day)
        guard let end = calendar.date(byAdding: .day, value: 1, to: start) else { return [] }
        return try repository.fetchEvents(from: start, to: end)
    }

    func events(inMonthContaining date: Date) throws -> [CalendarEvent] {
        let comps = calendar.dateComponents([.year, .month], from: date)
        guard let start = calendar.date(from: comps),
              let end = calendar.date(byAdding: .month, value: 1, to: start) else {
            return []
        }
        return try repository.fetchEvents(from: start, to: end)
    }

    func create(
        title: String,
        detail: String,
        kind: CalendarEventKind,
        startsAt: Date,
        endsAt: Date?,
        isAllDay: Bool,
        relatedEntityId: UUID? = nil
    ) throws -> CalendarEvent {
        let event = CalendarEvent(
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            detail: detail,
            kind: kind,
            startsAt: startsAt,
            endsAt: endsAt,
            isAllDay: isAllDay,
            relatedEntityId: relatedEntityId
        )
        try repository.save(event)
        return event
    }

    func delete(_ event: CalendarEvent) throws {
        try repository.delete(event)
    }
}
