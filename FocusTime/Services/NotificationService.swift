import Foundation
import UserNotifications
import AppKit

/// Thin wrapper around `UNUserNotificationCenter` for phase-transition alerts,
/// plus an optional system chime.
@MainActor
final class NotificationService {
    static let shared = NotificationService()
    private init() {}

    func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    /// Post a notification announcing the phase that just finished and what's next.
    func notify(finished: Phase, next: Phase, playSound: Bool) {
        let content = UNMutableNotificationContent()
        switch finished {
        case .work:
            content.title = "Focus session complete 🎉"
            content.body = next == .longBreak
                ? "Great work! Time for a long break."
                : "Nice work! Take a short break."
        case .shortBreak, .longBreak:
            content.title = "Break's over"
            content.body = "Time to focus."
        }
        if playSound { content.sound = .default }

        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil // deliver immediately
        )
        UNUserNotificationCenter.current().add(request)

        if playSound { NSSound(named: "Glass")?.play() }
    }
}
