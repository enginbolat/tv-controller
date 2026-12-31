import Foundation

enum RemoteMode: String, CaseIterable, Identifiable {
    case keys
    case touchpad
    case apps

    var id: String { rawValue }

    var title: String {
        switch self {
        case .keys: return L10n.Modes.keys
        case .touchpad: return L10n.Modes.touchpad
        case .apps: return L10n.Modes.apps
        }
    }
}

enum Direction {
    case up, down, left, right

    var key: RemoteKey {
        switch self {
        case .up: return .up
        case .down: return .down
        case .left: return .left
        case .right: return .right
        }
    }

    var title: String {
        switch self {
        case .up: return L10n.Remote.up
        case .down: return L10n.Remote.down
        case .left: return L10n.Remote.left
        case .right: return L10n.Remote.right
        }
    }
}

@MainActor
@Observable
final class RemoteViewModel {
    private let tv: TVControlling

    var mode: RemoteMode = .keys
    var connection: ConnectionState
    /// `nil` until the TV reports its level. Inventing a starting number would show a value
    /// the TV never sent, and the TV owns the scale.
    var volume: Int?
    var isMuted = false
    var currentAppName: String?
    var textFieldContext: TextFieldContext = .none
    var draftText = ""
    var errorMessage: String?

    let roomName = L10n.Remote.room
    let tvName: String

    var isConnected: Bool { connection.isConnected }
    /// What the volume readout shows: the TV's level, "sessiz", or a placeholder while
    /// the TV has not said anything yet.
    var volumeText: String {
        if isMuted { return L10n.Remote.muted }
        guard let volume else { return L10n.Remote.volumeUnknown }
        return "\(volume)"
    }
    var canSendText: Bool { !draftText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    init(tv: TVControlling, tvName: String = L10n.Remote.tvName) {
        self.tv = tv
        self.tvName = tvName
        self.connection = tv.connection
    }

    /// Started by the View's `.task`; keeps running for the lifetime of the screen.
    func observe() async {
        for await event in tv.events() {
            apply(event)
        }
    }

    private func apply(_ event: TVEvent) {
        switch event.payload {
        case .volume(let value):
            volume = value
            if value > AppConstants.minVolume { isMuted = false }
        case .power(let state):
            connection = state == .on ? .connected : .disconnected
        case .key(.mute):
            isMuted.toggle()
        case .textFieldFocus(let context):
            textFieldContext = context
        case .currentApp(let package):
            currentAppName = KnownTVApps.displayName(forPackage: package)
        case .key, .command, .text, .launchApp:
            break
        }
    }

    // MARK: - Intents

    func togglePower() {
        let next: PowerState = isConnected ? .off : .on
        perform { [tv] in try await tv.setPower(next) }
    }

    func press(_ direction: Direction) {
        press(direction.key)
    }

    func press(_ key: RemoteKey) {
        perform { [tv] in try await tv.sendKey(key) }
    }

    func beginLongPress(_ direction: Direction) {
        beginLongPress(direction.key)
    }

    func endLongPress(_ direction: Direction) {
        endLongPress(direction.key)
    }

    func beginLongPress(_ key: RemoteKey) {
        perform { [tv] in try await tv.beginLongPress(key) }
    }

    func endLongPress(_ key: RemoteKey) {
        perform { [tv] in try await tv.endLongPress(key) }
    }

    /// The TV owns the volume scale and only accepts steps, so send a key and let the TV
    /// report the level it landed on. Targeting an absolute number would fight its scale.
    func changeVolume(by increment: Int) {
        press(increment > 0 ? .volumeUp : .volumeDown)
    }

    func toggleMute() {
        press(.mute)
    }

    func submitText() {
        let text = draftText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        perform { [tv] in try await tv.sendText(text) } onSuccess: { [weak self] in
            self?.draftText = ""
        }
    }

    func dismissError() {
        errorMessage = nil
    }

    // MARK: - Helpers

    private func perform(
        _ work: @escaping () async throws -> Void,
        onSuccess: (() -> Void)? = nil
    ) {
        Task { @MainActor in
            do {
                try await work()
                onSuccess?()
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
}
