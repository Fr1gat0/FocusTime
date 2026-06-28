import Foundation
import Observation

/// User-configurable preferences, backed by `UserDefaults`.
///
/// Durations are stored in minutes (what the UI edits) and exposed in seconds
/// to the timer engine. Lightweight key-value preferences live here; queryable
/// session history lives in SwiftData (`FocusSession`).
@MainActor
@Observable
final class AppSettings {
    var workMinutes: Int { didSet { defaults.set(workMinutes, forKey: Keys.workMinutes) } }
    var shortBreakMinutes: Int { didSet { defaults.set(shortBreakMinutes, forKey: Keys.shortBreakMinutes) } }
    var longBreakMinutes: Int { didSet { defaults.set(longBreakMinutes, forKey: Keys.longBreakMinutes) } }
    var sessionsPerLongBreak: Int { didSet { defaults.set(sessionsPerLongBreak, forKey: Keys.sessionsPerLongBreak) } }
    var autoStartNextPhase: Bool { didSet { defaults.set(autoStartNextPhase, forKey: Keys.autoStart) } }
    var playSound: Bool { didSet { defaults.set(playSound, forKey: Keys.playSound) } }
    var dailyGoal: Int { didSet { defaults.set(dailyGoal, forKey: Keys.dailyGoal) } }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        defaults.register(defaults: [
            Keys.workMinutes: 25,
            Keys.shortBreakMinutes: 5,
            Keys.longBreakMinutes: 15,
            Keys.sessionsPerLongBreak: 4,
            Keys.autoStart: true,
            Keys.playSound: true,
            Keys.dailyGoal: 8,
        ])
        // Property observers don't fire for assignments inside init, so these
        // reads won't write back to defaults.
        workMinutes = defaults.integer(forKey: Keys.workMinutes)
        shortBreakMinutes = defaults.integer(forKey: Keys.shortBreakMinutes)
        longBreakMinutes = defaults.integer(forKey: Keys.longBreakMinutes)
        sessionsPerLongBreak = defaults.integer(forKey: Keys.sessionsPerLongBreak)
        autoStartNextPhase = defaults.bool(forKey: Keys.autoStart)
        playSound = defaults.bool(forKey: Keys.playSound)
        dailyGoal = defaults.integer(forKey: Keys.dailyGoal)
    }

    /// Duration of a phase in seconds, clamped to at least 1 minute.
    func duration(for phase: Phase) -> Int {
        switch phase {
        case .work: max(1, workMinutes) * 60
        case .shortBreak: max(1, shortBreakMinutes) * 60
        case .longBreak: max(1, longBreakMinutes) * 60
        }
    }

    private enum Keys {
        static let workMinutes = "workMinutes"
        static let shortBreakMinutes = "shortBreakMinutes"
        static let longBreakMinutes = "longBreakMinutes"
        static let sessionsPerLongBreak = "sessionsPerLongBreak"
        static let autoStart = "autoStartNextPhase"
        static let playSound = "playSound"
        static let dailyGoal = "dailyGoal"
    }
}
