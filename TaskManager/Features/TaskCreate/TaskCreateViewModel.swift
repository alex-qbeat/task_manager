import Combine
import Foundation

/// Drives the "create task" screen.
///
/// Captures the full set of fields the spec requires at creation time: title
/// (required), optional notes, and a priority. On success the new row is
/// delivered to the list through the service's live stream, so this view model
/// only needs to report whether the save succeeded.
@MainActor
final class TaskCreateViewModel: ObservableObject {
    @Published var title: String = ""
    @Published var notes: String = ""
    @Published var priority: TaskPriority = .medium

    @Published private(set) var isSaving = false
    @Published var errorMessage: String?

    private let service: TaskServiceProtocol

    init(service: TaskServiceProtocol) {
        self.service = service
    }

    var isValid: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    /// Creates the task through the service. Returns `true` on success so the
    /// view can dismiss.
    func create() async -> Bool {
        guard isValid else { return false }
        isSaving = true
        errorMessage = nil
        defer { isSaving = false }

        let task = TaskItem(
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines),
            priority: priority
        )
        do {
            try await service.create(task)
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }
}
