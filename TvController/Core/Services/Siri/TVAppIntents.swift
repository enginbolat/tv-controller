import AppIntents
import Foundation

enum SiriTVApp: String, AppEnum {
    case youtube = "YouTube"
    case netflix = "Netflix"
    case primeVideo = "Prime Video"
    case disneyPlus = "Disney+"
    case spotify = "Spotify"
    case youtubeMusic = "YouTube Music"
    case playStore = "Play Store"

    static var typeDisplayRepresentation: TypeDisplayRepresentation {
        TypeDisplayRepresentation(name: "TV App")
    }

    static var caseDisplayRepresentations: [SiriTVApp: DisplayRepresentation] {
        [
            .youtube: "YouTube",
            .netflix: "Netflix",
            .primeVideo: "Prime Video",
            .disneyPlus: "Disney+",
            .spotify: "Spotify",
            .youtubeMusic: "YouTube Music",
            .playStore: "Play Store",
        ]
    }
}

enum SiriTVKey: String, AppEnum {
    case home
    case back
    case menu
    case ok
    case up
    case down
    case left
    case right
    case mute

    static var typeDisplayRepresentation: TypeDisplayRepresentation {
        TypeDisplayRepresentation(name: "Remote Key")
    }

    static var caseDisplayRepresentations: [SiriTVKey: DisplayRepresentation] {
        [
            .home: "Home",
            .back: "Back",
            .menu: "Menu",
            .ok: "OK",
            .up: "Up",
            .down: "Down",
            .left: "Left",
            .right: "Right",
            .mute: "Mute",
        ]
    }

    var remoteKey: RemoteKey {
        switch self {
        case .home: return .home
        case .back: return .back
        case .menu: return .menu
        case .ok: return .ok
        case .up: return .up
        case .down: return .down
        case .left: return .left
        case .right: return .right
        case .mute: return .mute
        }
    }
}

struct TurnOnTVIntent: AppIntent {
    static var title: LocalizedStringResource = "Turn On TV"
    static var description = IntentDescription("Turns on your paired Android TV.")
    static var openAppWhenRun = false

    func perform() async throws -> some IntentResult & ProvidesDialog {
        try await SiriTVExecutor.run { controller in
            try await controller.setPower(.on)
        }
        return .result(dialog: "TV turned on.")
    }
}

struct TurnOffTVIntent: AppIntent {
    static var title: LocalizedStringResource = "Turn Off TV"
    static var description = IntentDescription("Turns off your paired Android TV.")
    static var openAppWhenRun = false

    func perform() async throws -> some IntentResult & ProvidesDialog {
        try await SiriTVExecutor.run { controller in
            try await controller.setPower(.off)
        }
        return .result(dialog: "TV turned off.")
    }
}

struct IncreaseTVVolumeIntent: AppIntent {
    static var title: LocalizedStringResource = "Turn Up TV Volume"
    static var description = IntentDescription("Increases the TV volume by the specified number of steps.")
    static var openAppWhenRun = false

    @Parameter(title: "Steps", default: 3, inclusiveRange: (1, 10))
    var steps: Int

    func perform() async throws -> some IntentResult & ProvidesDialog {
        let count = min(max(steps, 1), AppConstants.maxVolumeSteps)
        try await SiriTVExecutor.run { controller in
            for _ in 0..<count {
                try await controller.sendKey(.volumeUp)
            }
        }
        return .result(dialog: "TV volume turned up.")
    }
}

struct DecreaseTVVolumeIntent: AppIntent {
    static var title: LocalizedStringResource = "Turn Down TV Volume"
    static var description = IntentDescription("Decreases the TV volume by the specified number of steps.")
    static var openAppWhenRun = false

    @Parameter(title: "Steps", default: 3, inclusiveRange: (1, 10))
    var steps: Int

    func perform() async throws -> some IntentResult & ProvidesDialog {
        let count = min(max(steps, 1), AppConstants.maxVolumeSteps)
        try await SiriTVExecutor.run { controller in
            for _ in 0..<count {
                try await controller.sendKey(.volumeDown)
            }
        }
        return .result(dialog: "TV volume turned down.")
    }
}

struct MuteTVIntent: AppIntent {
    static var title: LocalizedStringResource = "Mute TV"
    static var description = IntentDescription("Toggles mute on your paired Android TV.")
    static var openAppWhenRun = false

    func perform() async throws -> some IntentResult & ProvidesDialog {
        try await SiriTVExecutor.run { controller in
            try await controller.sendKey(.mute)
        }
        return .result(dialog: "TV mute toggled.")
    }
}

struct LaunchTVAppIntent: AppIntent {
    static var title: LocalizedStringResource = "Open App on TV"
    static var description = IntentDescription("Launches the selected app on your Android TV.")
    static var openAppWhenRun = false

    @Parameter(title: "App")
    var app: SiriTVApp

    func perform() async throws -> some IntentResult & ProvidesDialog {
        try await SiriTVExecutor.run { controller in
            guard let target = KnownTVApps.all.first(where: { $0.name == app.rawValue }) else {
                throw SiriTVError.unknownApp(app.rawValue)
            }
            try await controller.launch(target)
        }
        return .result(dialog: "Opened \(app.rawValue) on TV.")
    }
}

struct SendTVKeyIntent: AppIntent {
    static var title: LocalizedStringResource = "Press TV Key"
    static var description = IntentDescription("Sends a remote key press to your Android TV.")
    static var openAppWhenRun = false

    @Parameter(title: "Key")
    var key: SiriTVKey

    func perform() async throws -> some IntentResult & ProvidesDialog {
        try await SiriTVExecutor.run { controller in
            try await controller.sendKey(key.remoteKey)
        }
        return .result(dialog: "Sent \(key.rawValue) to TV.")
    }
}

struct SendTVTextIntent: AppIntent {
    static var title: LocalizedStringResource = "Type on TV"
    static var description = IntentDescription("Sends text to the active text field on your Android TV.")
    static var openAppWhenRun = false

    @Parameter(title: "Text")
    var text: String

    func perform() async throws -> some IntentResult & ProvidesDialog {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            return .result(dialog: "Nothing to type.")
        }
        try await SiriTVExecutor.run { controller in
            try await controller.sendText(trimmed)
        }
        return .result(dialog: "Sent text to TV.")
    }
}
