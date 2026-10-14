import Foundation
import Network
import OSLog

/// Runs the Polo pairing handshake, ported from
/// `reference/androidtvremote2/src/androidtvremote2/pairing.py`.
///
/// Sequence: pairing_request → pairing_request_ack → options → configuration →
/// configuration_ack (the TV now shows its code) → secret → secret_ack.
@MainActor
final class PairingClient {
    private typealias Outer = Polo_Wire_Protobuf_OuterMessage
    private typealias Options = Polo_Wire_Protobuf_Options

    private let connection: TLSConnection
    private let identity: ClientIdentity
    private let store: TVCertificateStore
    private let tvName: String
    private let logger = Logger(subsystem: AppConstants.logSubsystem, category: "AndroidTVRemote")

    init(host: NWEndpoint.Host, tvName: String, identity: ClientIdentity, store: TVCertificateStore = TVCertificateStore()) {
        self.identity = identity
        self.store = store
        self.tvName = tvName
        // Pairing is the one time an unknown certificate is accepted, so nothing is pinned here.
        self.connection = TLSConnection(
            endpoint: .hostPort(host: host, port: NWEndpoint.Port(rawValue: AppConstants.pairingPort)!),
            identity: identity,
            pinnedFingerprint: nil
        )
    }

    /// Resolves the Bonjour service, then connects and drives the handshake until the TV shows its code.
    static func connecting(
        to tv: DiscoveredTV,
        identity: ClientIdentity,
        store: TVCertificateStore = TVCertificateStore()
    ) async throws -> PairingClient {
        let host = try await TVEndpointResolver.host(for: tv.endpoint)
        return PairingClient(host: host, tvName: tv.name, identity: identity, store: store)
    }

    /// Connects and drives the handshake until the TV displays its code.
    func startPairing() async throws {
        try await connection.connect()

        var request = Self.message()
        request.pairingRequest.clientName = AppConstants.clientName
        request.pairingRequest.serviceName = AppConstants.pairingServiceName
        try await connection.send(request)

        try await pump(until: { $0.hasConfigurationAck })
    }

    /// Sends the secret derived from the code the TV is showing, then stores its fingerprint.
    func finishPairing(code: String) async throws {
        let server = try serverPublicNumbers()
        let secretValue = try PairingSecret.compute(
            code: code,
            client: try identity.publicKeyNumbers(),
            server: server
        )

        var message = Self.message()
        message.secret.secret = secretValue
        try await connection.send(message)

        try await pump(until: { $0.hasSecretAck })

        guard let fingerprint = connection.serverFingerprint else {
            throw TLSConnection.ConnectionError.noServerCertificate
        }
        try store.save(fingerprint, for: tvName)
        logger.info("Paired with \(self.tvName, privacy: .public), fingerprint stored")
        connection.close()
    }

    func cancel() {
        connection.close()
    }

    // MARK: - Handshake

    /// Answers each step of the handshake until `isDone` matches.
    private func pump(until isDone: (Outer) -> Bool) async throws {
        while true {
            let message = try await withTimeout(AppConstants.pairingTimeout) { [connection] in
                try await connection.receive(Outer.self)
            }
            guard message.status == .ok else {
                logger.error("Pairing rejected with status \(message.status.rawValue, privacy: .public)")
                throw PairingSecret.PairingError.codeMismatch
            }
            if isDone(message) { return }
            guard let reply = Self.reply(to: message) else {
                throw TLSConnection.ConnectionError.closed
            }
            try await connection.send(reply)
        }
    }

    private static func reply(to message: Outer) -> Outer? {
        var reply = Self.message()

        if message.hasPairingRequestAck {
            reply.options.preferredRole = .input
            var encoding = Options.Encoding()
            encoding.type = .hexadecimal
            encoding.symbolLength = AppConstants.pairingCodeSymbolLength
            reply.options.inputEncodings = [encoding]
            return reply
        }
        if message.hasOptions {
            reply.configuration.clientRole = .input
            reply.configuration.encoding.type = .hexadecimal
            reply.configuration.encoding.symbolLength = AppConstants.pairingCodeSymbolLength
            return reply
        }
        return nil
    }

    private func serverPublicNumbers() throws -> RSAPublicNumbers {
        guard let certificate = connection.serverCertificate else {
            throw TLSConnection.ConnectionError.noServerCertificate
        }
        return try RSAPublicNumbers(certificate: certificate)
    }

    private static func message() -> Outer {
        var message = Outer()
        message.protocolVersion = AppConstants.pairingProtocolVersion
        message.status = .ok
        return message
    }
}
