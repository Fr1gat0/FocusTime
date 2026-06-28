import Foundation
import SwiftData

/// A project/category a focus session can belong to (v2).
///
/// Follows the CloudKit-compatibility rules (every property optional or with a
/// default, no unique constraints, optional inverse relationship) so iCloud sync
/// in a later phase is a configuration change rather than a model rewrite.
@Model
final class Project {
    var id: UUID = UUID()
    var name: String = ""
    var colorHex: String = ProjectPalette.defaultHex
    var createdAt: Date = Date()

    @Relationship(deleteRule: .nullify, inverse: \FocusSession.project)
    var sessions: [FocusSession] = []

    init(name: String, colorHex: String = ProjectPalette.defaultHex, createdAt: Date = Date()) {
        self.name = name
        self.colorHex = colorHex
        self.createdAt = createdAt
    }

    /// Completed work sessions tagged with this project.
    var completedWorkCount: Int {
        sessions.filter { $0.completed && $0.kind == .work }.count
    }
}
