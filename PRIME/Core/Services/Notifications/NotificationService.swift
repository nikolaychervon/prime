import Foundation
import UserNotifications

enum NotificationCategory: String, Sendable {
    case habit = "prime.habit"
    case task = "prime.task"
    case workout = "prime.workout"
    case event = "prime.event"
}

struct NotificationPreferences: Equatable, Sendable {
    var habits: Bool
    var tasks: Bool
    var workouts: Bool
    var events: Bool

    static func from(settings: AppSettings) -> NotificationPreferences {
        NotificationPreferences(
            habits: settings.notifyHabits,
            tasks: settings.notifyTasks,
            workouts: settings.notifyWorkouts,
            events: settings.notifyEvents
        )
    }
}

@MainActor
final class NotificationService: ObservableObject {
    @Published private(set) var authorizationStatus: UNAuthorizationStatus = .notDetermined
    private let center: UNUserNotificationCenter

    init(center: UNUserNotificationCenter = .current()) {
        self.center = center
    }

    func refreshAuthorizationStatus() async {
        let settings = await center.notificationSettings()
        authorizationStatus = settings.authorizationStatus
    }

    @discardableResult
    func requestAuthorization() async throws -> Bool {
        let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
        await refreshAuthorizationStatus()
        return granted
    }

    func scheduleHabitReminder(habitId: UUID, title: String, at date: Date, prefs: NotificationPreferences) async throws {
        guard prefs.habits else { return }
        try await schedule(
            id: "habit-\(habitId.uuidString)",
            title: "Привычка",
            body: title,
            date: date,
            category: .habit
        )
    }

    func scheduleTaskReminder(questId: UUID, title: String, at date: Date, prefs: NotificationPreferences) async throws {
        guard prefs.tasks else { return }
        try await schedule(
            id: "task-\(questId.uuidString)",
            title: "Задание",
            body: title,
            date: date,
            category: .task
        )
    }

    func scheduleWorkoutReminder(title: String, at date: Date, prefs: NotificationPreferences) async throws {
        guard prefs.workouts else { return }
        try await schedule(
            id: "workout-\(date.timeIntervalSince1970)",
            title: "Тренировка",
            body: title,
            date: date,
            category: .workout
        )
    }

    func scheduleEventReminder(eventId: UUID, title: String, at date: Date, prefs: NotificationPreferences) async throws {
        guard prefs.events else { return }
        try await schedule(
            id: "event-\(eventId.uuidString)",
            title: "Событие",
            body: title,
            date: date,
            category: .event
        )
    }

    func cancel(id: String) {
        center.removePendingNotificationRequests(withIdentifiers: [id])
    }

    func cancelAllPrime() async {
        let pending = await center.pendingNotificationRequests()
        let ids = pending.map(\.identifier).filter {
            $0.hasPrefix("habit-") || $0.hasPrefix("task-") || $0.hasPrefix("workout-") || $0.hasPrefix("event-")
        }
        center.removePendingNotificationRequests(withIdentifiers: ids)
    }

    private func schedule(
        id: String,
        title: String,
        body: String,
        date: Date,
        category: NotificationCategory
    ) async throws {
        await refreshAuthorizationStatus()
        guard authorizationStatus == .authorized || authorizationStatus == .provisional else { return }

        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        content.categoryIdentifier = category.rawValue

        let comps = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        try await center.add(request)
    }
}
