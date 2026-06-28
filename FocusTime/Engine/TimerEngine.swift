import Foundation
import Observation

/// The Pomodoro state machine.
///
/// Accuracy note: instead of decrementing a counter on every tick (which drifts
/// and desyncs when the Mac sleeps), the engine stores an absolute
/// `phaseEndDate` and recomputes `remaining` from the wall clock on each tick.
@MainActor
@Observable
final class TimerEngine {
    private(set) var phase: Phase = .work
    private(set) var isRunning = false
    private(set) var remaining: Int
    /// Number of *work* sessions completed since launch — drives long-break cadence.
    private(set) var completedWorkCount = 0

    /// Fired when a phase finishes naturally (ran to zero). The handler records
    /// history and posts a notification. Not called on manual skip/reset.
    var onSessionCompleted: (@MainActor (_ finished: Phase, _ next: Phase, _ planned: Int, _ start: Date, _ end: Date) -> Void)?

    /// Fired whenever the running state or phase changes. Used to drive
    /// side effects like preventing display sleep during focus.
    var onRunStateChanged: (@MainActor (_ isRunning: Bool, _ phase: Phase) -> Void)?

    private func notifyRunStateChanged() {
        onRunStateChanged?(isRunning, phase)
    }

    private let settings: AppSettings
    private var ticker: Timer?
    private var phaseEndDate: Date?
    private var currentPhaseStart: Date?

    init(settings: AppSettings) {
        self.settings = settings
        self.remaining = settings.duration(for: .work)
    }

    // MARK: - Derived display values

    var totalForCurrentPhase: Int { settings.duration(for: phase) }

    var progress: Double {
        let total = totalForCurrentPhase
        guard total > 0 else { return 0 }
        return min(1, max(0, Double(total - remaining) / Double(total)))
    }

    var timeString: String {
        String(format: "%02d:%02d", remaining / 60, remaining % 60)
    }

    // MARK: - Controls

    func start() {
        guard !isRunning else { return }
        isRunning = true
        if currentPhaseStart == nil { currentPhaseStart = Date() }
        phaseEndDate = Date().addingTimeInterval(TimeInterval(remaining))
        startTicker()
        notifyRunStateChanged()
    }

    func pause() {
        guard isRunning else { return }
        isRunning = false
        ticker?.invalidate()
        ticker = nil
        phaseEndDate = nil
        notifyRunStateChanged()
    }

    func toggle() { isRunning ? pause() : start() }

    /// Stop and reset the current phase back to its full duration.
    func reset() {
        pause()
        currentPhaseStart = nil
        remaining = settings.duration(for: phase)
    }

    /// Skip the current phase without recording it; advance to the next phase.
    func skip() { advance(completed: false) }

    // MARK: - Ticking

    private func startTicker() {
        ticker?.invalidate()
        let timer = Timer(timeInterval: 0.25, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.tick() }
        }
        RunLoop.main.add(timer, forMode: .common)
        ticker = timer
        tick()
    }

    private func tick() {
        guard isRunning, let end = phaseEndDate else { return }
        remaining = max(0, Int(ceil(end.timeIntervalSinceNow)))
        if remaining == 0 { advance(completed: true) }
    }

    // MARK: - Phase transitions

    private func advance(completed: Bool) {
        let finished = phase
        let planned = settings.duration(for: finished)
        let startedAt = currentPhaseStart ?? Date().addingTimeInterval(-TimeInterval(planned))
        let endedAt = Date()

        isRunning = false
        ticker?.invalidate()
        ticker = nil
        phaseEndDate = nil
        currentPhaseStart = nil

        if completed && finished.isWork {
            completedWorkCount += 1
        }

        let next = Self.nextPhase(
            after: finished,
            completedWorkCount: completedWorkCount,
            sessionsPerLongBreak: settings.sessionsPerLongBreak
        )
        phase = next
        remaining = settings.duration(for: next)

        if completed {
            onSessionCompleted?(finished, next, planned, startedAt, endedAt)
        }

        if settings.autoStartNextPhase {
            start() // notifies run-state change itself
        } else {
            notifyRunStateChanged()
        }
    }

    /// Pure transition function — easy to unit test.
    ///
    /// `completedWorkCount` is the running total *including* the work session
    /// that just finished. A long break occurs every `sessionsPerLongBreak`
    /// completed work sessions.
    static func nextPhase(after phase: Phase, completedWorkCount: Int, sessionsPerLongBreak: Int) -> Phase {
        switch phase {
        case .work:
            let cadence = max(1, sessionsPerLongBreak)
            return (completedWorkCount > 0 && completedWorkCount % cadence == 0) ? .longBreak : .shortBreak
        case .shortBreak, .longBreak:
            return .work
        }
    }
}
