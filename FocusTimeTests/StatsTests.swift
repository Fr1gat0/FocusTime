import Testing
import Foundation
@testable import FocusTime

struct StatsTests {
    // Use a fixed UTC calendar and reference date so tests are deterministic.
    private let calendar: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        return c
    }()

    /// 2026-06-24 12:00:00 UTC
    private let today = Date(timeIntervalSince1970: 1_782_734_400)

    private func record(_ kind: Phase, daysAgo: Int, completed: Bool = true) -> SessionRecord {
        let day = calendar.date(byAdding: .day, value: -daysAgo, to: today)!
        return SessionRecord(kind: kind, endedAt: day, completed: completed)
    }

    @Test func countsOnlyCompletedWorkForToday() {
        let records = [
            record(.work, daysAgo: 0),
            record(.work, daysAgo: 0),
            record(.shortBreak, daysAgo: 0),          // not work
            record(.work, daysAgo: 0, completed: false), // not completed
            record(.work, daysAgo: 1),                 // not today
        ]
        #expect(Stats.count(on: today, in: records, calendar: calendar) == 2)
    }

    @Test func streakCountsConsecutiveDaysEndingToday() {
        let records = [
            record(.work, daysAgo: 0),
            record(.work, daysAgo: 1),
            record(.work, daysAgo: 2),
            // gap at day 3
            record(.work, daysAgo: 4),
        ]
        #expect(Stats.currentStreak(records, asOf: today, calendar: calendar) == 3)
    }

    @Test func streakIsZeroWhenTodayHasNoWork() {
        let records = [record(.work, daysAgo: 1), record(.work, daysAgo: 2)]
        #expect(Stats.currentStreak(records, asOf: today, calendar: calendar) == 0)
    }

    @Test func last7DaysReturnsSevenBucketsOldestFirst() {
        let records = [
            record(.work, daysAgo: 0),
            record(.work, daysAgo: 0),
            record(.work, daysAgo: 6),
        ]
        let week = Stats.last7Days(records, asOf: today, calendar: calendar)
        #expect(week.count == 7)
        #expect(week.first?.count == 1)  // 6 days ago
        #expect(week.last?.count == 2)   // today
    }

    @Test func skippedAndBreakSessionsAreIgnored() {
        let records = [
            record(.shortBreak, daysAgo: 0),
            record(.longBreak, daysAgo: 0),
            record(.work, daysAgo: 0, completed: false),
        ]
        #expect(Stats.completedWork(records).isEmpty)
        #expect(Stats.currentStreak(records, asOf: today, calendar: calendar) == 0)
    }
}
