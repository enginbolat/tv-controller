import Foundation

/// One multiplexed ADB stream.
///
/// `OPEN` carries our local id and the service name; the device answers `OKAY` with its own
/// id. After that each `WRTE` must be acknowledged with `OKAY` before the peer sends more,
/// which is the protocol's entire flow control. `CLSE` from either side ends it.
@MainActor
final class AdbStream {
    let localId: UInt32
    private(set) var remoteId: UInt32 = 0
    private(set) var isClosed = false

    private weak var connection: AdbConnection?
    private var inbox: [Data] = []
    private var waiter: CheckedContinuation<Data?, Error>?
    private var openWaiter: CheckedContinuation<Void, Error>?

    init(localId: UInt32, connection: AdbConnection) {
        self.localId = localId
        self.connection = connection
    }

    // MARK: - Reading

    /// The next chunk the device wrote, or nil once the stream is closed.
    func read() async throws -> Data? {
        if !inbox.isEmpty { return inbox.removeFirst() }
        if isClosed { return nil }
        return try await cancellable(\.waiter) { self.waiter = $0 }
    }

    /// Everything the device writes until it closes the stream.
    func readToEnd() async throws -> Data {
        var all = Data()
        while let chunk = try await read() { all.append(chunk) }
        return all
    }

    /// Convenience for the text that shell and package commands return.
    func readStringToEnd() async throws -> String {
        String(decoding: try await readToEnd(), as: UTF8.self)
    }

    // MARK: - Writing

    func write(_ payload: Data) async throws {
        guard let connection, !isClosed else { throw AdbConnection.AdbError.closed }
        try await connection.send(
            AdbMessage(command: .write, arg0: localId, arg1: remoteId, payload: payload)
        )
        // The device acknowledges every write; the connection routes that OKAY back here.
        try await waitForWriteAck()
    }

    func close() async {
        guard let connection, !isClosed else { return }
        try? await connection.send(AdbMessage(command: .close, arg0: localId, arg1: remoteId))
        finish()
    }

    // MARK: - Events from the connection

    func acceptOpen(remoteId: UInt32) {
        self.remoteId = remoteId
        openWaiter?.resume()
        openWaiter = nil
        writeAck?.resume()
        writeAck = nil
    }

    func acceptData(_ payload: Data) {
        guard let waiter else {
            inbox.append(payload)
            return
        }
        self.waiter = nil
        waiter.resume(returning: payload)
    }

    func finish() {
        guard !isClosed else { return }
        isClosed = true
        waiter?.resume(returning: nil)
        waiter = nil
        openWaiter?.resume(throwing: AdbConnection.AdbError.streamRefused)
        openWaiter = nil
        writeAck?.resume(throwing: AdbConnection.AdbError.closed)
        writeAck = nil
    }

    func fail(_ error: Error) {
        guard !isClosed else { return }
        isClosed = true
        waiter?.resume(throwing: error)
        waiter = nil
        openWaiter?.resume(throwing: error)
        openWaiter = nil
        writeAck?.resume(throwing: error)
        writeAck = nil
    }

    func awaitOpen() async throws {
        try await cancellableVoid { self.openWaiter = $0 }
    }

    private var writeAck: CheckedContinuation<Void, Error>?

    private func waitForWriteAck() async throws {
        try await cancellableVoid { self.writeAck = $0 }
    }

    // MARK: - Cancellation

    /// Every wait here must answer cancellation. A timeout cancels its task and then waits
    /// for it, so a continuation that ignores cancellation hangs the caller for good.
    private func cancellable(
        _ keyPath: ReferenceWritableKeyPath<AdbStream, CheckedContinuation<Data?, Error>?>,
        install: @escaping (CheckedContinuation<Data?, Error>) -> Void
    ) async throws -> Data? {
        try await withTaskCancellationHandler {
            try await withCheckedThrowingContinuation { install($0) }
        } onCancel: {
            Task { @MainActor in
                self[keyPath: keyPath]?.resume(throwing: CancellationError())
                self[keyPath: keyPath] = nil
            }
        }
    }

    private func cancellableVoid(
        install: @escaping (CheckedContinuation<Void, Error>) -> Void
    ) async throws {
        var stored: CheckedContinuation<Void, Error>?
        try await withTaskCancellationHandler {
            try await withCheckedThrowingContinuation { continuation in
                stored = continuation
                install(continuation)
            }
        } onCancel: {
            Task { @MainActor in stored?.resume(throwing: CancellationError()); stored = nil }
        }
    }
}
