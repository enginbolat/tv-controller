import Foundation
import Network
import OSLog

/// Socket plumbing for `AdbConnection`: one TCP connection, a packet decoder, and a
/// single-reader inbox. Kept apart from the handshake so each file stays readable.
extension AdbConnection {
    func openSocket() async throws {
        let endpoint = NWEndpoint.hostPort(host: host, port: port)
        let connection = NWConnection(to: endpoint, using: .tcp)
        self.connection = connection

        connection.stateUpdateHandler = { [weak self] state in
            guard let self else { return }
            Task { @MainActor in self.handle(state) }
        }

        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            opened = continuation
            connection.start(queue: .main)
        }
        receiveLoop()
    }

    func send(_ message: AdbMessage) async throws {
        guard let connection = connection, !isFinished else { throw AdbError.closed }
        log(direction: "TX", message: message)

        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            connection.send(content: message.encoded(), completion: .contentProcessed { error in
                if let error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume()
                }
            })
        }
    }

    /// Waits for the next packet. `adbd` answers every step by itself except the
    /// authorisation dialog, which waits on a person.
    func nextMessage(timeout duration: Duration) async throws -> AdbMessage {
        if !inbox.isEmpty { return inbox.removeFirst() }
        guard !isFinished else { throw AdbError.closed }

        return try await withTimeout(duration) { [weak self] in
            guard let self else { throw AdbError.closed }
            return try await withCheckedThrowingContinuation { continuation in
                Task { @MainActor in self.waiter = continuation }
            }
        }
    }

    func close() {
        guard !isFinished else { return }
        isFinished = true
        connection?.cancel()
        connection = nil
        resume(waiterWith: .failure(AdbError.closed))
    }

    // MARK: - Internals

    func handle(_ state: NWConnection.State) {
        switch state {
        case .ready:
            opened?.resume()
            opened = nil
        case .failed(let error):
            opened?.resume(throwing: error)
            opened = nil
            fail(error)
        case .cancelled:
            fail(AdbError.closed)
        default:
            break
        }
    }

    func fail(_ error: Error) {
        isFinished = true
        resume(waiterWith: .failure(error))
    }

    func receiveLoop() {
        guard let connection = connection, !isFinished else { return }
        connection.receive(minimumIncompleteLength: 1, maximumLength: Int(AdbConstants.maxPayload)) {
            [weak self] data, _, isComplete, error in
            guard let self else { return }
            Task { @MainActor in
                if let error { return self.fail(error) }
                if let data, !data.isEmpty { self.ingest(data) }
                if isComplete { return self.fail(AdbError.closed) }
                self.receiveLoop()
            }
        }
    }

    func ingest(_ chunk: Data) {
        do {
            for message in try decoder.append(chunk) {
                log(direction: "RX", message: message)
                resume(waiterWith: .success(message))
            }
        } catch {
            // A bad magic means the stream is desynchronised and cannot be recovered.
            decoder.reset()
            fail(error)
        }
    }

    /// Hands a packet to whoever is waiting, or buffers it until someone asks.
    func resume(waiterWith result: Result<AdbMessage, Error>) {
        guard let waiter else {
            if case .success(let message) = result { inbox.append(message) }
            return
        }
        self.waiter = nil
        waiter.resume(with: result)
    }

    func log(direction: String, message: AdbMessage) {
        let head = message.payload.prefix(AppConstants.logHexPrefixLength).hexString
        logger.debug("""
            \(direction, privacy: .public) \(message.command.name, privacy: .public) \
            arg0=\(message.arg0, privacy: .public) arg1=\(message.arg1, privacy: .public) \
            \(message.payload.count) bytes: \(head, privacy: .public)
            """)
    }
}
