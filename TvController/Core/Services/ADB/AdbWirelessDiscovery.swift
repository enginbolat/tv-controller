import Foundation
import Network

/// Discovers Android 11+ wireless debugging Bonjour services (`_adb-tls-pairing._tcp`
/// and `_adb-tls-connect._tcp`) and resolves them to an IP + port.
@MainActor
enum AdbWirelessDiscovery {
    struct ResolvedService: Equatable {
        let name: String
        let host: NWEndpoint.Host
        let port: NWEndpoint.Port
    }

    /// Finds the first matching wireless debugging service advertised on the local network.
    /// When `preferredHost` is provided, a service resolving to that IP is returned immediately.
    static func findService(
        type: String,
        preferredHost: NWEndpoint.Host? = nil,
        timeout: Duration
    ) async -> ResolvedService? {
        await withTaskGroup(of: ResolvedService?.self) { group in
            group.addTask { @MainActor in
                await browseAndResolve(type: type, preferredHost: preferredHost)
            }
            group.addTask {
                try? await Task.sleep(for: timeout)
                return nil
            }
            let result = await group.next() ?? nil
            group.cancelAll()
            return result
        }
    }

    private static func browseAndResolve(
        type: String,
        preferredHost: NWEndpoint.Host?
    ) async -> ResolvedService? {
        let descriptor = NWBrowser.Descriptor.bonjour(type: type, domain: nil)
        let browser = NWBrowser(for: descriptor, using: .tcp)
        defer { browser.cancel() }

        let stream = AsyncStream<NWEndpoint> { continuation in
            browser.browseResultsChangedHandler = { results, _ in
                for result in results {
                    continuation.yield(result.endpoint)
                }
            }
            browser.stateUpdateHandler = { state in
                if case .failed = state { continuation.finish() }
            }
            browser.start(queue: .main)
        }

        var fallback: ResolvedService?
        for await endpoint in stream {
            if Task.isCancelled { break }
            guard let resolved = await resolve(endpoint) else { continue }
            if let preferredHost,
               let preferredText = preferredHost.addressText,
               resolved.host.addressText == preferredText {
                return resolved
            }
            if preferredHost == nil {
                return resolved
            }
            fallback = fallback ?? resolved
        }
        return fallback
    }

    private static func resolve(_ endpoint: NWEndpoint) async -> ResolvedService? {
        let name: String
        if case .service(let serviceName, _, _, _) = endpoint {
            name = serviceName
        } else {
            name = ""
        }

        return await withCheckedContinuation { continuation in
            let connection = NWConnection(to: endpoint, using: .tcp)
            var resumed = false
            let finish: (ResolvedService?) -> Void = { value in
                guard !resumed else { return }
                resumed = true
                connection.cancel()
                continuation.resume(returning: value)
            }

            connection.stateUpdateHandler = { state in
                switch state {
                case .ready:
                    if let remote = connection.currentPath?.remoteEndpoint,
                       case .hostPort(let host, let port) = remote {
                        finish(ResolvedService(name: name, host: host, port: port))
                    } else {
                        finish(nil)
                    }
                case .failed, .cancelled:
                    finish(nil)
                default:
                    break
                }
            }
            connection.start(queue: .main)
        }
    }
}
