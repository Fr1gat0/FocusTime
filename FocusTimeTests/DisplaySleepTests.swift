import Testing
@testable import FocusTime

@MainActor
struct DisplaySleepTests {
    /// Counts acquire/release calls so we can assert the coordinator never
    /// double-acquires or double-releases.
    final class MockAssertion: SleepAssertion {
        var acquireCount = 0
        var releaseCount = 0
        func acquire() -> Bool { acquireCount += 1; return true }
        func release() { releaseCount += 1 }
    }

    @Test func acquiresOnceWhenStartingToPrevent() {
        let mock = MockAssertion()
        let coordinator = DisplaySleepCoordinator(assertion: mock)

        coordinator.update(preventing: true)
        coordinator.update(preventing: true) // idempotent

        #expect(mock.acquireCount == 1)
        #expect(coordinator.isPreventing)
    }

    @Test func releasesOnceWhenStopping() {
        let mock = MockAssertion()
        let coordinator = DisplaySleepCoordinator(assertion: mock)

        coordinator.update(preventing: true)
        coordinator.update(preventing: false)
        coordinator.update(preventing: false) // idempotent

        #expect(mock.releaseCount == 1)
        #expect(!coordinator.isPreventing)
    }

    @Test func cyclesAcquireAndRelease() {
        let mock = MockAssertion()
        let coordinator = DisplaySleepCoordinator(assertion: mock)

        coordinator.update(preventing: true)
        coordinator.update(preventing: false)
        coordinator.update(preventing: true)

        #expect(mock.acquireCount == 2)
        #expect(mock.releaseCount == 1)
        #expect(coordinator.isPreventing)
    }

    @Test func neverAcquiresIfStartingUnprevented() {
        let mock = MockAssertion()
        let coordinator = DisplaySleepCoordinator(assertion: mock)

        coordinator.update(preventing: false)

        #expect(mock.acquireCount == 0)
        #expect(mock.releaseCount == 0)
    }
}
