import Foundation

/// Container-free snapshot of a session, used by the pure stats functions so
/// they can be unit-tested without a SwiftData container. New fields default so
/// the synthesized memberwise initializer stays backward compatible.
struct SessionRecord: Equatable, Sendable {
    let kind: Phase
    let endedAt: Date
    let completed: Bool
    var seconds: Int = 0
    var projectName: String? = nil
}

/// One day's completed-work count, for charting.
struct DayCount: Identifiable, Equatable, Sendable {
    var id: Date { date }
    let date: Date
    let count: Int
}

/// Total focus minutes grouped by project, for the breakdown chart.
struct ProjectMinutes: Identifiable, Equatable, Sendable {
    var id: String { name }
    let name: String
    let minutes: Int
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

    /// Longest run of consecutive days that each had at least one completed work session.
    static func longestStreak(_ records: [SessionRecord], calendar: Calendar = .current) -> Int {
        let days = Set(completedWork(records).map { calendar.startOfDay(for: $0.endedAt) }).sorted()
        guard !days.isEmpty else { return 0 }
        var longest = 1
        var current = 1
        for i in 1..<days.count {
            if calendar.date(byAdding: .day, value: 1, to: days[i - 1]) == days[i] {
                current += 1
            } else {
                current = 1
            }
            longest = max(longest, current)
        }
        return longest
    }

    /// Total focus minutes across all completed work sessions.
    static func totalFocusMinutes(_ records: [SessionRecord]) -> Int {
        completedWork(records).reduce(0) { $0 + $1.seconds } / 60
    }

    /// The highest number of completed work sessions in any single day.
    static func bestDayCount(_ records: [SessionRecord], calendar: Calendar = .current) -> Int {
        Dictionary(grouping: completedWork(records)) { calendar.startOfDay(for: $0.endedAt) }
            .values.map(\.count).max() ?? 0
    }

    /// Focus minutes grouped by project (nil project → "No Project"), highest first.
    static func minutesByProject(_ records: [SessionRecord]) -> [ProjectMinutes] {
        Dictionary(grouping: completedWork(records)) { $0.projectName ?? "No Project" }
            .map { ProjectMinutes(name: $0.key, minutes: $0.value.reduce(0) { $0 + $1.seconds } / 60) }
            .sorted { $0.minutes > $1.minutes }
    }

    /// A GitHub-style contribution grid: `weeks` columns (oldest first), each a
    /// 7-day column aligned to the calendar's week start.
    static func heatmap(_ records: [SessionRecord], weeks: Int, asOf today: Date, calendar: Calendar = .current) -> [[DayCount]] {
        let startOfToday = calendar.startOfDay(for: today)
        guard let thisWeekStart = calendar.dateInterval(of: .weekOfYear, for: startOfToday)?.start else { return [] }
        return stride(from: weeks - 1, through: 0, by: -1).compactMap { weekOffset -> [DayCount]? in
            guard let weekStart = calendar.date(byAdding: .weekOfYear, value: -weekOffset, to: thisWeekStart) else { return nil }
            return (0..<7).compactMap { dayOffset in
                guard let day = calendar.date(byAdding: .day, value: dayOffset, to: weekStart) else { return nil }
                return DayCount(date: day, count: count(on: day, in: records, calendar: calendar))
            }
        }
    }
}
