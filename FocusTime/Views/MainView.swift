import SwiftUI

/// The main window: Timer, Stats, and Projects tabs.
struct MainView: View {
    enum Tab: Hashable { case timer, stats, projects }

    @State private var selection: Tab = .initial

    var body: some View {
        TabView(selection: $selection) {
            TimerView()
                .tabItem { Label("Timer", systemImage: "timer") }
                .tag(Tab.timer)

            StatsView()
                .tabItem { Label("Stats", systemImage: "chart.bar.fill") }
                .tag(Tab.stats)

            ProjectsView()
                .tabItem { Label("Projects", systemImage: "folder.fill") }
                .tag(Tab.projects)
        }
        .frame(width: 440, height: 660)
    }
}

extension MainView.Tab {
    /// Default tab. In debug builds, `FT_TAB` can preselect one (for screenshots).
    static var initial: MainView.Tab {
        #if DEBUG
        switch ProcessInfo.processInfo.environment["FT_TAB"] {
        case "stats": return .stats
        case "projects": return .projects
        default: return .timer
        }
        #else
        return .timer
        #endif
    }
}

#Preview {
    let settings = AppSettings(defaults: UserDefaults(suiteName: "preview")!)
    return MainView()
        .environment(settings)
        .environment(TimerEngine(settings: settings))
        .environment(SessionContext())
        .modelContainer(for: [FocusSession.self, Project.self], inMemory: true)
}
