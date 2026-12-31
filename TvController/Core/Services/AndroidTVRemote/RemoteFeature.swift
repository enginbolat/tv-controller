import Foundation

/// The feature bits client and TV agree on in `remote_configure`.
/// Values from `reference/androidtvremote2/src/androidtvremote2/remote.py` (`class Feature`);
/// the gaps are bits the reference does not name.
struct RemoteFeature: OptionSet {
    let rawValue: Int32

    static let ping = RemoteFeature(rawValue: 1 << 0)
    static let key = RemoteFeature(rawValue: 1 << 1)
    static let ime = RemoteFeature(rawValue: 1 << 2)
    static let voice = RemoteFeature(rawValue: 1 << 3)
    static let power = RemoteFeature(rawValue: 1 << 5)
    static let volume = RemoteFeature(rawValue: 1 << 6)
    static let appLink = RemoteFeature(rawValue: 1 << 9)

    /// What this app asks for. Voice is left out until audio capture is wired up.
    static let requested: RemoteFeature = [.ping, .key, .ime, .power, .volume, .appLink]
}

/// Volume as the TV reports it in `remote_set_volume_level`.
struct TVVolume: Equatable {
    let level: Int
    let max: Int
    let isMuted: Bool
}

enum RemoteError: LocalizedError, Equatable {
    /// No stored fingerprint, so the session would have to trust the TV blindly.
    case notPaired
    case keysUnsupported
    case imeUnsupported

    var errorDescription: String? {
        switch self {
        case .notPaired: return L10n.Pairing.errorNotPaired
        case .keysUnsupported: return L10n.Pairing.errorKeysUnsupported
        case .imeUnsupported: return L10n.Keyboard.errorUnsupported
        }
    }
}
