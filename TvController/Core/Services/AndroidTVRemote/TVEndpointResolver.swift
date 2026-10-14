import Foundation
import Network

/// Turns a Bonjour service endpoint into a concrete host.
///
/// The service only advertises the remote port (6466); pairing happens on 6467, which is never
/// announced. So the service is resolved once and both ports are addressed by host.
enum TVEndpointResolver {
    static func host(for endpoint: NWEndpoint) async throws -> NWEndpoint.Host {
        // Already concrete, nothing to resolve.
        if case .hostPort(let host, _) = endpoint { return host }

        // Ask for IPv4. Resolving the service otherwise yields the TV's IPv6 link-local
        // address, and while a connection made from the service endpoint itself works, the
        // same address used on its own fails with ENETDOWN on iOS. An IPv4 address is
        // routable as a plain host, which both the remote protocol and ADB need: ADB's port
        // is never advertised over Bonjour, so it can only be reached by address.
        let parameters = NWParameters.tcp
        if let ip = parameters.defaultProtocolStack.internetProtocol as? NWProtocolIP.Options {
            ip.version = .v4
        }
        let connection = NWConnection(to: endpoint, using: parameters)
        defer { connection.cancel() }

        return try await withCheckedThrowingContinuation { continuation in
            let resumed = Resumed()

            connection.stateUpdateHandler = { state in
                switch state {
                case .ready:
                    guard case .hostPort(let host, _) = connection.currentPath?.remoteEndpoint else {
                        resumed.finish { continuation.resume(throwing: ResolveError.unresolved) }
                        return
                    }
                    resumed.finish { continuation.resume(returning: host) }
                case .failed(let error):
                    resumed.finish { continuation.resume(throwing: error) }
                case .waiting(let error):
                    // An unreachable service waits forever rather than failing, so give up.
                    resumed.finish { continuation.resume(throwing: error) }
                case .cancelled:
                    resumed.finish { continuation.resume(throwing: ResolveError.unresolved) }
                default:
                    break
                }
            }
            connection.start(queue: .global())
        }
    }

    /// NWConnection can report a terminal state more than once; a continuation may only fire once.
    private nonisolated final class Resumed: @unchecked Sendable {
        private var done = false
        private let lock = NSLock()

        func finish(_ body: () -> Void) {
            lock.lock()
            defer { lock.unlock() }
            guard !done else { return }
            done = true
            body()
        }
    }

    enum ResolveError: LocalizedError {
        case unresolved
        var errorDescription: String? { L10n.Pairing.errorUnresolved }
    }
}
