import Testing
import Foundation
@testable import FocusTime

@MainActor
struct TimerEngineTests {

    // MARK: - Pure transition function

    @Test func workGoesToShortBreakBeforeCadence() {
        #expect(TimerEngine.nextPhase(after: .work, completedWorkCount: 1, sessionsPerLongBreak: 4) == .shortBreak)
        #expect(TimerEngine.nextPhase(after: .work, completedWorkCount: 2, sessionsPerLongBreak: 4) == .shortBreak)
        #expect(TimerEngine.nextPhase(after: .work, completedWorkCount: 3, sessionsPerLongBreak: 4) == .shortBreak)
    }

    @Test func workGoesToLongBreakOnCadence() {
        #expect(TimerEngine.nextPhase(after: .work, completedWorkCount: 4, sessionsPerLongBreak: 4) == .longBreak)
        #expect(TimerEngine.nextPhase(after: .work, completedWorkCount: 8, sessionsPerLongBreak: 4) == .longBreak)
    }

    @Test func breaksGoBackToWork() {
        #expect(TimerEngine.nextPhase(after: .shortBreak, completedWorkCount: 2, sessionsPerLongBreak: 4) == .work)
        #expect(TimerEngine.nextPhase(after: .longBreak, completedWorkCount: 4, sessionsPerLongBreak: 4) == .work)
    }

    // MARK: - Engine behavior

    private func makeEngine() -> TimerEngine {
        let defaults = UserDefaults(suiteName: "test-\(UUID().uuidString)")!
        return TimerEngine(settings: AppSettings(defaults: defaults))
    }

    @Test func startsPausedAtFullWorkDuration() {
        let engine = makeEngine()
        #expect(engine.phase == .work)
        #expect(engine.isRunning == false)
        #expect(engine.remaining == 25 * 60)
    }

    @Test func startAndPauseToggleRunningState() {
        let engine = makeEngine()
        engine.start()
        #expect(engine.isRunning == true)
        engine.pause()
        #expect(engine.isRunning == false)
    }

    @Test func resetRestoresFullDurationAndStops() {
        let engine = makeEngine()
        engine.start()
        engine.reset()
        #expect(engine.isRunning == false)
        #expect(engine.remaining == 25 * 60)
    }

    @Test func skipAdvancesToBreakWithoutCountingWork() {
        let engine = makeEngine()
        #expect(engine.phase == .work)
        engine.skip()
        // Skipping a work phase does not count it, so cadence math keeps it short.
        #expect(engine.phase == .shortBreak)
        #expect(engine.completedWorkCount == 0)
    }

    @Test func timeStringFormatsAsMinutesSeconds() {
        let engine = makeEngine()
        #expect(engine.timeString == "25:00")
    }
}
