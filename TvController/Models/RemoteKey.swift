import Foundation

/// A physical key on the remote.
enum RemoteKey: String, CaseIterable, Identifiable {
    case up = "UP"
    case down = "DOWN"
    case left = "LEFT"
    case right = "RIGHT"
    case ok = "OK"
    case home = "HOME"
    case back = "BACK"
    case menu = "MENU"
    case volumeUp = "VOLUME_UP"
    case volumeDown = "VOLUME_DOWN"
    case mute = "MUTE"
    case power = "POWER"
    case enter = "ENTER"
    case clear = "CLEAR"

    var id: String { rawValue }
}
