import CryptoKit
import Foundation
import Network
import OSLog
import SwiftProtobuf

/// A length-delimited protobuf connection over TLS with a client certificate.
///
/// The reference disables server verification (`check_hostname=False`, `verify_mode=CERT_NONE`)
/// because the TV presents a self-signed certificate. Pairing therefore accepts whatever the TV
/// offers but records it; every later session pins the SHA-256 fingerprint saved back then.
@MainActor
final class TLSConnection {
    /// Set during the handshake, before any message is exchanged.
    private(set) var serverCertificate: SecCertificate?

    private let endpoint: NWEndpoint
    private let identity: ClientIdentity
    private let pinnedFingerprint: Data?
    let logger: Logger

    /// `nil` while pairing, which is the only time an unknown certificate is accepted.
    var pinnedFingerprintValue: Data? { pinnedFingerprint }
    var identityRef: SecIdentity { identity.identity }

    /// SHA-256 of the certificate the TV presented, available once the handshake completed.
    var serverFingerprint: Data? {
        serverCertificate.map { TLSConnection.fingerprint(of: $0) }
    }

    func storeServerCertificate(_ certificate: SecCertificate) {
        serverCertificate = certificate
    }

    func logFingerprintMismatch(expected: Data, actual: Data) {
        logger.error(
            """
            TV certificate fingerprint mismatch. \
            expected=\(expected.hexString, privacy: .public) actual=\(actual.hexString, privacy: .public)
            """
        )
    }

    private var connection: NWConnection?
    private var decoder = MessageFramingDecoder()
    private var inbox: [Data] = []
    private var waiter: CheckedContinuation<Data, Error>?
    private var handshake: CheckedContinuation<Void, Error>?
    private var isFinished = false

    init(endpoint: NWEndpoint, identity: ClientIdentity, pinnedFingerprint: Data?) {
        self.endpoint = endpoint
        self.identity = identity
        self.pinnedFingerprint = pinnedFingerprint
        self.logger = Logger(subsystem: AppConstants.logSubsystem, category: "AndroidTVRemote")
    }

    // MARK: - Lifecycle

    func connect() async throws {
        let parameters = NWParameters(tls: makeTLSOptions(), tcp: NWProtocolTCP.Options())
        let connection = NWConnection(to: endpoint, using: parameters)
        self.connection = connection

        connection.stateUpdateHandler = { [weak self] state in
            guard let self else { return }
            Task { @MainActor in self.handle(state) }
        }

        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            handshake = continuation
            connection.start(queue: .main)
        }
        receiveLoop()
    }

    func close() {
        guard !isFinished else { return }
        isFinished = true
        connection?.cancel()
        connection = nil
        waiter?.resume(throwing: ConnectionError.closed)
        waiter = nil
    }

    // MARK: - Messages

    func send(_ message: some SwiftProtobuf.Message) async throws {
        guard let connection, !isFinished else { throw ConnectionError.closed }
        let payload = try message.serializedData()
        log(direction: "TX", type: type(of: message).protoMessageName, payload: payload)

        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            connection.send(content: MessageFraming.encode(payload), completion: .contentProcessed { error in
                if let error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume()
                }
            })
        }
    }

    /// Waits for the next whole message off the wire.
    func receive<T: SwiftProtobuf.Message>(_ type: T.Type) async throws -> T {
        let payload = try await nextPayload()
        let message = try T(serializedBytes: payload)
        log(direction: "RX", type: T.protoMessageName, payload: payload)
        return message
    }

    private func nextPayload() async throws -> Data {
        if !inbox.isEmpty { return inbox.removeFirst() }
        guard !isFinished else { throw ConnectionError.closed }
        return try await withCheckedThrowingContinuation { continuation in
            waiter = continuation
        }
    }

    // MARK: - Plumbing

    private func handle(_ state: NWConnection.State) {
        switch state {
        case .ready:
            handshake?.resume()
            handshake = nil
        case .failed(let error):
            logger.error("Connection failed: \(error.localizedDescription, privacy: .public)")
            fail(error)
        case .waiting(let error):
            // A TV that is fully off drops the SYN, which puts the connection here rather
            // than in `.failed`, and it would sit and retry forever. Nothing on the local
            // network resolves itself from here, so give up and let the caller retry.
            logger.error("Connection waiting, treating as unreachable: \(error.localizedDescription, privacy: .public)")
            fail(error)
        case .cancelled:
            fail(ConnectionError.closed)
        default:
            break
        }
    }

    private func fail(_ error: Error) {
        isFinished = true
        handshake?.resume(throwing: error)
        handshake = nil
        waiter?.resume(throwing: error)
        waiter = nil
    }

    private func receiveLoop() {
        guard let connection, !isFinished else { return }
        connection.receive(minimumIncompleteLength: 1, maximumLength: AppConstants.maxMessageLength) {
            [weak self] data, _, isComplete, error in
            guard let self else { return }
            Task { @MainActor in
                if let error { return self.fail(error) }
                if let data, !data.isEmpty { self.ingest(data) }
                if isComplete { return self.fail(ConnectionError.closed) }
                self.receiveLoop()
            }
        }
    }

    private func ingest(_ chunk: Data) {
        do {
            for payload in try decoder.append(chunk) {
                if let waiter {
                    self.waiter = nil
                    waiter.resume(returning: payload)
                } else {
                    inbox.append(payload)
                }
            }
        } catch {
            logger.error("Framing error, cannot resynchronize: \(error.localizedDescription, privacy: .public)")
            decoder.reset()
            fail(error)
        }
    }

    private func log(direction: String, type: String, payload: Data) {
        #if DEBUG
        let head = payload.prefix(AppConstants.logHexPrefixLength).hexString
        logger.debug("\(direction, privacy: .public) \(type, privacy: .public) \(payload.count) bytes: \(head, privacy: .private)")
        #endif
    }

    enum ConnectionError: LocalizedError {
        case closed
        case untrustedCertificate
        case noServerCertificate

        var errorDescription: String? {
            switch self {
            case .closed: return L10n.Pairing.errorConnectionClosed
            case .untrustedCertificate: return L10n.Pairing.errorFingerprintMismatch
            case .noServerCertificate: return L10n.Pairing.errorNoServerCertificate
            }
        }
    }
}
