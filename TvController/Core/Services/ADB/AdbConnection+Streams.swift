import Foundation
import OSLog

/// Stream multiplexing on top of the authenticated connection.
///
/// Every packet the device sends carries its own id in `arg0` and ours in `arg1`, so routing
/// is by `arg1`. Once the handshake is done a single dispatch loop owns the socket and hands
/// each packet to the stream it belongs to.
extension AdbConnection {

    /// Opens a service, e.g. `shell:pm list packages -3` or `sync:`.
    func open(service: String) async throws -> AdbStream {
        startDispatchingIfNeeded()

        nextLocalId += 1
        let stream = AdbStream(localId: nextLocalId, connection: self)
        streams[stream.localId] = stream

        var payload = Data(service.utf8)
        payload.append(0) // adbd expects the service name NUL terminated

        try await send(AdbMessage(command: .open, arg0: stream.localId, arg1: 0, payload: payload))
        try await withTimeout(AdbConstants.handshakeTimeout) { [weak stream] in
            guard let stream else { throw AdbError.closed }
            try await stream.awaitOpen()
        }
        return stream
    }

    /// Runs a shell command and returns everything it printed.
    /// `adbd` merges stdout and stderr on this service and reports no exit status, so callers
    /// that need to detect failure have to read the text.
    func shell(_ command: String) async throws -> String {
        let stream = try await open(service: "shell:\(command)")
        defer { Task { await stream.close() } }
        return try await stream.readStringToEnd()
    }

    // MARK: - Dispatch

    func startDispatchingIfNeeded() {
        guard dispatchTask == nil else { return }
        dispatchTask = Task { @MainActor [weak self] in
            while true {
                guard let self, !self.isFinished else { return }
                do {
                    let message = try await self.nextMessage(timeout: AdbConstants.streamIdleTimeout)
                    self.route(message)
                } catch {
                    self.failAllStreams(error)
                    return
                }
            }
        }
    }

    private func route(_ message: AdbMessage) {
        guard let stream = streams[message.arg1] else {
            // A packet for a stream we already closed; nothing to do.
            return
        }

        switch message.command {
        case .okay:
            stream.acceptOpen(remoteId: message.arg0)

        case .write:
            stream.acceptData(message.payload)
            // Flow control: the device will not send more until this is acknowledged.
            Task { @MainActor in
                try? await self.send(
                    AdbMessage(command: .okay, arg0: stream.localId, arg1: message.arg0)
                )
            }

        case .close:
            stream.finish()
            streams[message.arg1] = nil

        default:
            logger.debug("Unexpected \(message.command.name, privacy: .public) on stream \(message.arg1)")
        }
    }

    func failAllStreams(_ error: Error) {
        for stream in streams.values { stream.fail(error) }
        streams.removeAll()
    }
}
