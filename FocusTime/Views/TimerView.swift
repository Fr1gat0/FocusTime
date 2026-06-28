import SwiftUI
import SwiftData

/// The main timer screen: a progress ring with the countdown and controls.
struct TimerView: View {
    @Environment(TimerEngine.self) private var engine
    @Environment(AppSettings.self) private var settings
    @Environment(SessionContext.self) private var sessionContext
    @Query(sort: \Project.name) private var projects: [Project]

    var body: some View {
        VStack(spacing: 28) {
            phaseHeader

            ZStack {
                Circle()
                    .stroke(.quaternary, lineWidth: 12)

                Circle()
                    .trim(from: 0, to: engine.progress)
                    .stroke(tint, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: 0.25), value: engine.progress)

                Text(engine.timeString)
                    .font(.system(size: 56, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .contentTransition(.numericText())
                    .accessibilityLabel("\(engine.remaining / 60) minutes \(engine.remaining % 60) seconds remaining")
            }
            .frame(width: 220, height: 220)
            .padding(.horizontal)

            sessionDots

            controls

            focusContext
        }
        .padding(28)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    /// Pick what the next completed work session is for: a project + optional note.
    @ViewBuilder private var focusContext: some View {
        @Bindable var context = sessionContext
        VStack(spacing: 8) {
            Picker("Project", selection: $context.selectedProject) {
                Text("No Project").tag(Project?.none)
                ForEach(projects) { project in
                    Text(project.name).tag(Project?.some(project))
                }
            }
            .labelsHidden()

            TextField("What are you working on? (optional)", text: $context.label)
                .textFieldStyle(.roundedBorder)
        }
        .frame(maxWidth: 280)
    }

    private var phaseHeader: some View {
        Label(engine.phase.title, systemImage: engine.phase.symbol)
            .font(.title2.weight(.semibold))
            .foregroundStyle(tint)
    }

    /// One dot per work session in the current long-break cycle.
    private var sessionDots: some View {
        let cadence = max(1, settings.sessionsPerLongBreak)
        let filled = engine.completedWorkCount % cadence
        return HStack(spacing: 8) {
            ForEach(0..<cadence, id: \.self) { index in
                Circle()
                    .fill(index < filled ? tint : Color.secondary.opacity(0.25))
                    .frame(width: 10, height: 10)
            }
        }
        .accessibilityLabel("\(filled) of \(cadence) sessions before a long break")
    }

    private var controls: some View {
        HStack(spacing: 16) {
            Button(action: engine.reset) {
                Image(systemName: "arrow.counterclockwise")
                    .font(.title3)
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.bordered)
            .clipShape(Circle())
            .help("Reset (R)")
            .keyboardShortcut("r", modifiers: [])

            Button(action: engine.toggle) {
                Image(systemName: engine.isRunning ? "pause.fill" : "play.fill")
                    .font(.title)
                    .frame(width: 64, height: 64)
            }
            .buttonStyle(.borderedProminent)
            .clipShape(Circle())
            .tint(tint)
            .help(engine.isRunning ? "Pause (Space)" : "Start (Space)")
            .keyboardShortcut(.space, modifiers: [])

            Button(action: engine.skip) {
                Image(systemName: "forward.fill")
                    .font(.title3)
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.bordered)
            .clipShape(Circle())
            .help("Skip to next phase")
        }
    }

    private var tint: Color {
        engine.phase.isWork ? .accentColor : .green
    }
}

#Preview {
    let settings = AppSettings(defaults: UserDefaults(suiteName: "preview")!)
    return TimerView()
        .environment(settings)
        .environment(TimerEngine(settings: settings))
        .environment(SessionContext())
        .modelContainer(for: [FocusSession.self, Project.self], inMemory: true)
}
