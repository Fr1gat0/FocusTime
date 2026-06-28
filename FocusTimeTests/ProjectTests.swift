import Testing
import Foundation
import SwiftData
@testable import FocusTime

/// Serialized + a single shared in-memory container: creating more than one
/// `ModelContainer` for the same models in one process trips a SwiftData trap,
/// so the whole suite reuses one container and resets data before each test.
@Suite(.serialized)
@MainActor
struct ProjectTests {
    static let container: ModelContainer = {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        return try! ModelContainer(for: FocusSession.self, Project.self, configurations: config)
    }()

    private var context: ModelContext { Self.container.mainContext }

    init() throws {
        // Fresh state before each test. Delete individually (sessions first) so
        // the nullify inverse is satisfied — batch delete can't honor it.
        let context = self.context
        for session in try context.fetch(FetchDescriptor<FocusSession>()) { context.delete(session) }
        for project in try context.fetch(FetchDescriptor<Project>()) { context.delete(project) }
        try context.save()
    }

    private func workSession() -> FocusSession {
        FocusSession(startedAt: Date(), endedAt: Date(), kind: .work, plannedSeconds: 1500, completed: true)
    }

    @Test func assigningProjectPopulatesInverse() throws {
        let project = Project(name: "Writing")
        let session = workSession()
        session.project = project
        context.insert(project)
        context.insert(session)
        try context.save()

        #expect(project.sessions.count == 1)
        #expect(session.project?.name == "Writing")
        #expect(session.label == nil)
    }

    @Test func deletingProjectNullifiesSessionsButKeepsHistory() throws {
        let project = Project(name: "Code")
        let session = workSession()
        session.project = project
        context.insert(project)
        context.insert(session)
        try context.save()

        context.delete(project)
        try context.save()

        let remaining = try context.fetch(FetchDescriptor<FocusSession>())
        #expect(remaining.count == 1)            // session survives
        #expect(remaining.first?.project == nil) // link nullified
    }

    @Test func completedWorkCountIgnoresBreaksAndSkips() throws {
        let project = Project(name: "Study")
        context.insert(project)

        let work = workSession(); work.project = project
        let brk = FocusSession(startedAt: Date(), endedAt: Date(), kind: .shortBreak, plannedSeconds: 300, completed: true)
        brk.project = project
        let skipped = FocusSession(startedAt: Date(), endedAt: Date(), kind: .work, plannedSeconds: 1500, completed: false)
        skipped.project = project
        context.insert(work)
        context.insert(brk)
        context.insert(skipped)
        try context.save()

        #expect(project.sessions.count == 3)
        #expect(project.completedWorkCount == 1)
    }

    @Test func sessionsSplitAcrossProjects() throws {
        let a = Project(name: "A")
        let b = Project(name: "B")
        context.insert(a)
        context.insert(b)
        for _ in 0..<3 { let s = workSession(); s.project = a; context.insert(s) }
        let s = workSession(); s.project = b; context.insert(s)
        try context.save()

        #expect(a.completedWorkCount == 3)
        #expect(b.completedWorkCount == 1)
    }
}
