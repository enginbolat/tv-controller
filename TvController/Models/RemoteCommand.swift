import Foundation

/// A higher level action that is not a single key press.
enum RemoteCommand: String, CaseIterable, Identifiable {
    case launchApp = "LAUNCH_APP"
    case sendText = "SEND_TEXT"
    case voiceSearch = "VOICE_SEARCH"
    case setVolume = "SET_VOLUME"
    case moveCursor = "MOVE_CURSOR"
    case tapCursor = "TAP_CURSOR"

    var id: String { rawValue }
}
