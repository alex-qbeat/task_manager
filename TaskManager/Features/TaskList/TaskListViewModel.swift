import Combine
import Foundation

/// Drives the task list screen.
///
/// The list is kept in sync via the service's `AsyncStream` (so changes made from
/// any screen reflect here), while `loadTasks()` is used for the initial load and
/// pull-to-refresh — exercising both the async-function and AsyncStream paths.
@MainActor
final class TaskListViewModel: ObservableObject {
    /// Drives the top-level screen state for the initial load.
    enum Phase: Equatable {
        case loading
        case loaded
        case error(String)
    }

    @Published private(set) var tasks: [TaskItem] = []
    @Published private(set) var phase: Phase = .loading
    /// Transient error for mutations (toggle/create/delete), shown as an alert.
    @Published var actionError: String?

    private let service: TaskServiceProtocol
    private var streamTask: Task<Void, Never>?

    init(service: TaskServiceProtocol) {
        self.service = service
    }

    deinit {
        streamTask?.cancel()
    }

    /// Subscribes to live updates and performs the initial load.
    func start() async {
        if streamTask == nil {
            streamTask = Task { [weak self] in
                guard let service = self?.service else { return }
                let stream = await service.tasksStream()
                for await items in stream {
                    guard let self else { break }
                    self.apply(items)
                }
            }
        }
        await load()
    }

    /// Initial load: shows a full-screen loading state, then loaded or error.
    func load() async {
        phase = .loading
        do {
            let items = try await service.loadTasks()
            apply(items)
            phase = .loaded
        } catch {
            tasks = []
            phase = .error(error.localizedDescription)
        }
    }

    /// Pull-to-refresh: reloads without flipping back to the full-screen loading
    /// state. On failure, surfaces the error state instead of leaving stale rows
    /// on screen, so a failed fetch never shows previously loaded data.
    func refresh() async {
        do {
            let items = try await service.loadTasks()
            apply(items)
            phase = .loaded
        } catch {
            tasks = []
            phase = .error(error.localizedDescription)
        }
    }

    func toggleDone(_ task: TaskItem) async {
        var updated = task
        updated.done.toggle()
        apply(replacing: updated) // optimistic
        do {
            try await service.update(updated)
        } catch {
            apply(replacing: task) // rollback
            actionError = error.localizedDescription
        }
    }

    func delete(_ task: TaskItem) async {
        do {
            try await service.delete(id: task.id)
        } catch {
            actionError = error.localizedDescription
        }
    }

    func delete(at offsets: IndexSet) async {
        let targets = offsets.map { tasks[$0] }
        for task in targets {
            await delete(task)
        }
    }

    // MARK: - Helpers

    private func apply(_ items: [TaskItem]) {
        tasks = sorted(items)
    }

    private func apply(replacing task: TaskItem) {
        var copy = tasks
        if let index = copy.firstIndex(where: { $0.id == task.id }) {
            copy[index] = task
        }
        tasks = sorted(copy)
    }

    /// Incomplete first, then by priority (high → low), then title.
    private func sorted(_ items: [TaskItem]) -> [TaskItem] {
        items.sorted { lhs, rhs in
            if lhs.done != rhs.done { return !lhs.done && rhs.done }
            if lhs.priority.sortRank != rhs.priority.sortRank {
                return lhs.priority.sortRank < rhs.priority.sortRank
            }
            return lhs.title.localizedCaseInsensitiveCompare(rhs.title) == .orderedAscending
        }
    }
}
