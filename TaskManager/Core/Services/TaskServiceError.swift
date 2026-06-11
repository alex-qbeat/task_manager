import Foundation

/// Errors surfaced by the (mocked) task networking layer.
enum TaskServiceError: LocalizedError, Equatable {
    case loadFailed
    case saveFailed

    var errorDescription: String? {
        switch self {
        case .loadFailed:
            return "Couldn't load your tasks. Please try again."
        case .saveFailed:
            return "Couldn't save your changes. Please try again."
        }
    }
}
