import Foundation
import Network
import OSLog

/// `TVControlling` backed by a real Android TV.
///
/// Keys and volume go over the remote protocol. Pointer, apps and text are not part of
/// Step 2: they stay on the mock in previews and only log here.
@MainActor
@Observable
final class AndroidTVController: TVControlling {
    private(set) var connection: ConnectionState = .disconnected

    private let identity: ClientIdentity
    private let store: TVCertificateStore
    private let discovery: TVDiscovery
    private let logger = Logger(subsystem: AppConstants.logSubsystem, category: "AndroidTVRemote")

    private var client: RemoteClient?
    /// Address from the last successful session, to skip discovery on reconnect. Keyed by
    /// name: after switching TVs the old address must not be reused.
    private var cachedHost: (tvName: String, host: NWEndpoint.Host)?
    private var continuations: [UUID: AsyncStream<TVEvent>.Continuation] = [:]
    /// The TV's own volume scale, learned from the first `remote_set_volume_level`.
    private var volume: TVVolume?
    private var currentApp: String?

    init(
        identity: ClientIdentity,
        store: TVCertificateStore = TVCertificateStore(),
        discovery: TVDiscovery? = nil
    ) {
        self.identity = identity
        self.store = store
        self.discovery = discovery ?? TVDiscovery()
    }

    // MARK: - Session

    /// Finds the paired TV on the network and opens a remote session.
    func connect(to tvName: String) async throws {
        guard connection == .disconnected else { return }
        // A previous session may still be holding a socket the TV has already dropped.
        client?.close()
        client = nil
        connection = .connecting

        do {
            do {
                try await openSession(with: tvName)
            } catch where cachedHost?.tvName == tvName {
                // The remembered address can go stale after a DHCP lease change, so pay for
                // discovery once more before telling the user it failed. Forget it as well,
                // or the retry would just try the same dead address again.
                logger.info("Known address did not work; rediscovering \(tvName, privacy: .public)")
                cachedHost = nil
                Self.forgetHost(for: tvName)
                try await openSession(with: tvName)
            }
            connection = .connected
            logger.info("Remote session open with \(tvName, privacy: .public)")
        } catch {
            connection = .disconnected
            client = nil
            throw error
        }
    }

    private func openSession(with tvName: String) async throws {
        let client = try await makeClient(for: tvName)
        client.onUpdate = { [weak self] update in self?.apply(update) }
        client.onDisconnect = { [weak self] _ in self?.handleDisconnect() }
        self.client = client
        try await client.start()
    }

    /// Reuses the address resolved for the last session: returning from the background
    /// should not pay for Bonjour discovery all over again.
    private func makeClient(for tvName: String) async throws -> RemoteClient {
        guard let fingerprint = store.fingerprint(for: tvName) else { throw RemoteError.notPaired }

        if let cachedHost, cachedHost.tvName == tvName {
            return RemoteClient(host: cachedHost.host, fingerprint: fingerprint, identity: identity)
        }

        // A TV in standby can stop advertising over Bonjour while still accepting
        // connections, so try the address it last answered on before browsing for it.
        if let remembered = Self.rememberedHost(for: tvName) {
            logger.info("Trying the remembered address for \(tvName, privacy: .public)")
            cachedHost = (tvName, remembered)
            return RemoteClient(host: remembered, fingerprint: fingerprint, identity: identity)
        }

        let tv = try await findTV(named: tvName)
        let host = try await TVEndpointResolver.host(for: tv.endpoint)
        cachedHost = (tvName, host)
        Self.remember(host, for: tvName)
        return RemoteClient(host: host, fingerprint: fingerprint, identity: identity)
    }

    func disconnect() {
        guard client != nil else { return }
        client?.close()
        client = nil
        connection = .disconnected
        // Tell the screen too, or the pill keeps claiming we are connected.
        emit(.power(.off))
    }

    /// Drops the session, stored fingerprint, and remembered IP so the next tap pairs fresh.
    func forget(_ tvName: String) {
        disconnect()
        if !tvName.isEmpty {
            store.forget(tvName)
            Self.forgetHost(for: tvName)
        }
        if cachedHost?.tvName == tvName {
            cachedHost = nil
        }
    }

    /// Browsing is asynchronous and the service may not be up yet, so wait for the name
    /// to appear rather than taking whatever the first callback happens to hold.
    private func findTV(named name: String) async throws -> DiscoveredTV {
        discovery.start()
        let deadline = ContinuousClock.now.advanced(by: AppConstants.discoveryTimeout)

        while ContinuousClock.now < deadline {
            if let tv = discovery.tvs.first(where: { $0.name == name }) { return tv }
            try await Task.sleep(for: AppConstants.discoveryPollInterval)
        }
        throw TVEndpointResolver.ResolveError.unresolved
    }

