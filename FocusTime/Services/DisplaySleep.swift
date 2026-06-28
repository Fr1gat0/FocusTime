import Foundation
import IOKit.pwr_mgt

/// Abstracts the power-assertion calls so the coordinator's state logic can be
/// unit-tested without touching IOKit.
@MainActor
protocol SleepAssertion {
    func acquire() -> Bool
    func release()
}

/// Coordinates a single "prevent display sleep" assertion, guarding against
/// double-acquire and double-release (which would leak or over-release).
@MainActor
final class DisplaySleepCoordinator {
    private let assertion: SleepAssertion
    private(set) var isPreventing = false

    init(assertion: SleepAssertion = IOKitSleepAssertion()) {
        self.assertion = assertion
    }

    /// Acquire the assertion when `preventing` becomes true, release it when it
    /// becomes false. Idempotent.
    func update(preventing: Bool) {
        if preventing, !isPreventing {
            if assertion.acquire() { isPreventing = true }
        } else if !preventing, isPreventing {
            assertion.release()
            isPreventing = false
        }
    }
}

/// Real IOKit-backed assertion that prevents idle display sleep.
@MainActor
final class IOKitSleepAssertion: SleepAssertion {
    private var assertionID: IOPMAssertionID = 0

    func acquire() -> Bool {
        var id: IOPMAssertionID = 0
        let result = IOPMAssertionCreateWithName(
            kIOPMAssertionTypePreventUserIdleDisplaySleep as CFString,
            IOPMAssertionLevel(kIOPMAssertionLevelOn),
            "FocusTime focus session" as CFString,
            &id
        )
        guard result == kIOReturnSuccess else { return false }
        assertionID = id
        return true
    }

    func release() {
        guard assertionID != 0 else { return }
        IOPMAssertionRelease(assertionID)
        assertionID = 0
    }
}
