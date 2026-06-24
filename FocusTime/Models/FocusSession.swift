import Foundation
import SwiftData

/// A persisted record of one finished phase. Only completed *work* sessions
/// count toward stats and streaks (see `Stats`).
@Model
final class FocusSession {
    var id: UUID
    var startedAt: Date
    var endedAt: Date
    /// Stored as a raw string because SwiftData models persist primitive types.
    var kindRaw: String
    var plannedSeconds: Int
    /// `true` if the phase ran to zero; `false` if it was skipped or reset.
    var completed: Bool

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
        SessionRecord(kind: kind, endedAt: endedAt, completed: completed)
    }
}
