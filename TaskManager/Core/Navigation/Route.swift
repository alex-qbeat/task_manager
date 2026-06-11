import Foundation

/// Type-safe navigation destinations driven by the `AppCoordinator`.
///
/// The detail route carries the task `id` (not the whole value) so the detail
/// screen always resolves the freshest task from the store/stream.
enum Route: Hashable {
    case detail(taskID: UUID)
}
