import SwiftUI
import KeyboardShortcuts

/// Preferences window (⌘,) for editing durations and behavior.
struct SettingsView: View {
    @Environment(AppSettings.self) private var settings
    @State private var launchAtLogin = LoginItemService.isEnabled

    var body: some View {
        @Bindable var settings = settings

        Form {
            Section("Durations") {
                Stepper("Focus: \(settings.workMinutes) min",
                        value: $settings.workMinutes, in: 1...120)
                Stepper("Short break: \(settings.shortBreakMinutes) min",
                        value: $settings.shortBreakMinutes, in: 1...60)
                Stepper("Long break: \(settings.longBreakMinutes) min",
                        value: $settings.longBreakMinutes, in: 1...60)
            }

            Section("Cycle") {
                Stepper("Sessions before a long break: \(settings.sessionsPerLongBreak)",
                        value: $settings.sessionsPerLongBreak, in: 2...10)
            }

            Section("Goal") {
                Stepper("Daily goal: \(settings.dailyGoal) sessions",
                        value: $settings.dailyGoal, in: 1...30)
            }

            Section("Behavior") {
                Toggle("Auto-start next phase", isOn: $settings.autoStartNextPhase)
                Toggle("Play sound on phase change", isOn: $settings.playSound)
            }

            Section("System") {
                Toggle("Launch at login", isOn: $launchAtLogin)
                    .onChange(of: launchAtLogin) { _, enabled in
                        LoginItemService.setEnabled(enabled)
                    }
                KeyboardShortcuts.Recorder("Global start/pause:", name: .toggleTimer)
            }
        }
        .formStyle(.grouped)
        .frame(width: 360)
        .padding()
    }
}

#Preview {
    SettingsView()
        .environment(AppSettings(defaults: UserDefaults(suiteName: "preview")!))
}
