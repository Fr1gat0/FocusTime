import SwiftUI
import SwiftData
import Charts

/// Insights derived from persisted `FocusSession` records: today's progress
/// toward the daily goal, records, a 7-day chart, a contribution heatmap, and a
/// per-project breakdown. Optionally filtered to one project.
struct StatsView: View {
    @Environment(AppSettings.self) private var settings
    @Query(sort: \FocusSession.endedAt, order: .reverse) private var sessions: [FocusSession]
    @Query(sort: \Project.name) private var projects: [Project]
    @State private var filter: Project?

    var body: some View {
        let filtered = filter.map { f in sessions.filter { $0.project?.id == f.id } } ?? sessions
        let records = filtered.map(\.record)
        let now = Date()
        let today = Stats.count(on: now, in: records)
        let hasData = !Stats.completedWork(records).isEmpty

        ScrollView {
            VStack(spacing: 24) {
                if !projects.isEmpty {
                    Picker("Project", selection: $filter) {
                        Text("All Projects").tag(Project?.none)
                        ForEach(projects) { project in
                            Text(project.name).tag(Project?.some(project))
                        }
                    }
                    .pickerStyle(.menu)
                    .labelsHidden()
                }

                if hasData {
                    goalRing(today: today)
                    recordsRow(records: records, now: now)
                    last7DaysChart(records: records, now: now)
                    heatmapSection(records: records, now: now)
                    projectBreakdown(records: records)
                } else {
                    emptyState
                }
            }
            .padding(24)
        }
    }

    // MARK: - Sections

    private func goalRing(today: Int) -> some View {
        let goal = max(1, settings.dailyGoal)
        let progress = min(1, Double(today) / Double(goal))
        return VStack(spacing: 10) {
            ZStack {
                Circle().stroke(.quaternary, lineWidth: 12)
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(.green, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                VStack(spacing: 2) {
                    Text("\(today)/\(goal)")
                        .font(.system(.title, design: .rounded).weight(.bold))
                        .monospacedDigit()
                    Text("today").font(.caption).foregroundStyle(.secondary)
                }
            }
            .frame(width: 130, height: 130)
            if today >= goal {
                Label("Daily goal reached!", systemImage: "checkmark.seal.fill")
                    .font(.callout.weight(.medium))
                    .foregroundStyle(.green)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(today) of \(goal) sessions today")
    }

    private func recordsRow(records: [SessionRecord], now: Date) -> some View {
        HStack(spacing: 16) {
            statCard(title: "Streak", value: "\(Stats.currentStreak(records, asOf: now))d",
                     systemImage: "flame.fill", tint: .orange)
            statCard(title: "Best Streak", value: "\(Stats.longestStreak(records))d",
                     systemImage: "trophy.fill", tint: .yellow)
            statCard(title: "Focus Time", value: focusTime(Stats.totalFocusMinutes(records)),
                     systemImage: "clock.fill", tint: .accentColor)
        }
    }

    private func last7DaysChart(records: [SessionRecord], now: Date) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Last 7 Days").font(.headline)
            Chart(Stats.last7Days(records, asOf: now)) { day in
                BarMark(
                    x: .value("Day", day.date, unit: .day),
                    y: .value("Sessions", day.count)
                )
                .foregroundStyle(Color.accentColor.gradient)
                .cornerRadius(4)
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .day)) { _ in
                    AxisValueLabel(format: .dateTime.weekday(.narrow))
                }
            }
            .chartYAxis { AxisMarks(position: .leading) }
            .frame(height: 160)
        }
    }

    private func heatmapSection(records: [SessionRecord], now: Date) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Activity").font(.headline)
            ScrollView(.horizontal, showsIndicators: false) {
                HeatmapView(weeks: Stats.heatmap(records, weeks: 12, asOf: now))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private func projectBreakdown(records: [SessionRecord]) -> some View {
        let breakdown = Stats.minutesByProject(records).filter { $0.minutes > 0 }
        if breakdown.count > 1 {
            VStack(alignment: .leading, spacing: 8) {
                Text("By Project").font(.headline)
                Chart(breakdown) { item in
                    BarMark(
                        x: .value("Minutes", item.minutes),
                        y: .value("Project", item.name)
                    )
                    .foregroundStyle(Color.accentColor.gradient)
                    .cornerRadius(4)
                }
                .chartXAxis { AxisMarks(position: .bottom) }
                .frame(height: CGFloat(breakdown.count) * 34 + 20)
            }
        }
    }

    // MARK: - Helpers

    private func focusTime(_ minutes: Int) -> String {
        minutes >= 60 ? "\(minutes / 60)h \(minutes % 60)m" : "\(minutes)m"
    }

    private func statCard(title: String, value: String, systemImage: String, tint: Color) -> some View {
        VStack(spacing: 6) {
            Image(systemName: systemImage)
                .font(.title2)
                .foregroundStyle(tint)
            Text(value)
                .font(.system(.title2, design: .rounded).weight(.bold))
                .monospacedDigit()
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(.quaternary.opacity(0.4), in: RoundedRectangle(cornerRadius: 12))
    }

    private var emptyState: some View {
        ContentUnavailableView(
            "No sessions yet",
            systemImage: "chart.bar",
            description: Text("Complete a focus session and it'll show up here.")
        )
        .frame(height: 220)
    }
}

#Preview {
    StatsView()
        .environment(AppSettings(defaults: UserDefaults(suiteName: "preview")!))
        .modelContainer(for: [FocusSession.self, Project.self], inMemory: true)
}
