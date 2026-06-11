import Combine
import Foundation

/// Drives the task detail/edit screen for a single task.
///
/// Fields are loaded from the live stream (resolving the latest task by id) into an
/// editable working copy. `save()` pushes the edits through the service and reports
/// success so the view can pop.
@MainActor
final class TaskDetailViewModel: ObservableObject {
    @Published var title: String = ""
    @Published var notes: String = ""
    @Published var priority: TaskPriority = .medium
    @Published var done: Bool = false

    @Published private(set) var isLoading = true
    @Published private(set) var isSaving = false
    @Published var errorMessage: String?

    let taskID: UUID
    private let service: TaskServiceProtocol
    private var original: TaskItem?
    private var streamTask: Task<Void, Never>?

    init(taskID: UUID, service: TaskServiceProtocol) {
        self.taskID = taskID
        self.service = service
    }

    deinit {
        streamTask?.cancel()
    }

    var isValid: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var isDirty: Bool {
        guard let original else { return false }
        return title != original.title
            || notes != original.notes
            || priority != original.priority
            || done != original.done
    }

    /// Subscribes to the stream and hydrates the editable fields from the matching task.
    func start() async {
        guard streamTask == nil else { return }
        streamTask = Task { [weak self] in
            guard let service = self?.service else { return }
            let stream = await service.tasksStream()
            for await items in stream {
                guard let self else { break }
                guard let match = items.first(where: { $0.id == self.taskID }) else { continue }
                self.hydrate(from: match)
            }
        }
    }

    func save() async -> Bool {
        guard isValid else { return false }
        isSaving = true
        errorMessage = nil

        var updated = original ?? TaskItem(id: taskID, title: title)
        updated.title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        updated.notes = notes
        updated.priority = priority
        updated.done = done

        defer { isSaving = false }
        do {
            try await service.update(updated)
            original = updated
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    // MARK: - Helpers

    /// Populates the working copy on first load; afterwards only refreshes when the
    /// user has no unsaved edits, so external updates don't clobber in-progress work.
    private func hydrate(from task: TaskItem) {
        guard original == nil || !isDirty else { return }
        original = task
        title = task.title
        notes = task.notes
        priority = task.priority
        done = task.done
        isLoading = false
    }
}
