import SwiftUI

/// In-memory TV used for previews and development. Prints every command and echoes it back on `events()`.
final class MockTVController: TVControlling {
    private(set) var connection: ConnectionState = .connected

    private var continuations: [UUID: AsyncStream<TVEvent>.Continuation] = [:]
    private var power: PowerState = .on
    private var volume = AppConstants.defaultVolume
    private let latency: Duration

    init(latency: Duration = AppConstants.mockLatency) {
        self.latency = latency
    }

    func events() -> AsyncStream<TVEvent> {
        let id = UUID()
        return AsyncStream { continuation in
            continuations[id] = continuation
            continuation.onTermination = { [weak self] _ in
                guard let self else { return }
                Task { @MainActor in self.continuations[id] = nil }
            }

            // Replay the current level like a real TV does, so previews start out truthful.
            continuation.yield(TVEvent(payload: .volume(volume)))
        }
    }

    private func emit(_ payload: TVEvent.Payload) async {
        try? await Task.sleep(for: latency)
        let event = TVEvent(payload: payload)
        #if DEBUG
        print("[MockTV] \(payload.description)")
        #endif
        for continuation in continuations.values {
            continuation.yield(event)
        }
    }

    func setPower(_ state: PowerState) async throws {
        power = state
        connection = state == .on ? .connected : .disconnected
        await emit(.power(state))
    }

    func sendKey(_ key: RemoteKey) async throws {
        guard power == .on || key == .power else { throw TVControlError.notConnected }
        await emit(.key(key))

        // A real TV answers a volume key with its new level; do the same so previews behave.
        switch key {
        case .volumeUp, .volumeDown:
            let step = key == .volumeUp ? AppConstants.volumeStep : -AppConstants.volumeStep
            volume = min(AppConstants.maxVolume, max(AppConstants.minVolume, volume + step))
            await emit(.volume(volume))
        default:
            break
        }
    }

    func setVolume(_ value: Int) async throws {
        guard (AppConstants.minVolume...AppConstants.maxVolume).contains(value) else {
            throw TVControlError.volumeOutOfRange(value)
        }
        volume = value
        await emit(.volume(value))
    }

    func sendText(_ text: String) async throws {
        await emit(.text(text))
    }

    func moveCursor(_ delta: CursorDelta) async throws {
        await emit(.command(.moveCursor))
    }

    func tapCursor() async throws {
        await emit(.command(.tapCursor))
    }

    func launch(_ app: TVApp) async throws {
        await emit(.launchApp(app.name))
    }

    func getApps() async throws -> [TVApp] {
        try? await Task.sleep(for: latency)
        return MockTVController.sampleApps
    }

    static var sampleApps: [TVApp] {
        let names = ["YouTube", "Netflix", "Spotify", "Prime Video", "Apple TV", "Disney+",
                     "Jellyfin", L10n.Apps.browser, L10n.Apps.files, L10n.Apps.gallery,
                     L10n.Apps.settings, "Play Store"]
        let tints = ["3A2A22", "22303F", "2B3A2C", "382640", "3A3324", "24353A",
                     "2A3D41", "2E3A18", "243337", "2B2E21", "3F2D24", "282F39"]
        return names.enumerated().map { index, name in
            TVApp(name: name, tint: Color(hex: tints[index % tints.count]))
        }
    }
}
