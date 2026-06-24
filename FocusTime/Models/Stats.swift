import Foundation

/// Container-free snapshot of a session, used by the pure stats functions so
/// they can be unit-tested without a SwiftData container.
struct SessionRecord: Equatable, Sendable {
    let kind: Phase
    let endedAt: Date
    let completed: Bool
}

/// One day's completed-work count, for charting.
struct DayCount: Identifiable, Equatable, Sendable {
    var id: Date { date }
    let date: Date
    let count: Int
}

/// Pure aggregation functions over session records. No UI, no persistence —
/// just data in, numbers out, so they're trivial to test.
enum Stats {
    static func completedWork(_ records: [SessionRecord]) -> [SessionRecord] {
        records.filter { $0.completed && $0.kind == .work }
    }

    /// Number of completed work sessions on the given day.
    static func count(on day: Date, in records: [SessionRecord], calendar: Calendar = .current) -> Int {
        completedWork(records).filter { calendar.isDate($0.endedAt, inSameDayAs: day) }.count
    }

    /// Consecutive days (ending today) with at least one completed work session.
    /// If today has none, the streak is 0.
    static func currentStreak(_ records: [SessionRecord], asOf today: Date, calendar: Calendar = .current) -> Int {
        let workDays = Set(completedWork(records).map { calendar.startOfDay(for: $0.endedAt) })
        var streak = 0
        var day = calendar.startOfDay(for: today)
        while workDays.contains(day) {
            streak += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: day) else { break }
            day = previous
        }
        return streak
    }

    /// Completed-work counts for the last 7 days, oldest first (today last).
    static func last7Days(_ records: [SessionRecord], asOf today: Date, calendar: Calendar = .current) -> [DayCount] {
        let start = calendar.startOfDay(for: today)
        return (0..<7).reversed().compactMap { offset in
            guard let day = calendar.date(byAdding: .day, value: -offset, to: start) else { return nil }
            return DayCount(date: day, count: count(on: day, in: records, calendar: calendar))
        }
    }
}
