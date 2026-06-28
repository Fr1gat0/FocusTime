import Foundation
import Observation

/// Holds what the *next* completed work session should be tagged with — the
/// active project and an optional free-text label. Shared between `TimerView`
/// (where the user picks them) and the recording closure in `FocusTimeApp`
/// (which reads them at completion time).
@MainActor
@Observable
final class SessionContext {
    var selectedProject: Project?
    var label: String = ""
}
