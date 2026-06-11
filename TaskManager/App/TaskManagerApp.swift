import SwiftUI

@main
struct TaskManagerApp: App {
    /// Single mocked service shared for the app session. Swap this for a real
    /// `TaskServiceProtocol` implementation to talk to a live backend.
    private let service: TaskServiceProtocol = MockTaskService()

    var body: some Scene {
        WindowGroup {
            RootView(service: service)
        }
    }
}
