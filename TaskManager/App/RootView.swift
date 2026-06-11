import SwiftUI

/// Hosts the navigation stack and wires routes to their destination views.
///
/// Owns the `AppCoordinator` as a `@StateObject` and exposes it to the hierarchy via
/// the environment so child screens can drive navigation.
struct RootView: View {
    @StateObject private var coordinator: AppCoordinator

    init(service: TaskServiceProtocol) {
        _coordinator = StateObject(wrappedValue: AppCoordinator(service: service))
    }

    var body: some View {
        NavigationStack(path: $coordinator.path) {
            TaskListView(viewModel: coordinator.makeListViewModel())
                .navigationDestination(for: Route.self) { route in
                    switch route {
                    case .detail(let taskID):
                        TaskDetailView(viewModel: coordinator.makeDetailViewModel(taskID: taskID))
                    }
                }
        }
        .environmentObject(coordinator)
    }
}
