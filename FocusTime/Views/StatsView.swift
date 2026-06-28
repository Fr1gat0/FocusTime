import SwiftUI
import SwiftData
import Charts

/// Shows today's completed focus sessions, the current daily streak, and a
/// 7-day bar chart — all derived from persisted `FocusSession` records.
struct StatsView: View {
    @Query(sort: \FocusSession.endedAt, order: .reverse) private var sessions: [FocusSession]
    @Query(sort: \Project.name) private var projects: [Project]
    @State private var filter: Project?

    var body: some View {
        let filtered = filter.map { f in sessions.filter { $0.project?.id == f.id } } ?? sessions
        let records = filtered.map(\.record)
        let now = Date()
        let today = Stats.count(on: now, in: records)
        let streak = Stats.currentStreak(records, asOf: now)
        let week = Stats.last7Days(records, asOf: now)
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

                HStack(spacing: 16) {
                    statCard(title: "Today", value: "\(today)", systemImage: "checkmark.circle.fill", tint: .accentColor)
                    statCard(title: "Streak", value: "\(streak)d", systemImage: "flame.fill", tint: .orange)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Last 7 Days").font(.headline)

                    if hasData {
                        Chart(week) { day in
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
                        .frame(height: 180)
                    } else {
                        emptyState
                    }
                }
            }
            .padding(24)
        }
    }

    private func statCard(title: String, value: String, systemImage: String, tint: Color) -> some View {
        VStack(spacing: 6) {
            Image(systemName: systemImage)
                .font(.title2)
                .foregroundStyle(tint)
            Text(value)
                .font(.system(.title, design: .rounded).weight(.bold))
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
        .frame(height: 180)
    }
}

#Preview {
    StatsView()
        .modelContainer(for: [FocusSession.self, Project.self], inMemory: true)
}
