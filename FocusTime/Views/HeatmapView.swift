import SwiftUI

/// A GitHub-style contribution grid: one column per week, one cell per day,
/// shaded by how many focus sessions were completed that day.
struct HeatmapView: View {
    let weeks: [[DayCount]]
    private let cell: CGFloat = 13
    private let spacing: CGFloat = 3

    /// Busiest day in the range, used to scale the color intensity.
    private var maxCount: Int {
        weeks.flatMap { $0 }.map(\.count).max() ?? 0
    }

    var body: some View {
        HStack(alignment: .top, spacing: spacing) {
            ForEach(Array(weeks.enumerated()), id: \.offset) { _, week in
                VStack(spacing: spacing) {
                    ForEach(week) { day in
                        RoundedRectangle(cornerRadius: 3)
                            .fill(color(for: day.count))
                            .frame(width: cell, height: cell)
                            .help("\(day.count) on \(day.date.formatted(date: .abbreviated, time: .omitted))")
                    }
                }
            }
        }
        .accessibilityLabel("Focus activity over the last \(weeks.count) weeks")
    }

    private func color(for count: Int) -> Color {
        guard count > 0 else { return Color.secondary.opacity(0.15) }
        guard maxCount > 0 else { return .accentColor }
        // Four intensity buckets from ~0.35 → 1.0 opacity.
        let ratio = Double(count) / Double(maxCount)
        let level = min(4, Int(ceil(ratio * 4)))
        return Color.accentColor.opacity(0.25 + 0.1875 * Double(level))
    }
}

#Preview {
    HeatmapView(weeks: (0..<8).map { w in
        (0..<7).map { d in
            DayCount(date: .now.addingTimeInterval(Double(w * 7 + d) * 86_400), count: (w + d) % 5)
        }
    })
    .padding()
}
