import Foundation
import Network
import OSLog
import Security

/// Socket plumbing for `AdbConnection`: one TCP or TLS connection, a packet decoder, and a
/// single-reader inbox. Kept apart from the handshake so each file stays readable.
extension AdbConnection {
    func openSocket() async throws {
        let endpoint = NWEndpoint.hostPort(host: host, port: port)
        let parameters: NWParameters
        if let tlsIdentity {
            let tls = NWProtocolTLS.Options()
            sec_protocol_options_set_min_tls_protocol_version(tls.securityProtocolOptions, .TLSv13)
            if let secIdentity = sec_identity_create(tlsIdentity) {
                sec_protocol_options_set_local_identity(tls.securityProtocolOptions, secIdentity)
            }
            sec_protocol_options_set_verify_block(tls.securityProtocolOptions, { _, _, completion in
                completion(true)
            }, .main)
            parameters = NWParameters(tls: tls)
        } else {
            parameters = .tcp
        }
        let connection = NWConnection(to: endpoint, using: parameters)
        self.connection = connection

        connection.stateUpdateHandler = { [weak self] state in
            guard let self else { return }
            Task { @MainActor in self.handle(state) }
        }

        do {
            try await withTimeout(AdbConstants.connectTimeout) { [weak self] in
                guard let self else { throw AdbError.closed }
                try await self.awaitReady(starting: connection)
            }
        } catch is TimeoutError {
            // Network.framework parks an unreachable host in `.waiting` and keeps retrying
            // forever, so without this the whole screen waits with it.
            let reason = lastWaitingReason
            close()
            throw AdbError.unreachable(reason)
        }
        receiveLoop()
    }

    /// Cancellation has to reach the continuation, or nothing above can ever give up on it:
    /// a timeout cancels its task and then waits for it to finish, so a continuation that
    /// ignores cancellation hangs the timeout along with everything behind it.
    private func awaitReady(starting connection: NWConnection) async throws {
        try await withTaskCancellationHandler {
            try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
                guard !isFinished else {
                    continuation.resume(throwing: AdbError.closed)
                    return
                }
                opened = continuation
                connection.start(queue: .main)
            }
        } onCancel: {
            Task { @MainActor in
                self.opened?.resume(throwing: CancellationError())
                self.opened = nil
            }
        }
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
        if let buffered = takeBuffered() { return buffered }
        guard !isFinished else { throw AdbError.closed }

        return try await withTimeout(duration) { [weak self] in
            guard let self else { throw AdbError.closed }
            return try await self.awaitPacket()
        }
    }

    private func takeBuffered() -> AdbMessage? {
        inbox.isEmpty ? nil : inbox.removeFirst()
    }

    /// Installs the waiter without leaving the main actor.
    ///
    /// Hopping through a `Task` here used to drop packets: anything that arrived between the
    /// buffer check and the waiter being stored went into `inbox`, and nothing looked at
    /// `inbox` again, so the reader stalled a packet behind and a stream could be closed
    /// while its tail was still queued. Re-checking inside the continuation closes that gap,
    /// because nothing can interleave while this runs.
    private func awaitPacket() async throws -> AdbMessage {
        try await withTaskCancellationHandler {
            try await withCheckedThrowingContinuation { continuation in
                if let buffered = takeBuffered() {
                    continuation.resume(returning: buffered)
                    return
                }
                if isFinished {
                    continuation.resume(throwing: AdbError.closed)
                    return
                }
                assert(waiter == nil, "only the dispatch loop may read packets")
                waiter = continuation
            }
        } onCancel: {
            Task { @MainActor in
                self.waiter?.resume(throwing: CancellationError())
                self.waiter = nil
            }
        }
    }

    func close() {
        guard !isFinished else { return }
        isFinished = true
        dispatchTask?.cancel()
        dispatchTask = nil
        failAllStreams(AdbError.closed)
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
        case .waiting(let error):
            // Network.framework does not treat this as a failure and will keep retrying.
            // Some reasons will never resolve by waiting, though, so those end the attempt
            // now instead of sitting out the whole timeout.
            lastWaitingReason = error.localizedDescription
            if AdbConnection.isHopeless(error) {
                logger.notice("Giving up: \(error.localizedDescription, privacy: .public)")
                opened?.resume(throwing: AdbError.unreachable(error.localizedDescription))
                opened = nil
                fail(AdbError.unreachable(error.localizedDescription))
            } else {
                logger.notice("Waiting to reach the TV: \(error.localizedDescription, privacy: .public)")
            }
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
