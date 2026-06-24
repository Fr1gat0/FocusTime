import Foundation

/// The three phases of a Pomodoro cycle.
enum Phase: String, CaseIterable, Identifiable, Sendable {
    case work
    case shortBreak
    case longBreak

    var id: String { rawValue }

    var title: String {
        switch self {
        case .work: "Focus"
        case .shortBreak: "Short Break"
        case .longBreak: "Long Break"
        }
    }

    /// SF Symbol used to represent the phase in the UI and menu bar.
    var symbol: String {
        switch self {
        case .work: "brain.head.profile"
        case .shortBreak: "cup.and.saucer"
        case .longBreak: "figure.walk"
        }
    }

    var isWork: Bool { self == .work }
}
