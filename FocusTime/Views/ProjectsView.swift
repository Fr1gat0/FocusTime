import SwiftUI
import SwiftData

/// Create, rename, recolor, and delete projects. Deleting a project keeps its
/// sessions (the relationship nullifies), so history is never lost.
struct ProjectsView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Project.createdAt) private var projects: [Project]
    @State private var newName = ""

    var body: some View {
        VStack(spacing: 0) {
            addBar
            Divider()
            if projects.isEmpty {
                ContentUnavailableView(
                    "No projects yet",
                    systemImage: "folder",
                    description: Text("Add a project to tag your focus sessions.")
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List {
                    ForEach(projects) { project in
                        ProjectRow(project: project)
                    }
                    .onDelete(perform: delete)
                }
            }
        }
    }

    private var addBar: some View {
        HStack {
            TextField("New project name", text: $newName)
                .textFieldStyle(.roundedBorder)
                .onSubmit(add)
            Button("Add", action: add)
                .disabled(newName.trimmingCharacters(in: .whitespaces).isEmpty)
        }
        .padding()
    }

    private func add() {
        let name = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }
        context.insert(Project(name: name, colorHex: ProjectPalette.color(forIndex: projects.count)))
        try? context.save()
        newName = ""
    }

    private func delete(_ offsets: IndexSet) {
        for index in offsets { context.delete(projects[index]) }
        try? context.save()
    }
}

/// A single editable project row: color swatch (menu), name field, session count.
private struct ProjectRow: View {
    @Bindable var project: Project
    @Environment(\.modelContext) private var context

    var body: some View {
        HStack(spacing: 12) {
            Menu {
                ForEach(ProjectPalette.hexes, id: \.self) { hex in
                    Button {
                        project.colorHex = hex
                        try? context.save()
                    } label: {
                        Label(
                            hex,
                            systemImage: project.colorHex == hex ? "checkmark.circle.fill" : "circle.fill"
                        )
                    }
                }
            } label: {
                Circle()
                    .fill(Color(hex: project.colorHex))
                    .frame(width: 16, height: 16)
            }
            .menuStyle(.borderlessButton)
            .menuIndicator(.hidden)
            .fixedSize()
            .accessibilityLabel("Project color")

            TextField("Name", text: $project.name)
                .textFieldStyle(.plain)
                .onSubmit { try? context.save() }

            Spacer()

            Text("\(project.completedWorkCount)")
                .foregroundStyle(.secondary)
                .monospacedDigit()
                .accessibilityLabel("\(project.completedWorkCount) sessions")
        }
    }
}

#Preview {
    ProjectsView()
        .modelContainer(for: [FocusSession.self, Project.self], inMemory: true)
}
