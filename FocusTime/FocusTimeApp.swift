import SwiftUI
import SwiftData

@main
struct FocusTimeApp: App {
    @State private var settings: AppSettings
    @State private var engine: TimerEngine
    @State private var sessionContext: SessionContext
    private let container: ModelContainer?

    /// When hosting unit tests, skip creating the app's `ModelContainer` and its
    /// side effects. Two containers for the same `@Model` types in one process
    /// trips a SwiftData trap on insert, so the test process must own the only
    /// container — and we don't want notification prompts during tests.
    private static var isRunningTests: Bool {
        ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil
    }

    init() {
        let settings = AppSettings()
        let engine = TimerEngine(settings: settings)
        let sessionContext = SessionContext()

        if FocusTimeApp.isRunningTests {
            self.container = nil
        } else {
            let created: ModelContainer
            do {
                created = try ModelContainer(for: FocusSession.self, Project.self)
            } catch {
                fatalError("Failed to create ModelContainer: \(error)")
            }

            // Record completed sessions to SwiftData and fire a notification. Work
            // sessions are tagged with the active project + label from SessionContext.
            let context = created.mainContext
            engine.onSessionCompleted = { finished, next, planned, start, end in
                let session = FocusSession(
                    startedAt: start,
                    endedAt: end,
                    kind: finished,
                    plannedSeconds: planned,
                    completed: true
                )
                if finished.isWork {
                    session.project = sessionContext.selectedProject
                    let trimmed = sessionContext.label.trimmingCharacters(in: .whitespacesAndNewlines)
                    session.label = trimmed.isEmpty ? nil : trimmed
                }
                context.insert(session)
                try? context.save()
                NotificationService.shared.notify(finished: finished, next: next, playSound: settings.playSound)
            }

            self.container = created
            NotificationService.shared.requestAuthorization()
        }

        _settings = State(initialValue: settings)
        _engine = State(initialValue: engine)
        _sessionContext = State(initialValue: sessionContext)
    }

    var body: some Scene {
        // SceneBuilder doesn't allow control flow, so we branch inside the
        // window's content instead. Under test `container` is nil and we render
        // nothing that needs it (the test process owns the only container).
        Window("FocusTime", id: "main") {
            if let container {
                MainView()
                    .environment(engine)
                    .environment(settings)
                    .environment(sessionContext)
                    .modelContainer(container)
            } else {
                EmptyView()
            }
        }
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
