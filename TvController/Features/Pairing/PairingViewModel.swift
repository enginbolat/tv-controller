import Foundation
import OSLog

/// Drives the pairing flow: browse for TVs, run the handshake until the TV shows its code,
/// then send the code the user typed. On success the TV's fingerprint is in the keychain
/// and `onPaired` hands the TV to whoever opened this screen.
@MainActor
@Observable
final class PairingViewModel {
    /// The TV travels with the step because every stage after selection needs its name.
    enum Step: Equatable {
        case selectingTV
        case connecting(DiscoveredTV)
        case enteringCode(DiscoveredTV)
        case paired(DiscoveredTV)
    }

    private static let codeLength = Int(AppConstants.pairingCodeSymbolLength)

    private let discovery: TVDiscovery
    private let store: TVCertificateStore
    private let makeClient: (DiscoveredTV) async throws -> PairingClient
    private let onPaired: (DiscoveredTV) -> Void
    private var client: PairingClient?
    private let logger = Logger(subsystem: AppConstants.logSubsystem, category: "AndroidTVRemote")

    private(set) var step: Step = .selectingTV
    private(set) var isWorking = false
    var code = ""
    var errorMessage: String?

    var tvs: [DiscoveredTV] { discovery.tvs }
    var isSearching: Bool { discovery.isBrowsing }

    /// Shown in place of the list.
    var emptyMessage: String {
        isSearching ? L10n.Pairing.searching : L10n.Pairing.noTVs
    }
    var canSubmitCode: Bool { code.count == Self.codeLength && !isWorking }

    /// Defaults are built here rather than in the parameter list: default expressions are
    /// evaluated in a nonisolated context, and both of these touch main-actor types.
    init(
        discovery: TVDiscovery? = nil,
        store: TVCertificateStore = TVCertificateStore(),
        makeClient: ((DiscoveredTV) async throws -> PairingClient)? = nil,
        onPaired: @escaping (DiscoveredTV) -> Void = { _ in }
    ) {
        self.discovery = discovery ?? TVDiscovery()
        self.store = store
        self.makeClient = makeClient ?? PairingViewModel.liveClient
        self.onPaired = onPaired
    }

    /// The real client: resolves the service to a host, then opens the pairing port.
    static func liveClient(for tv: DiscoveredTV) async throws -> PairingClient {
        try await PairingClient.connecting(to: tv, identity: try ClientIdentity.loadFromBundle())
    }

    // MARK: - Intents

    func startSearching() {
        discovery.start()
    }

    func stopSearching() {
        discovery.stop()
    }

    func select(_ tv: DiscoveredTV) {
        guard !isWorking else { return }
        code = ""

        // Already paired: the fingerprint is in the keychain, so there is nothing to
        // confirm. Pairing again would only make the TV draw a pointless new code.
        if store.fingerprint(for: tv.name) != nil {
            step = .paired(tv)
            onPaired(tv)
            return
        }

        step = .connecting(tv)

        perform {
            let client = try await self.makeClient(tv)
            self.client = client
            try await client.startPairing()
            self.step = .enteringCode(tv)
        } onFailure: {
            self.reset()
        }
    }

    func submitCode() {
        guard case .enteringCode(let tv) = step, canSubmitCode, let client else { return }

        perform {
            try await client.finishPairing(code: self.code)
            self.client = nil
            self.step = .paired(tv)
            self.onPaired(tv)
        } onFailure: {
            // A rejected code also ends the connection, and the TV draws a new code next
            // time, so there is nothing to retype into: start the attempt over.
            self.reset()
        }
    }

    /// Keeps the field to the alphabet and length the TV uses.
    func updateCode(_ raw: String) {
        let allowed = raw.uppercased().filter { AppConstants.pairingCodeAlphabet.contains($0) }
        code = String(allowed.prefix(Self.codeLength))
    }

    func cancel() {
        reset()
    }

    func dismissError() {
        errorMessage = nil
    }

    // MARK: - Helpers

    private func reset() {
        client?.cancel()
        client = nil
        code = ""
        step = .selectingTV
    }

    private func perform(
        _ work: @escaping () async throws -> Void,
        onFailure: @escaping () -> Void = {}
    ) {
        isWorking = true
        Task { @MainActor in
            do {
                try await work()
            } catch {
                logger.error("Pairing failed: \(error.localizedDescription, privacy: .public)")
                errorMessage = error.localizedDescription
                onFailure()
            }
            isWorking = false
        }
    }
}
