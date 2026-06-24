import SwiftUI

/// The main window: a Timer tab and a Stats tab.
struct MainView: View {
    var body: some View {
        TabView {
            TimerView()
                .tabItem { Label("Timer", systemImage: "timer") }

            StatsView()
                .tabItem { Label("Stats", systemImage: "chart.bar.fill") }
        }
        .frame(minWidth: 380, minHeight: 460)
    }
}

#Preview {
    let settings = AppSettings(defaults: UserDefaults(suiteName: "preview")!)
    return MainView()
        .environment(settings)
        .environment(TimerEngine(settings: settings))
}
