import Foundation

enum ConnectionState: Equatable {
    case disconnected
    case connecting
    case connected

    var isConnected: Bool { self == .connected }

    var title: String {
        switch self {
        case .disconnected: return L10n.Remote.disconnected
        case .connecting: return L10n.Remote.connecting
        case .connected: return L10n.Remote.connected
        }
    }
}
