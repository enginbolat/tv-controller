import Foundation
import Network
import OSLog

/// A TCP connection to `adbd`, authenticated with the app's RSA key.
///
/// The handshake, from `system/core/adb/adb_auth.cpp`: we send `CNXN`, the device answers
/// `AUTH` with a 20-byte token, we return a signature. If the device does not recognise the
/// key it sends another token; we then send the public key, which is what makes the TV show
/// its "Allow debugging?" dialog. Once accepted the device replies `CNXN` with its banner.
@MainActor
@Observable
final class AdbConnection {
    enum State: Equatable {
        case idle
        case connecting
        case authenticating
        /// The public key was sent and the TV is showing its dialog. Needs a human.
        case awaitingAuthorization
        case connected(banner: String)
    }

    private(set) var state: State = .idle

    let host: NWEndpoint.Host
    let port: NWEndpoint.Port
    let tlsIdentity: SecIdentity?
    let logger = Logger(subsystem: AppConstants.logSubsystem, category: AdbConstants.logCategory)
    private let key: AdbKey

    var connection: NWConnection?
    var decoder = AdbMessageDecoder()
    var inbox: [AdbMessage] = []
    var waiter: CheckedContinuation<AdbMessage, Error>?
    var opened: CheckedContinuation<Void, Error>?
    var isFinished = false
    /// Why the socket is still waiting, used to explain a connect timeout.
    var lastWaitingReason: String?

    /// Open streams, keyed by the id we assigned. Device packets name it in arg1.
    var streams: [UInt32: AdbStream] = [:]
    var nextLocalId: UInt32 = 0
    var dispatchTask: Task<Void, Never>?

    init(
        host: NWEndpoint.Host,
        port: NWEndpoint.Port = NWEndpoint.Port(rawValue: AdbConstants.port)!,
        key: AdbKey,
        tlsIdentity: SecIdentity? = nil
    ) {
        self.host = host
        self.port = port
        self.key = key
        self.tlsIdentity = tlsIdentity
    }

    // MARK: - Handshake

    /// Connects and authenticates. Returns the device banner, e.g. `device::ro.product.name=…`.
    @discardableResult
    func connect() async throws -> String {
        state = .connecting
        try await openSocket()

        try await send(AdbMessage(
            command: .connect,
            arg0: AdbConstants.version,
            arg1: AdbConstants.maxPayload,
            payload: Data(AdbConstants.banner.utf8)
        ))

        state = .authenticating

        while true {
            let message = try await nextMessage(timeout: timeout(for: state))

            switch message.command {
            case .connect:
                let banner = message.payloadString
                state = .connected(banner: banner)
                logger.info("Connected: \(banner, privacy: .public)")
                return banner

            case .auth where message.arg0 == AdbAuth.token:
                try await answerToken(message.payload)

            case .close:
                // The device hangs up rather than saying no.
                throw AdbError.authorizationRejected

            default:
                logger.debug("Ignoring \(message.command.name, privacy: .public) during handshake")
            }
        }
    }

    /// The first token is answered with a signature. A second one means the device does not
    /// know this key, so we offer it, which is what raises the dialog on the TV. A third means
    /// the user said no.
    private func answerToken(_ token: Data) async throws {
        authAttempts += 1

        switch authAttempts {
        case 1:
            try await send(AdbMessage(
                command: .auth,
                arg0: AdbAuth.signature,
                payload: try key.signature(forToken: token)
            ))
        case 2:
            state = .awaitingAuthorization
            logger.info("Key unknown to the device; sending the public key and waiting for the dialog")
            try await send(AdbMessage(
                command: .auth,
                arg0: AdbAuth.rsaPublicKey,
                payload: try key.authPublicKeyPayload()
            ))
        default:
            throw AdbError.authorizationRejected
        }
    }

    private var authAttempts = 0

    private func timeout(for state: State) -> Duration {
        state == .awaitingAuthorization ? AdbConstants.authorizationTimeout : AdbConstants.handshakeTimeout
    }

    enum AdbError: LocalizedError, Equatable {
        case closed
        case authorizationRejected
        case timedOut
        case streamRefused
        case unreachable(String?)

        var errorDescription: String? {
            switch self {
            case .closed: return L10n.Adb.errorClosed
            case .authorizationRejected: return L10n.Adb.errorRejected
            case .timedOut: return L10n.Adb.errorTimeout
            case .streamRefused: return L10n.Adb.errorStreamRefused
            case .unreachable(let reason): return L10n.Adb.errorUnreachable(reason)
            }
        }
    }
}

extension AdbConnection {
    /// Whether waiting longer could possibly help.
    ///
    /// A refusal or an unreachable network is an answer, not a delay: nothing about retrying
    /// the same address changes it. Everything else, such as Wi-Fi still associating, is
    /// worth waiting out.
    nonisolated static func isHopeless(_ error: NWError) -> Bool {
        guard case .posix(let code) = error else { return false }
        switch code {
        case .ECONNREFUSED, .EHOSTUNREACH, .ENETUNREACH, .EHOSTDOWN, .ENETDOWN:
            return true
        default:
            return false
        }
    }
}

/// `arg0` of an `AUTH` packet.
nonisolated enum AdbAuth {
    static let token: UInt32 = 1
    static let signature: UInt32 = 2
    static let rsaPublicKey: UInt32 = 3
}
