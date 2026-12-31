#if !APP_STORE_BUILD
import Foundation
import UniformTypeIdentifiers

@MainActor
@Observable
final class ApkViewModel {
    enum Phase: Equatable {
        case idle
        case loading
        case pairingWireless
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

    /// Only installing and uninstalling lock the screen. Listing failing must not take the
    /// pick button with it: choosing a file has nothing to do with knowing what is installed.
    var isBusy: Bool {
        switch phase {
        case .installing, .uninstalling, .pairingWireless: return true
        case .idle, .loading: return false
        }
    }

    var isLoadingList: Bool { phase == .loading }

    /// Set when the list could not be read, so the screen can offer a retry instead of
    /// showing an empty list as though the TV had no apps.
    private(set) var listFailed = false

    /// `.apk` has no registered uniform type, so it is derived from the extension. On a
    /// system that does not know the extension either this resolves to a dynamic type,
    /// which still lets the file be picked; the extension is checked again afterwards.
    nonisolated static let apkType = UTType(filenameExtension: "apk") ?? .data

    init(apk: ApkManaging) {
        self.apk = apk
    }

    // MARK: - Loading

    func load() async {
        guard !isBusy else { return }
        phase = .loading
        listFailed = false
        defer { phase = .idle }

        do {
            packages = try await withTimeout(AppConstants.packageListTimeout) { [apk] in
                try await apk.installedPackages()
            }
        } catch {
            // The list is a convenience; installing still works without it, so this is
            // reported inline with a retry rather than as a dead end.
            listFailed = true
            packages = []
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

    // MARK: - Wireless ADB Pairing

    func pairWireless(code: String) {
        run {
            self.phase = .pairingWireless
            try await self.apk.pairWireless(code: code)
            self.successMessage = L10n.Apk.pairedWireless
            self.listFailed = false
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
#endif
