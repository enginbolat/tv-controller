import Foundation

struct TimeoutError: LocalizedError {
    var errorDescription: String? { L10n.Pairing.errorTimeout }
}

/// Runs `operation`, giving up after `duration`.
/// Used for every pairing step, each of which the TV answers by itself.
func withTimeout<T>(
    _ duration: Duration,
    operation: @escaping @Sendable () async throws -> T
) async throws -> T where T: Sendable {
    try await withThrowingTaskGroup(of: T.self) { group in
        group.addTask { try await operation() }
        group.addTask {
            try await Task.sleep(for: duration)
            throw TimeoutError()
        }
        guard let result = try await group.next() else { throw TimeoutError() }
        group.cancelAll()
        return result
    }
}
