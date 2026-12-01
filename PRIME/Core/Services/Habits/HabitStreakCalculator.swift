import Foundation

struct HabitStreakResult: Equatable, Sendable {
    let currentStreak: Int
    let longestStreak: Int
}

/// Pure streak math over completion day-starts (local calendar).
enum HabitStreakCalculator {
    static func calculate(
        completionDayStarts: [Date],
        asOf date: Date = .now,
        calendar: Calendar = .current,
        schedule: HabitSchedule = .daily
    ) -> HabitStreakResult {
        let normalized = Set(completionDayStarts.map { calendar.startOfDay(for: $0) })
        guard !normalized.isEmpty else {
            return HabitStreakResult(currentStreak: 0, longestStreak: 0)
        }

        let today = calendar.startOfDay(for: date)
        let sorted = normalized.sorted()

        let longest = longestContiguous(sorted: sorted, calendar: calendar, schedule: schedule)
        let current = currentContiguous(
            sorted: sorted,
            today: today,
            calendar: calendar,
            schedule: schedule
        )
        return HabitStreakResult(currentStreak: current, longestStreak: longest)
    }

    private static func longestContiguous(
        sorted: [Date],
        calendar: Calendar,
        schedule: HabitSchedule
    ) -> Int {
        guard let first = sorted.first else { return 0 }
        var best = 1
        var run = 1
        var previous = first

        for day in sorted.dropFirst() {
            if isConsecutive(previous: previous, next: day, calendar: calendar, schedule: schedule) {
                run += 1
                best = max(best, run)
            } else if day != previous {
                run = 1
            }
            previous = day
        }
        return best
    }

    private static func currentContiguous(
        sorted: [Date],
        today: Date,
        calendar: Calendar,
        schedule: HabitSchedule
    ) -> Int {
        let effectiveEnd: Date
        if sorted.contains(today) {
            effectiveEnd = today
        } else if let yesterday = calendar.date(byAdding: .day, value: -1, to: today),
                  sorted.contains(calendar.startOfDay(for: yesterday)),
                  isScheduledDay(yesterday, calendar: calendar, schedule: schedule) {
            effectiveEnd = calendar.startOfDay(for: yesterday)
        } else {
            return 0
        }

        var cursor = effectiveEnd
        var streak = 0
        let set = Set(sorted)

        while set.contains(cursor) {
            streak += 1
            guard let previousScheduled = previousScheduledDay(
                before: cursor,
                calendar: calendar,
                schedule: schedule
            ) else { break }
            cursor = previousScheduled
        }
        return streak
    }

    private static func isConsecutive(
        previous: Date,
        next: Date,
        calendar: Calendar,
        schedule: HabitSchedule
    ) -> Bool {
        guard let expected = nextScheduledDay(after: previous, calendar: calendar, schedule: schedule) else {
            return false
        }
        return calendar.isDate(expected, inSameDayAs: next)
    }

    private static func isScheduledDay(
        _ date: Date,
        calendar: Calendar,
        schedule: HabitSchedule
    ) -> Bool {
        switch schedule {
        case .daily:
            return true
        case .weekdays:
            let weekday = calendar.component(.weekday, from: date)
            // Gregorian: 1 = Sunday ... 7 = Saturday
            return weekday != 1 && weekday != 7
        }
    }

    static func nextScheduledDay(
        after date: Date,
        calendar: Calendar = .current,
        schedule: HabitSchedule = .daily
    ) -> Date? {
        var cursor = date
        for _ in 0..<8 {
            guard let next = calendar.date(byAdding: .day, value: 1, to: cursor) else { return nil }
            cursor = calendar.startOfDay(for: next)
            if isScheduledDay(cursor, calendar: calendar, schedule: schedule) {
                return cursor
            }
        }
        return nil
    }

    static func previousScheduledDay(
        before date: Date,
        calendar: Calendar = .current,
        schedule: HabitSchedule = .daily
    ) -> Date? {
        var cursor = date
        for _ in 0..<8 {
            guard let prev = calendar.date(byAdding: .day, value: -1, to: cursor) else { return nil }
            cursor = calendar.startOfDay(for: prev)
            if isScheduledDay(cursor, calendar: calendar, schedule: schedule) {
                return cursor
            }
        }
        return nil
    }
}
