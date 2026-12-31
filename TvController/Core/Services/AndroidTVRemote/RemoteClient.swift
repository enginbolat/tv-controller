import Foundation
import Network
import OSLog

/// A live remote session with a paired TV, ported from
/// `reference/androidtvremote2/src/androidtvremote2/remote.py`.
///
/// The TV drives the handshake: it sends `remote_configure`, then `remote_set_active`, then
/// `remote_start`. We only answer. Afterwards it pings every 5 seconds and we must answer
/// every ping, or it drops us after three.
@MainActor
final class RemoteClient {
    enum Update: Equatable {
        /// The TV finished the handshake. `isOn` is its screen state.
        case started(isOn: Bool)
        case volume(TVVolume)
        case currentApp(String)
        case textFieldFocus(TextFieldContext)
    }

    var onUpdate: ((Update) -> Void)?
    var onDisconnect: ((Error) -> Void)?

    private(set) var isOn = false
    private(set) var volume: TVVolume?

    private let connection: TLSConnection
    private let logger = Logger(subsystem: AppConstants.logSubsystem, category: "AndroidTVRemote")

    /// Narrowed to what the TV actually supports when `remote_configure` arrives.
    private var activeFeatures = RemoteFeature.requested
    private var imeCounter: Int32 = 0
    private var imeFieldCounter: Int32 = 0
    private var readTask: Task<Void, Never>?
    private var watchdog: Task<Void, Never>?
    private var startWaiter: CheckedContinuation<Void, Error>?
    private var startTimeout: Task<Void, Never>?
    private var hasStarted = false

    /// - Parameter fingerprint: the TV's certificate fingerprint from pairing. Required:
    ///   a remote session must never trust whatever certificate shows up (STEP2 ground rule).
    init(host: NWEndpoint.Host, fingerprint: Data, identity: ClientIdentity) {
        self.connection = TLSConnection(
            endpoint: .hostPort(host: host, port: NWEndpoint.Port(rawValue: AppConstants.remotePort)!),
            identity: identity,
            pinnedFingerprint: fingerprint
        )
    }

    /// Resolves the Bonjour service and pins the fingerprint stored when this TV was paired.
    static func connecting(
        to tv: DiscoveredTV,
        identity: ClientIdentity,
        store: TVCertificateStore = TVCertificateStore()
    ) async throws -> RemoteClient {
        guard let fingerprint = store.fingerprint(for: tv.name) else { throw RemoteError.notPaired }
        let host = try await TVEndpointResolver.host(for: tv.endpoint)
        return RemoteClient(host: host, fingerprint: fingerprint, identity: identity)
    }

    // MARK: - Lifecycle

