import Foundation

enum PowerState: String, Equatable {
    case on
    case off

    var toggled: PowerState { self == .on ? .off : .on }
}

struct CursorDelta: Equatable {
    let x: Double
    let y: Double
}

/// Everything the UI is allowed to ask of a TV, plus the stream it reports back on.
protocol TVControlling {
    var connection: ConnectionState { get }

    /// Every event the TV reports: acknowledged keys, volume changes, text field focus.
    func events() -> AsyncStream<TVEvent>

    func setPower(_ state: PowerState) async throws
    func sendKey(_ key: RemoteKey) async throws
    func beginLongPress(_ key: RemoteKey) async throws
    func endLongPress(_ key: RemoteKey) async throws
    func setVolume(_ value: Int) async throws
    func sendText(_ text: String) async throws
    func moveCursor(_ delta: CursorDelta) async throws
    func tapCursor() async throws
    func launch(_ app: TVApp) async throws
    func getApps() async throws -> [TVApp]
}

extension TVControlling {
    func beginLongPress(_ key: RemoteKey) async throws {
        try await sendKey(key)
    }

    func endLongPress(_ key: RemoteKey) async throws {}
}

enum TVControlError: LocalizedError {
    case notConnected
    case volumeOutOfRange(Int)
    case appNotLaunchable(String)

    var errorDescription: String? {
        switch self {
        case .notConnected:
            return L10n.Error.notConnected
        case .volumeOutOfRange(let value):
            return L10n.Error.volumeOutOfRange(value)
        case .appNotLaunchable(let name):
            return L10n.Error.appNotLaunchable(name)
        }
    }
}