    private func apply(_ update: RemoteClient.Update) {
        switch update {
        case .started(let isOn):
            emit(.power(isOn ? .on : .off))
        case .volume(let value):
            let wasMuted = volume?.isMuted ?? false
            volume = value
            emit(.volume(value.level))
            // The contract has no "muted" payload, and the screen toggles mute off a key
            // event, so mirror one whenever the TV's own mute state actually flips.
            if wasMuted != value.isMuted {
                emit(.key(.mute))
            }
        case .currentApp(let package):
            currentApp = package
            emit(.currentApp(package))
        case .textFieldFocus(let context):
            emit(.textFieldFocus(context))
        }
    }

    private func handleDisconnect() {
        connection = .disconnected
        client = nil
        emit(.power(.off))
    }

    // MARK: - TVControlling

    func events() -> AsyncStream<TVEvent> {
        let id = UUID()
        return AsyncStream { continuation in
            continuations[id] = continuation
            continuation.onTermination = { [weak self] _ in
                guard let self else { return }
                Task { @MainActor in self.continuations[id] = nil }
            }

            // The TV reports its volume right after the handshake, which can land before the
            // screen subscribes. Without this replay that value is lost until the next
            // change, and the screen shows a number the TV never sent.
            if let volume {
                continuation.yield(TVEvent(payload: .volume(volume.level)))
                if volume.isMuted {
                    continuation.yield(TVEvent(payload: .key(.mute)))
                }
            }
            if let currentApp {
                continuation.yield(TVEvent(payload: .currentApp(currentApp)))
            }
        }
    }

    func setPower(_ state: PowerState) async throws {
        // The TV only has a toggle, so asking for the state it is already in would flip it.
        guard let client else { throw TVControlError.notConnected }
        guard client.isOn != (state == .on) else { return }
        try await client.press(RemoteKey.power.keyCode)
    }

    func sendKey(_ key: RemoteKey) async throws {
        guard let client else { throw TVControlError.notConnected }
        try await client.press(key.keyCode)
    }

    func beginLongPress(_ key: RemoteKey) async throws {
        guard let client else { throw TVControlError.notConnected }
        try await client.beginLongPress(key.keyCode)
    }

    func endLongPress(_ key: RemoteKey) async throws {
        guard let client else { throw TVControlError.notConnected }
        try await client.endLongPress(key.keyCode)
    }

    /// The protocol has no "set volume to N": the TV owns the scale and only accepts
    /// up/down steps, so walk there one key press at a time.
    func setVolume(_ value: Int) async throws {
        guard let client else { throw TVControlError.notConnected }
        guard let volume else { throw TVControlError.notConnected }
        guard (AppConstants.minVolume...volume.max).contains(value) else {
            throw TVControlError.volumeOutOfRange(value)
        }

        let steps = min(abs(value - volume.level), AppConstants.maxVolumeSteps)
        let key: RemoteKey = value > volume.level ? .volumeUp : .volumeDown
        for _ in 0..<steps {
            try await client.press(key.keyCode)
        }
    }

    func sendText(_ text: String) async throws {
        guard let client else { throw TVControlError.notConnected }
        try await client.sendText(text)
    }

    func moveCursor(_ delta: CursorDelta) async throws {
        logNotSupported("moveCursor")
    }

    func tapCursor() async throws {
        logNotSupported("tapCursor")
    }

    func launch(_ app: TVApp) async throws {
        guard let client else { throw TVControlError.notConnected }
        guard let appLink = app.appLink else { throw TVControlError.appNotLaunchable(app.name) }
        try await client.launchApp(appLink)
    }

    /// A fixed catalogue: the protocol cannot report what is installed. See `KnownTVApps`.
    func getApps() async throws -> [TVApp] {
        KnownTVApps.all
    }

    // MARK: - Helpers

    private func emit(_ payload: TVEvent.Payload) {
        let event = TVEvent(payload: payload)
        for continuation in continuations.values {
            continuation.yield(event)
        }
    }

    // MARK: - Remembered address

    private static func key(for tvName: String) -> String {
        AppConstants.lastKnownHostKeyPrefix + tvName
    }

    private static func rememberedHost(for tvName: String) -> NWEndpoint.Host? {
        guard let text = UserDefaults.standard.string(forKey: key(for: tvName)) else { return nil }
        return NWEndpoint.Host(text)
    }

    private static func remember(_ host: NWEndpoint.Host, for tvName: String) {
        guard let text = host.addressText else { return }
        UserDefaults.standard.set(text, forKey: key(for: tvName))
    }

    private static func forgetHost(for tvName: String) {
        UserDefaults.standard.removeObject(forKey: key(for: tvName))
    }

    private func logNotSupported(_ operation: String) {
        logger.notice("\(operation, privacy: .public): not supported yet")
    }
}
