import Foundation

/// An in-memory TV for previews and for running without a device on the network.
@MainActor
final class MockApkManager: ApkManaging {
    private var packages: [InstalledPackage]
    private let stepDelay: Duration
    private let failInstallWith: String?

    init(
        packages: [InstalledPackage] = MockApkManager.samplePackages,
        stepDelay: Duration = .milliseconds(120),
        failInstallWith: String? = nil
    ) {
        self.packages = packages
        self.stepDelay = stepDelay
        self.failInstallWith = failInstallWith
    }

    func installedPackages() async throws -> [InstalledPackage] {
        try? await Task.sleep(for: stepDelay)
        return packages.sorted { $0.packageName < $1.packageName }
    }

    func install(apkAt url: URL, progress: @escaping (Double) -> Void) async throws {
        for step in 0...10 {
            try? await Task.sleep(for: stepDelay)
            progress(Double(step) / 10)
        }
        if let failInstallWith {
            throw AdbPackageService.PackageError.deviceReported(failInstallWith)
        }
        let name = url.deletingPathExtension().lastPathComponent.lowercased()
        packages.append(InstalledPackage("mock.\(name)"))
    }

    func uninstall(_ package: InstalledPackage) async throws {
        try? await Task.sleep(for: stepDelay)
        packages.removeAll { $0 == package }
    }

    nonisolated static let samplePackages = [
        "com.spotify.tv.android", "com.disney.disneyplus", "com.exxen.android",
        "com.turkcell.ott", "com.tcl.browser", "com.nathnetwork.xciptv",
    ].map(InstalledPackage.init)
}
