#if !APP_STORE_BUILD
import Foundation
import Network
import OSLog

/// `ApkManaging` over a real ADB connection.
///
/// Holds one connection open across operations, since every reconnect costs a handshake and
/// the TV only shows its authorisation dialog for a key it does not yet trust.
@MainActor
@Observable
final class AdbApkManager: ApkManaging {
    /// Mirrors the connection so the UI can say "go and accept the dialog on your TV".
    private(set) var connectionState: AdbConnection.State = .idle

    private let tvName: String
    private let discovery: TVDiscovery
    private var key: AdbKey?
    private var host: NWEndpoint.Host?
    private var connection: AdbConnection?
    private let logger = Logger(subsystem: AppConstants.logSubsystem, category: AdbConstants.logCategory)

    init(tvName: String, discovery: TVDiscovery? = nil) {
        self.tvName = tvName
        self.discovery = discovery ?? TVDiscovery()
    }

    /// Finds the TV by the name it advertises and resolves it to an address.
    ///
    /// `AndroidTVController` does the same thing for the remote protocol, but keeps its
    /// resolution private and caches it under its own key. Rather than reach into that,
    /// this resolves independently through the shared discovery and resolver; the address
    /// is then held for the lifetime of this object.
    ///
    /// The Bonjour service advertises the remote port, 6466. `adbd` listens on 5555 and is
    /// never advertised, so only the host is taken from discovery.
    private func resolvedHost() async throws -> NWEndpoint.Host {
        if let host { return host }

        discovery.start()
        let deadline = ContinuousClock.now.advanced(by: AppConstants.discoveryTimeout)
        while ContinuousClock.now < deadline {
            if let tv = discovery.tvs.first(where: { $0.name == tvName }) {
                let resolved = try await TVEndpointResolver.host(for: tv.endpoint)
                host = resolved
                return resolved
            }
            try await Task.sleep(for: AppConstants.discoveryPollInterval)
        }
        throw TVEndpointResolver.ResolveError.unresolved
    }

    func disconnect() {
        connection?.close()
        connection = nil
        connectionState = .idle
    }

    // MARK: - ApkManaging

    func installedPackages() async throws -> [InstalledPackage] {
        try await service().installedPackages().map(InstalledPackage.init)
    }

    func install(apkAt url: URL, progress: @escaping (Double) -> Void) async throws {
        // A picked file is security scoped; access has to be held for the whole push.
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }

        try await service().install(apkAt: url, progress: progress)
    }

    func uninstall(_ package: InstalledPackage) async throws {
        try await service().uninstall(package: package.packageName)
    }

    func pairWireless(code: String) async throws {
        let preferredHost = try? await resolvedHost()
        guard let service = await AdbWirelessDiscovery.findService(
            type: AdbConstants.tlsPairingService,
            preferredHost: preferredHost,
            timeout: AdbConstants.pairingTimeout
        ) else {
            throw AdbPairingClient.PairingError.serviceNotFound
        }

        let key = try self.key ?? AdbKey.loadOrCreate()
        self.key = key
        let pairingClient = AdbPairingClient(host: service.host, port: service.port, key: key)
        try await pairingClient.pair(code: code)
        disconnect()
    }

    // MARK: - Connection

    private func service() async throws -> AdbPackageService {
        AdbPackageService(connection: try await connected())
    }

    private func connected() async throws -> AdbConnection {
        if let connection, case .connected = connection.state { return connection }

        let key = try self.key ?? AdbKey.loadOrCreate()
        self.key = key

        let preferredHost = try? await resolvedHost()
        let connection: AdbConnection
        if let tlsService = await AdbWirelessDiscovery.findService(
            type: AdbConstants.tlsConnectService,
            preferredHost: preferredHost,
            timeout: AdbConstants.tlsDiscoveryTimeout
        ) {
            logger.info("Connecting to wireless ADB over TLS on port \(tlsService.port.rawValue, privacy: .public)")
            connection = AdbConnection(
                host: tlsService.host,
                port: tlsService.port,
                key: key,
                tlsIdentity: try key.tlsIdentity()
            )
        } else {
            connection = AdbConnection(host: try await resolvedHost(), key: key)
        }
        self.connection = connection

        let watcher = Task { @MainActor [weak self] in
            while !Task.isCancelled {
                self?.connectionState = connection.state
                try? await Task.sleep(for: .milliseconds(100))
            }
        }
        defer { watcher.cancel() }

        try await connection.connect()
        connectionState = connection.state
        return connection
    }
}
#endif
