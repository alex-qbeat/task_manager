import SwiftUI
import Combine

/// Owns app navigation and constructs view models (the dependency-injection seam).
///
/// The coordinator holds the `NavigationStack` path and the shared service, and
/// builds each screen's view model so views never construct their own dependencies.
@MainActor
final class AppCoordinator: ObservableObject {
    @Published var path = NavigationPath()

    let service: TaskServiceProtocol

    init(service: TaskServiceProtocol) {
        self.service = service
    }

    // MARK: - Navigation

    func showDetail(_ taskID: UUID) {
        path.append(Route.detail(taskID: taskID))
    }

    func pop() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }

    func popToRoot() {
        path = NavigationPath()
    }

    // MARK: - View model factories

    func makeListViewModel() -> TaskListViewModel {
        TaskListViewModel(service: service)
    }

    func makeDetailViewModel(taskID: UUID) -> TaskDetailViewModel {
        TaskDetailViewModel(taskID: taskID, service: service)
    }

    func makeCreateViewModel() -> TaskCreateViewModel {
        TaskCreateViewModel(service: service)
    }
}
