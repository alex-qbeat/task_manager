import Foundation

/// In-memory source of truth for tasks.
///
/// Implemented as an `actor` so concurrent reads/writes from async CRUD calls are
/// serialized safely. Every mutation broadcasts the full list to all active
/// `AsyncStream` subscribers; each new subscriber immediately receives the current
/// snapshot and is cleaned up automatically on termination.
actor TaskStore {
    private var tasks: [TaskItem]
    private var continuations: [UUID: AsyncStream<[TaskItem]>.Continuation] = [:]

    init(seed: [TaskItem] = TaskStore.sampleTasks) {
        self.tasks = seed
    }

    /// Current snapshot of the tasks.
    var current: [TaskItem] { tasks }

    /// Creates a new stream that emits the current snapshot immediately and on every change.
    func makeStream() -> AsyncStream<[TaskItem]> {
        AsyncStream { continuation in
            let id = UUID()
            continuations[id] = continuation
            continuation.yield(tasks)
            continuation.onTermination = { [weak self] _ in
                Task { await self?.removeContinuation(id) }
            }
        }
    }

    func insert(_ task: TaskItem) {
        tasks.append(task)
        broadcast()
    }

    func update(_ task: TaskItem) {
        guard let index = tasks.firstIndex(where: { $0.id == task.id }) else { return }
        tasks[index] = task
        broadcast()
    }

    func remove(id: UUID) {
        tasks.removeAll { $0.id == id }
        broadcast()
    }

    func task(id: UUID) -> TaskItem? {
        tasks.first { $0.id == id }
    }

    private func removeContinuation(_ id: UUID) {
        continuations[id] = nil
    }

    private func broadcast() {
        for continuation in continuations.values {
            continuation.yield(tasks)
        }
    }
}

extension TaskStore {
    /// Seed data so the list isn't empty on first launch.
    static var sampleTasks: [TaskItem] {
        [
            TaskItem(title: "Renew domain registration", notes: "Expires end of month", priority: .high),
            TaskItem(title: "Reply to design feedback", notes: "", priority: .medium),
            TaskItem(title: "Book dentist", notes: "", priority: .low, done: true),
            TaskItem(
                title: "Migrate the analytics pipeline to the new warehouse and validate dashboards",
                notes: "Long one - check layout",
                priority: .medium
            )
        ]
    }
}
