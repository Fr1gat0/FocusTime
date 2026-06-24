import SwiftUI
import SwiftData

@main
struct FocusTimeApp: App {
    @State private var settings: AppSettings
    @State private var engine: TimerEngine
    private let container: ModelContainer

    init() {
        let settings = AppSettings()
        let engine = TimerEngine(settings: settings)

        let container: ModelContainer
        do {
            container = try ModelContainer(for: FocusSession.self)
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }

        // Record completed sessions to SwiftData and fire a notification.
        let context = container.mainContext
        engine.onSessionCompleted = { finished, next, planned, start, end in
            context.insert(
                FocusSession(
                    startedAt: start,
                    endedAt: end,
                    kind: finished,
                    plannedSeconds: planned,
                    completed: true
                )
            )
            try? context.save()
            NotificationService.shared.notify(finished: finished, next: next, playSound: settings.playSound)
        }

        _settings = State(initialValue: settings)
        _engine = State(initialValue: engine)
        self.container = container

        NotificationService.shared.requestAuthorization()
    }

    var body: some Scene {
        Window("FocusTime", id: "main") {
            MainView()
                .environment(engine)
                .environment(settings)
        }
        .modelContainer(container)
        .windowResizability(.contentSize)

        MenuBarExtra {
            MenuBarView()
                .environment(engine)
        } label: {
            // The menu bar shows the live countdown while running, the app
            // glyph otherwise.
            if engine.isRunning {
                Text(engine.timeString)
            } else {
                Image(systemName: "timer")
            }
        }
        .menuBarExtraStyle(.window)

        Settings {
            SettingsView()
                .environment(settings)
        }
    }
}
