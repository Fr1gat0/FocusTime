#if DEBUG
import Foundation
import SwiftData

/// Seeds realistic sample data for screenshots/demos. Debug-only and used with
/// an in-memory store (see `FocusTimeApp`), so it never ships and never touches
/// real user data. Enable by launching with the `FT_SEED` environment variable.
enum DebugSeed {
    @MainActor
    static func seed(_ context: ModelContext) {
        let projects = [("Deep Work", "4AB0E8"), ("Writing", "E8954A"), ("Study", "6A6CE8")]
            .map { Project(name: $0.0, colorHex: $0.1) }
        projects.forEach { context.insert($0) }

        let calendar = Calendar.current
        let now = Date()
        // Sessions per day over the last 5 weeks (today first) for a lively heatmap.
        let perDay = [5, 6, 3, 0, 5, 8, 2, 7, 4, 0, 6, 5, 3, 9, 4, 2, 0, 6, 7, 5,
                      3, 4, 8, 6, 0, 5, 7, 4, 3, 6, 5, 8, 4, 6, 7]
        for (offset, count) in perDay.enumerated() {
            guard let day = calendar.date(byAdding: .day, value: -offset, to: now) else { continue }
            for i in 0..<count {
                let session = FocusSession(
                    startedAt: day, endedAt: day, kind: .work,
                    plannedSeconds: 1500, completed: true
                )
                session.project = projects[(offset + i) % projects.count]
                context.insert(session)
            }
        }
        try? context.save()
    }
}
#endif
