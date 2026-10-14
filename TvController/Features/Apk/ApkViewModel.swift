import Foundation
import UniformTypeIdentifiers

@MainActor
@Observable
final class ApkViewModel {
    enum Phase: Equatable {
        case idle
        case loading
        /// Fraction of the APK pushed so far.
        case installing(progress: Double)
        case uninstalling(InstalledPackage)
    }

    private let apk: ApkManaging

    var packages: [InstalledPackage] = []
    var phase: Phase = .idle
    var errorMessage: String?
    var successMessage: String?

    /// Set while a confirmation is on screen; installing and uninstalling are both hard to undo.
    var pendingInstall: URL?
    var pendingUninstall: InstalledPackage?

    var isBusy: Bool { phase != .idle }

    /// `.apk` has no registered uniform type, so it is derived from the extension. On a
    /// system that does not know the extension either this resolves to a dynamic type,
    /// which still lets the file be picked; the extension is checked again afterwards.
    nonisolated static let apkType = UTType(filenameExtension: "apk") ?? .data

    init(apk: ApkManaging) {
        self.apk = apk
    }

    // MARK: - Loading

    func load() async {
        phase = .loading
        defer { phase = .idle }
        do {
            packages = try await apk.installedPackages()
        } catch {
            report(error)
        }
    }

    // MARK: - Picking

    func handlePicked(_ result: Result<URL, Error>) {
        switch result {
        case .success(let url):
            guard url.pathExtension.lowercased() == "apk" else {
                errorMessage = L10n.Apk.errorNotAnApk(url.lastPathComponent)
                return
            }
            pendingInstall = url
        case .failure(let error):
            report(error)
        }
    }

    // MARK: - Installing

    func confirmInstall() {
        guard let url = pendingInstall else { return }
        pendingInstall = nil

        run {
            self.phase = .installing(progress: 0)
            try await self.apk.install(apkAt: url) { fraction in
                Task { @MainActor in self.phase = .installing(progress: fraction) }
            }
            self.successMessage = L10n.Apk.installed(url.lastPathComponent)
            self.packages = try await self.apk.installedPackages()
        }
    }

    // MARK: - Uninstalling

    func confirmUninstall() {
        guard let package = pendingUninstall else { return }
        pendingUninstall = nil

        run {
            self.phase = .uninstalling(package)
            try await self.apk.uninstall(package)
            self.successMessage = L10n.Apk.uninstalled(package.displayName)
            self.packages = try await self.apk.installedPackages()
        }
    }

    // MARK: - Helpers

    private func run(_ work: @escaping () async throws -> Void) {
        Task { @MainActor in
            defer { phase = .idle }
            do {
                try await work()
            } catch {
                report(error)
            }
        }
    }

    private func report(_ error: Error) {
        errorMessage = error.localizedDescription
    }

    func dismissError() { errorMessage = nil }
    func dismissSuccess() { successMessage = nil }
}
