import SwiftUI

/// Apps offered on the Apps screen, with the deep link that opens each one.
///
/// The remote protocol cannot enumerate what is installed: `remotemessage.proto` only has
/// `RemoteAppLinkLaunchRequest { app_link }` for launching and `RemoteAppInfo.app_package`
/// for the app that happens to be in the foreground. So this is a fixed catalogue, not a
/// reading of the TV. An app that is not installed simply does nothing when launched, which
/// is why every entry here is a mainstream Android TV app.
@MainActor
enum KnownTVApps {
    static let all: [TVApp] = [
        TVApp(name: "YouTube", tint: Color(hex: "3A2A22"), appLink: "https://www.youtube.com"),
        TVApp(name: "Netflix", tint: Color(hex: "22303F"), appLink: "https://www.netflix.com/title"),
        TVApp(name: "Prime Video", tint: Color(hex: "2B3A2C"), appLink: "https://app.primevideo.com"),
        TVApp(name: "Disney+", tint: Color(hex: "382640"), appLink: "https://www.disneyplus.com"),
        TVApp(name: "Spotify", tint: Color(hex: "3A3324"), appLink: "spotify://"),
        TVApp(name: "YouTube Music", tint: Color(hex: "24353A"), appLink: "https://music.youtube.com"),
        TVApp(name: "Play Store", tint: Color(hex: "2A3D41"), appLink: "https://play.google.com/store/apps"),
    ]

    /// Maps Android TV package names reported by `remote_ime_key_inject` to user-facing names.
    /// Launchers return `nil` so the header stays clean on the home screen.
    nonisolated static func displayName(forPackage package: String) -> String? {
        guard !package.isEmpty else { return nil }
        if launcherPackages.contains(package) { return nil }
        if package == "com.android.tv.settings" { return L10n.Apps.settings }
        if let known = packageNames[package] { return known }
        return package.split(separator: ".").last.map { $0.capitalized }
    }

    private nonisolated static let launcherPackages: Set<String> = [
        "com.google.android.tvlauncher",
        "com.google.android.apps.tv.launcherx",
        "com.google.android.leanbacklauncher",
    ]

    private nonisolated static let packageNames: [String: String] = [
        "com.google.android.youtube.tv": "YouTube",
        "com.google.android.youtube.tvmusic": "YouTube Music",
        "com.netflix.ninja": "Netflix",
        "com.amazon.amazonvideo.livingroom": "Prime Video",
        "com.disney.disneyplus": "Disney+",
        "com.spotify.tv.android": "Spotify",
        "com.android.vending": "Play Store",
    ]
}
