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

    private func record(_ kind: Phase, daysAgo: Int, completed: Bool = true,
                        seconds: Int = 0, project: String? = nil) -> SessionRecord {
        let day = calendar.date(byAdding: .day, value: -daysAgo, to: today)!
        return SessionRecord(kind: kind, endedAt: day, completed: completed, seconds: seconds, projectName: project)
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

    // MARK: - v2 insights

    @Test func longestStreakFindsBiggestRunNotEndingToday() {
        let records = [
            record(.work, daysAgo: 10), record(.work, daysAgo: 9),
            record(.work, daysAgo: 8), record(.work, daysAgo: 7), // run of 4
            record(.work, daysAgo: 1), record(.work, daysAgo: 0),  // run of 2 (current)
        ]
        #expect(Stats.longestStreak(records, calendar: calendar) == 4)
        #expect(Stats.currentStreak(records, asOf: today, calendar: calendar) == 2)
    }

    @Test func totalFocusMinutesSumsOnlyCompletedWork() {
        let records = [
            record(.work, daysAgo: 0, seconds: 1500),            // 25m
            record(.work, daysAgo: 1, seconds: 1500),            // 25m
            record(.shortBreak, daysAgo: 0, seconds: 300),        // ignored
            record(.work, daysAgo: 2, completed: false, seconds: 1500), // ignored
        ]
        #expect(Stats.totalFocusMinutes(records) == 50)
    }

    @Test func bestDayCountIsBusiestSingleDay() {
        let records = [
            record(.work, daysAgo: 0), record(.work, daysAgo: 0), record(.work, daysAgo: 0),
            record(.work, daysAgo: 1),
        ]
        #expect(Stats.bestDayCount(records, calendar: calendar) == 3)
    }

    @Test func minutesByProjectGroupsAndSortsDescending() {
        let records = [
            record(.work, daysAgo: 0, seconds: 1500, project: "Code"),  // 25
            record(.work, daysAgo: 1, seconds: 1500, project: "Code"),  // 25 → 50
            record(.work, daysAgo: 0, seconds: 1500, project: "Writing"), // 25
            record(.work, daysAgo: 0, seconds: 1500),                    // No Project 25
        ]
        let breakdown = Stats.minutesByProject(records)
        #expect(breakdown.first?.name == "Code")
        #expect(breakdown.first?.minutes == 50)
        #expect(breakdown.contains { $0.name == "No Project" && $0.minutes == 25 })
    }

    @Test func heatmapReturnsRequestedWeeksOfSevenDays() {
        let records = [record(.work, daysAgo: 0), record(.work, daysAgo: 0)]
        let grid = Stats.heatmap(records, weeks: 12, asOf: today, calendar: calendar)
        #expect(grid.count == 12)
        #expect(grid.allSatisfy { $0.count == 7 })
        // Today's cell sits in the last (current) week and reflects 2 sessions.
        #expect(grid.last?.contains { $0.count == 2 } == true)
    }
}
