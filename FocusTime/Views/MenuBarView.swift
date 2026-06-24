import SwiftUI

/// The popover shown from the menu bar: current phase, countdown, quick controls.
struct MenuBarView: View {
    @Environment(TimerEngine.self) private var engine
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label(engine.phase.title, systemImage: engine.phase.symbol)
                    .font(.headline)
                Spacer()
                Text(engine.timeString)
                    .font(.system(.title3, design: .rounded).weight(.semibold))
                    .monospacedDigit()
            }

            ProgressView(value: engine.progress)
                .tint(engine.phase.isWork ? .accentColor : .green)

            HStack(spacing: 8) {
                Button(action: engine.toggle) {
                    Label(engine.isRunning ? "Pause" : "Start",
                          systemImage: engine.isRunning ? "pause.fill" : "play.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)

                Button(action: engine.reset) {
                    Image(systemName: "arrow.counterclockwise")
                }
                Button(action: engine.skip) {
                    Image(systemName: "forward.fill")
                }
            }

            Divider()

            Button("Open FocusTime") {
                openWindow(id: "main")
                NSApp.activate(ignoringOtherApps: true)
            }

            Button("Quit") { NSApplication.shared.terminate(nil) }
                .keyboardShortcut("q")
        }
        .padding(14)
        .frame(width: 260)
    }
}
