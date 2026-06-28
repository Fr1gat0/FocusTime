import SwiftUI

/// The main window: Timer, Stats, and Projects tabs.
struct MainView: View {
    var body: some View {
        TabView {
            TimerView()
                .tabItem { Label("Timer", systemImage: "timer") }

            StatsView()
                .tabItem { Label("Stats", systemImage: "chart.bar.fill") }

            ProjectsView()
                .tabItem { Label("Projects", systemImage: "folder.fill") }
        }
        .frame(minWidth: 380, minHeight: 460)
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
