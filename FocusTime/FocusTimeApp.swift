import SwiftUI
import SwiftData
import KeyboardShortcuts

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
                #if DEBUG
                // Screenshot/demo mode: in-memory store seeded with sample data,
                // so it never persists or touches real user data.
                let seeding = ProcessInfo.processInfo.environment["FT_SEED"] != nil
                let config = ModelConfiguration(isStoredInMemoryOnly: seeding)
                created = try ModelContainer(for: FocusSession.self, Project.self, configurations: config)
                if seeding { DebugSeed.seed(created.mainContext) }
                #else
                created = try ModelContainer(for: FocusSession.self, Project.self)
                #endif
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

            // Prevent display sleep while focusing (released on pause/break/complete).
            let displaySleep = DisplaySleepCoordinator()
            engine.onRunStateChanged = { isRunning, phase in
                displaySleep.update(preventing: isRunning && phase.isWork)
            }

            // Global start/pause hotkey (key assigned by the user in Settings).
            KeyboardShortcuts.onKeyDown(for: .toggleTimer) {
                MainActor.assumeIsolated { engine.toggle() }
            }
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
            // A progress ring while running, the app glyph otherwise.
            if engine.isRunning {
                Image(nsImage: MenuBarIcon.ring(progress: engine.progress))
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
