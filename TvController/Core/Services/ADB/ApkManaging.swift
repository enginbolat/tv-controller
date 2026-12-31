import Foundation

/// Managing the apps installed on the TV.
///
/// Deliberately separate from `TVControlling`: that is the remote-control contract and the
/// remote protocol has no idea packages exist. This one is spoken over ADB.
protocol ApkManaging {
    /// What the user installed, as opposed to what shipped with the TV.
    func installedPackages() async throws -> [InstalledPackage]

    /// Pushes and installs an APK. `progress` reports the push, which is the slow part.
    func install(apkAt url: URL, progress: @escaping (Double) -> Void) async throws

    func uninstall(_ package: InstalledPackage) async throws

    /// Pairs with the TV over Android 11+ wireless debugging (`_adb-tls-pairing._tcp`).
    func pairWireless(code: String) async throws
}

extension ApkManaging {
    func install(apkAt url: URL) async throws {
        try await install(apkAt: url, progress: { _ in })
    }

    func pairWireless(code: String) async throws {}
}
