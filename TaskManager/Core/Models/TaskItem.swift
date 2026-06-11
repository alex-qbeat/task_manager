import Foundation

/// The core task entity.
///
/// Named `TaskItem` (not `Task`) to avoid colliding with Swift Concurrency's
/// `Task` type, which would otherwise require `_Concurrency.Task` disambiguation
/// throughout this async/await codebase.
nonisolated struct TaskItem: Identifiable, Equatable, Codable, Sendable {
    let id: UUID
    var title: String
    var notes: String
    var priority: TaskPriority
    var done: Bool

    init(
        id: UUID = UUID(),
        title: String,
        notes: String = "",
        priority: TaskPriority = .medium,
        done: Bool = false
    ) {
        self.id = id
        self.title = title
        self.notes = notes
        self.priority = priority
        self.done = done
    }
}