    /// Connects and returns once the TV has sent `remote_start`.
    func start() async throws {
        // Hard ceiling on the whole attempt. Closing the connection is what unblocks a
        // `connect()` that is still waiting on the handshake: cancelling the socket drives
        // it to `.cancelled`, which resumes it with an error.
        startTimeout = Task { [weak self] in
            try? await Task.sleep(for: AppConstants.remoteStartTimeout)
            guard !Task.isCancelled, let self else { return }
            self.logger.error("Gave up waiting for the session to open")
            self.connection.close()
            self.finishStart(throwing: TimeoutError())
        }
        defer {
            startTimeout?.cancel()
            startTimeout = nil
        }

        try await connection.connect()
        readTask = Task { [weak self] in await self?.readLoop() }
        resetWatchdog()

        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            startWaiter = continuation
        }
    }

    func close() {
        startTimeout?.cancel()
        startTimeout = nil
        watchdog?.cancel()
        watchdog = nil
        readTask?.cancel()
        readTask = nil
        connection.close()
        finishStart(throwing: TLSConnection.ConnectionError.closed)
    }

    // MARK: - Commands

    /// A normal key press.
    func press(_ keyCode: Remote_RemoteKeyCode) async throws {
        try await send(keyCode, direction: .short)
    }

    /// Start of a held key; the TV keeps repeating it until `endLongPress`.
    /// This is how volume ramps up while a button stays down.
    func beginLongPress(_ keyCode: Remote_RemoteKeyCode) async throws {
        try await send(keyCode, direction: .startLong)
    }

    func endLongPress(_ keyCode: Remote_RemoteKeyCode) async throws {
        try await send(keyCode, direction: .endLong)
    }

    func launchApp(_ link: String) async throws {
        var message = Remote_RemoteMessage()
        message.remoteAppLinkLaunchRequest.appLink = link
        try await transmit(message)
    }

    /// Sends text into the TV's active input method via `remote_ime_batch_edit`.
    func sendText(_ text: String) async throws {
        guard !text.isEmpty else { return }
        guard activeFeatures.contains(.ime) else { throw RemoteError.imeUnsupported }
        let message = Self.makeTextMessage(
            text,
            imeCounter: imeCounter,
            fieldCounter: imeFieldCounter
        )
        try await transmit(message)
    }

    nonisolated static func makeTextMessage(
        _ text: String,
        imeCounter: Int32,
        fieldCounter: Int32
    ) -> Remote_RemoteMessage {
        let position = Int32(max(0, text.utf16.count - 1))
        var imeObject = Remote_RemoteImeObject()
        imeObject.start = position
        imeObject.end = position
        imeObject.value = text

        var editInfo = Remote_RemoteEditInfo()
        editInfo.insert = 1
        editInfo.textFieldStatus = imeObject

        var message = Remote_RemoteMessage()
        message.remoteImeBatchEdit.imeCounter = imeCounter
        message.remoteImeBatchEdit.fieldCounter = fieldCounter
        message.remoteImeBatchEdit.editInfo = [editInfo]
        return message
    }

    private func send(_ keyCode: Remote_RemoteKeyCode, direction: Remote_RemoteDirection) async throws {
        guard activeFeatures.contains(.key) else { throw RemoteError.keysUnsupported }
        var message = Remote_RemoteMessage()
        message.remoteKeyInject.keyCode = keyCode
        message.remoteKeyInject.direction = direction
        try await transmit(message)
    }

    private func transmit(_ message: Remote_RemoteMessage) async throws {
        try await connection.send(message)
        resetWatchdog()
    }

    // MARK: - Receiving

    private func readLoop() async {
        do {
            while !Task.isCancelled {
                let message = try await connection.receive(Remote_RemoteMessage.self)
                resetWatchdog()
                try await handle(message)
            }
        } catch {
            guard !Task.isCancelled else { return }
            logger.error("Remote session ended: \(error.localizedDescription, privacy: .public)")
            finishStart(throwing: error)
            onDisconnect?(error)
        }
    }

    /// Mirrors the reference's single-branch dispatch: at most one field is answered per
    /// message, and a reply only goes out if the branch filled one in.
    private func handle(_ message: Remote_RemoteMessage) async throws {
        var reply = Remote_RemoteMessage()

        if message.hasRemoteConfigure {
            negotiate(message.remoteConfigure, into: &reply)
        } else if message.hasRemoteSetActive {
            reply.remoteSetActive.active = activeFeatures.rawValue
        } else if message.hasRemoteImeKeyInject {
            let inject = message.remoteImeKeyInject
            onUpdate?(.currentApp(inject.appInfo.appPackage))
            if inject.hasTextFieldStatus {
                let status = inject.textFieldStatus
                imeFieldCounter = status.counterField
                onUpdate?(.textFieldFocus(TextFieldContext(label: status.label, value: status.value)))
            }
        } else if message.hasRemoteImeBatchEdit {
            imeCounter = message.remoteImeBatchEdit.imeCounter
            imeFieldCounter = message.remoteImeBatchEdit.fieldCounter
        } else if message.hasRemoteImeShowRequest {
            let status = message.remoteImeShowRequest.remoteTextFieldStatus
            imeFieldCounter = status.counterField
            onUpdate?(.textFieldFocus(TextFieldContext(label: status.label, value: status.value)))
        } else if message.hasRemoteSetVolumeLevel {
            let level = message.remoteSetVolumeLevel
            let value = TVVolume(
                level: Int(level.volumeLevel),
                max: Int(level.volumeMax),
                isMuted: level.volumeMuted
            )
            volume = value
            onUpdate?(.volume(value))
        } else if message.hasRemoteStart {
            isOn = message.remoteStart.started
            onUpdate?(.started(isOn: isOn))
            finishStart(throwing: nil)
        } else if message.hasRemotePingRequest {
            reply.remotePingResponse.val1 = message.remotePingRequest.val1
        } else if message.hasRemoteError {
            logger.error("TV reported an error: \(String(describing: message.remoteError), privacy: .public)")
        }

        guard reply != Remote_RemoteMessage() else { return }
        try await transmit(reply)
    }

    /// Keeps only the features both sides support, then reports ours back.
    private func negotiate(_ configure: Remote_RemoteConfigure, into reply: inout Remote_RemoteMessage) {
        let supported = RemoteFeature(rawValue: configure.code1)
        activeFeatures.formIntersection(supported)

        if !activeFeatures.contains(.key) {
            logger.error("TV does not support key injection; \(L10n.Pairing.errorKeysUnsupported, privacy: .public)")
        }

        reply.remoteConfigure.code1 = activeFeatures.rawValue
        reply.remoteConfigure.deviceInfo.unknown1 = AppConstants.remoteDeviceInfoUnknown1
        reply.remoteConfigure.deviceInfo.unknown2 = AppConstants.remoteDeviceInfoUnknown2
        reply.remoteConfigure.deviceInfo.packageName = AppConstants.pairingServiceName
        reply.remoteConfigure.deviceInfo.appVersion = AppConstants.remoteAppVersion
    }

    // MARK: - Watchdog

    /// Unlike the reference, silence does not mean "disconnect because we are idle": the TV's
    /// own pings keep resetting this, so it only fires when the TV really stopped talking.
    private func resetWatchdog() {
        watchdog?.cancel()
        watchdog = Task { [weak self] in
            try? await Task.sleep(for: AppConstants.remoteIdleTimeout)
            guard !Task.isCancelled, let self else { return }
            self.logger.error("No message from the TV within the idle timeout; closing")
            let error = TLSConnection.ConnectionError.closed
            self.connection.close()
            self.finishStart(throwing: error)
            self.onDisconnect?(error)
        }
    }

    /// Resumes `start()` exactly once, whichever happens first: `remote_start` or a failure.
    private func finishStart(throwing error: Error?) {
        guard let waiter = startWaiter else {
            if error == nil { hasStarted = true }
            return
        }
        startWaiter = nil
        if let error, !hasStarted {
            waiter.resume(throwing: error)
        } else {
            hasStarted = true
            waiter.resume()
        }
    }
}
