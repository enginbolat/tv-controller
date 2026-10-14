import Foundation
import Network
import OSLog

/// An Android TV found on the local network.
struct DiscoveredTV: Identifiable, Equatable {
    let name: String
    let endpoint: NWEndpoint

    var id: String { name }
}

/// Browses for `_androidtvremote2._tcp` services, the type the reference library uses
/// (`reference/androidtvremote2/src/demo.py`: `services = ["_androidtvremote2._tcp.local."]`).
@MainActor
@Observable
final class TVDiscovery {
    private(set) var tvs: [DiscoveredTV] = []
    private(set) var isBrowsing = false

    private var browser: NWBrowser?
    private let logger = Logger(subsystem: AppConstants.logSubsystem, category: "AndroidTVRemote")

    func start() {
        guard browser == nil else { return }

        let descriptor = NWBrowser.Descriptor.bonjour(
            type: AppConstants.bonjourServiceType,
            domain: nil
        )
        let browser = NWBrowser(for: descriptor, using: .tcp)

        browser.stateUpdateHandler = { [weak self] state in
            guard let self else { return }
            Task { @MainActor in self.handle(state) }
        }
        browser.browseResultsChangedHandler = { [weak self] results, _ in
            guard let self else { return }
            Task { @MainActor in self.handle(results) }
        }

        self.browser = browser
        browser.start(queue: .main)
    }

    func stop() {
        browser?.cancel()
        browser = nil
        isBrowsing = false
        tvs = []
    }

    private func handle(_ state: NWBrowser.State) {
        switch state {
        case .ready:
            isBrowsing = true
            logger.debug("Browsing for \(AppConstants.bonjourServiceType, privacy: .public)")
        case .failed(let error):
            isBrowsing = false
            logger.error("Browser failed: \(error.localizedDescription, privacy: .public)")
            stop()
        case .cancelled:
            isBrowsing = false
        default:
            break
        }
    }

    private func handle(_ results: Set<NWBrowser.Result>) {
        tvs = results
            .compactMap { result in
                guard case .service(let name, _, _, _) = result.endpoint else { return nil }
                return DiscoveredTV(name: name, endpoint: result.endpoint)
            }
            .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }

        logger.debug("Found \(self.tvs.count) TV(s): \(self.tvs.map(\.name).joined(separator: ", "), privacy: .public)")
    }
}
