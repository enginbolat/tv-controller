import Foundation

extension RemoteKey {
    /// The Android key code this remote key stands for, from `RemoteKeyCode` in
    /// `reference/androidtvremote2/src/androidtvremote2/remotemessage.proto`.
    var keyCode: Remote_RemoteKeyCode {
        switch self {
        case .up: return .keycodeDpadUp
        case .down: return .keycodeDpadDown
        case .left: return .keycodeDpadLeft
        case .right: return .keycodeDpadRight
        case .ok: return .keycodeDpadCenter
        case .home: return .keycodeHome
        case .back: return .keycodeBack
        case .menu: return .keycodeMenu
        case .volumeUp: return .keycodeVolumeUp
        case .volumeDown: return .keycodeVolumeDown
        case .mute: return .keycodeMute
        case .power: return .keycodePower
        case .enter: return .keycodeEnter
        case .clear: return .keycodeClear
        }
    }
}
