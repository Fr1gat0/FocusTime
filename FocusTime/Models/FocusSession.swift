import Foundation
import SwiftData

/// A persisted record of one finished phase. Only completed *work* sessions
/// count toward stats and streaks (see `Stats`).
@Model
final class FocusSession {
    // Defaults on every property keep the model CloudKit-compatible (the init
    // still sets them all explicitly).
    var id: UUID = UUID()
    var startedAt: Date = Date()
    var endedAt: Date = Date()
    /// Stored as a raw string because SwiftData models persist primitive types.
    var kindRaw: String = Phase.work.rawValue
    var plannedSeconds: Int = 0
    /// `true` if the phase ran to zero; `false` if it was skipped or reset.
    var completed: Bool = false

    /// Optional project this session was for (v2). Optional + inverse → CloudKit-safe.
    var project: Project?
    /// Optional free-text note about what the session was for.
    var label: String?

    init(
        id: UUID = UUID(),
        startedAt: Date,
        endedAt: Date,
        kind: Phase,
        plannedSeconds: Int,
        completed: Bool
    ) {
        self.id = id
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.kindRaw = kind.rawValue
        self.plannedSeconds = plannedSeconds
        self.completed = completed
    }

    var kind: Phase { Phase(rawValue: kindRaw) ?? .work }

    /// Lightweight, container-free view of this record for pure stats functions.
    var record: SessionRecord {
        SessionRecord(
            kind: kind,
            endedAt: endedAt,
            completed: completed,
            seconds: plannedSeconds,
            projectName: project?.name
        )
    }
}
