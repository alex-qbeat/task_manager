import Foundation

/// Abstraction over the task "backend".
///
/// CRUD operations are async and throwing (load/save can fail). Live updates are
/// delivered through an `AsyncStream` so the UI stays in sync after any mutation,
/// regardless of which screen triggered it. A real networking implementation could
/// later conform to this same protocol.
protocol TaskServiceProtocol: Sendable {
    /// A stream that emits the current task list immediately and on every change.
    func tasksStream() async -> AsyncStream<[TaskItem]>

    func loadTasks() async throws -> [TaskItem]
    func create(_ task: TaskItem) async throws
    func update(_ task: TaskItem) async throws
    func delete(id: UUID) async throws
}
