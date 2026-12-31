import AppIntents

struct TvControllerShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: TurnOnTVIntent(),
            phrases: [
                "Turn on the TV with \(.applicationName)",
                "Turn on TV in \(.applicationName)",
                "Power on TV with \(.applicationName)",
            ],
            shortTitle: "Turn On TV",
            systemImageName: "power"
        )
        AppShortcut(
            intent: TurnOffTVIntent(),
            phrases: [
                "Turn off the TV with \(.applicationName)",
                "Turn off TV in \(.applicationName)",
                "Power off TV with \(.applicationName)",
            ],
            shortTitle: "Turn Off TV",
            systemImageName: "power"
        )
        AppShortcut(
            intent: IncreaseTVVolumeIntent(),
            phrases: [
                "Turn up TV volume with \(.applicationName)",
                "Volume up in \(.applicationName)",
                "Increase TV volume with \(.applicationName)",
            ],
            shortTitle: "Volume Up",
            systemImageName: "speaker.wave.3"
        )
        AppShortcut(
            intent: DecreaseTVVolumeIntent(),
            phrases: [
                "Turn down TV volume with \(.applicationName)",
                "Volume down in \(.applicationName)",
                "Decrease TV volume with \(.applicationName)",
            ],
            shortTitle: "Volume Down",
            systemImageName: "speaker.wave.1"
        )
        AppShortcut(
            intent: MuteTVIntent(),
            phrases: [
                "Mute the TV with \(.applicationName)",
                "Mute TV in \(.applicationName)",
            ],
            shortTitle: "Mute TV",
            systemImageName: "speaker.slash"
        )
        AppShortcut(
            intent: LaunchTVAppIntent(),
            phrases: [
                "Open \(\.$app) on TV with \(.applicationName)",
                "Launch \(\.$app) in \(.applicationName)",
            ],
            shortTitle: "Open TV App",
            systemImageName: "play.tv"
        )
        AppShortcut(
            intent: SendTVTextIntent(),
            phrases: [
                "Type on TV with \(.applicationName)",
                "Send text to TV in \(.applicationName)",
            ],
            shortTitle: "Type on TV",
            systemImageName: "keyboard"
        )
    }
}
