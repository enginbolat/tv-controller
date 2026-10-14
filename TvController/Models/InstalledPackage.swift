import Foundation

/// An app installed on the TV.
///
/// The package name is the identifier, because it is the only thing the device reliably
/// reports: an app's real label lives inside its APK and no shell command on the TV exposes
/// it. `displayName` is therefore a courtesy for packages we happen to recognise, and falls
/// back to the package name rather than guessing.
nonisolated struct InstalledPackage: Identifiable, Hashable, Sendable {
    let packageName: String

    var id: String { packageName }

    var displayName: String {
        InstalledPackage.knownLabels[packageName] ?? packageName
    }

    var isRecognised: Bool {
        InstalledPackage.knownLabels[packageName] != nil
    }

    init(_ packageName: String) {
        self.packageName = packageName
    }

    /// Best effort, not a complete catalogue. Anything missing shows its package name.
    static let knownLabels: [String: String] = [
        "com.amazon.amazonvideo.livingroom": "Prime Video",
        "com.disney.disneyplus": "Disney+",
        "com.google.android.youtube.tv": "YouTube",
        "com.google.android.youtube.tvmusic": "YouTube Music",
        "com.netflix.ninja": "Netflix",
        "com.spotify.tv.android": "Spotify",
        "com.digiturk.iq.mobil": "beIN CONNECT",
        "com.exxen.android": "Exxen",
        "com.turkcell.ott": "TV+",
        "com.iqiyi.i18n.tv": "iQIYI",
        "com.nathnetwork.xciptv": "XCIPTV",
        "com.tcl.browser": "Tarayıcı",
        "tv.puffin.browser.tv": "Puffin TV",
    ]
}
