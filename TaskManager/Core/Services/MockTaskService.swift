import Foundation

/// A mocked networking layer.
///
/// - Adds an artificial latency of 300–800 ms to every call.
/// - Fails roughly 15% of the time on load/save so error paths are exercised.
/// - Persists nothing across launches; state lives in the `TaskStore` actor.
final class MockTaskService: TaskServiceProtocol {
    private let store: TaskStore
    private let failureRate: Double
    private let delayRange: ClosedRange<UInt64>

    /// - Parameters:
    ///   - store: backing in-memory store (defaults to a freshly seeded one).
    ///   - failureRate: probability (0...1) that load/save calls fail. Defaults to 0.15.
    ///   - delayRange: artificial latency in milliseconds. Defaults to 300...800.
    init(
        store: TaskStore = TaskStore(),
        failureRate: Double = 0.15,
        delayRange: ClosedRange<UInt64> = 300...800
    ) {
        self.store = store
        self.failureRate = failureRate
        self.delayRange = delayRange
    }

    func tasksStream() async -> AsyncStream<[TaskItem]> {
        await store.makeStream()
    }

    func loadTasks() async throws -> [TaskItem] {
        try await simulateRoundTrip(failure: .loadFailed)
        return await store.current
    }

    func create(_ task: TaskItem) async throws {
        try await simulateRoundTrip(failure: .saveFailed)
        await store.insert(task)
    }

    func update(_ task: TaskItem) async throws {
        try await simulateRoundTrip(failure: .saveFailed)
        await store.update(task)
    }

    /// Delete is kept reliable (latency only) so cleanup never strands rows.
    func delete(id: UUID) async throws {
        try await randomDelay()
        await store.remove(id: id)
    }

    // MARK: - Helpers

    /// Waits for the artificial latency, then throws `failure` ~`failureRate` of the time.
    private func simulateRoundTrip(failure: TaskServiceError) async throws {
        try await randomDelay()
        if Double.random(in: 0...1) < failureRate {
            throw failure
        }
    }

    private func randomDelay() async throws {
        let milliseconds = UInt64.random(in: delayRange)
        try await Task.sleep(nanoseconds: milliseconds * 1_000_000)
    }
}
