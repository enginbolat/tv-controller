import Foundation
import OSLog

/// Single place where concrete services are chosen. ViewModels never build their own.
@Observable
final class AppDependencies {
    let tv: TVControlling
    /// The real TV, when there is one. `nil` while running on the mock.
    let androidTV: AndroidTVController?
    /// Set when the app had to fall back to the mock, so the UI can say why.
    let setupError: String?

    #if !APP_STORE_BUILD
    /// Installing and uninstalling APKs. Spoken over ADB, which is a different protocol
    /// from the remote, so it is built per TV rather than shared with `tv`.
    private var apkManagers: [String: any ApkManaging] = [:]
    private let makeApkManager: @MainActor (String) -> any ApkManaging

    init(
        tv: TVControlling,
        androidTV: AndroidTVController? = nil,
        setupError: String? = nil,
        makeApkManager: @MainActor @escaping (String) -> any ApkManaging = { AdbApkManager(tvName: $0) }
    ) {
        self.tv = tv
        self.androidTV = androidTV
        self.setupError = setupError
        self.makeApkManager = makeApkManager
    }

    /// One manager per TV, kept so the ADB session survives closing and reopening the screen.
    func apk(for tvName: String) -> any ApkManaging {
        if let existing = apkManagers[tvName] { return existing }
        let manager = makeApkManager(tvName)
        apkManagers[tvName] = manager
        return manager
    }
    #else
    init(
        tv: TVControlling,
        androidTV: AndroidTVController? = nil,
        setupError: String? = nil
    ) {
        self.tv = tv
        self.androidTV = androidTV
        self.setupError = setupError
    }
    #endif

    /// Talks to a real Android TV. Falls back to the mock if the client identity cannot
    /// be prepared: without it nothing can reach a TV, and launching is still better than
    /// crashing — `setupError` carries the reason to the screen.
    @MainActor
    static func live() -> AppDependencies {
        do {
            let controller = AndroidTVController(identity: try ClientIdentity.loadOrCreate())
            return AppDependencies(tv: controller, androidTV: controller)
        } catch {
            Logger(subsystem: AppConstants.logSubsystem, category: "AndroidTVRemote")
                .error("Falling back to the mock: \(error.localizedDescription, privacy: .public)")
            return AppDependencies(tv: MockTVController(), setupError: error.localizedDescription)
        }
    }

    #if !APP_STORE_BUILD
    static let preview = AppDependencies(tv: MockTVController(), makeApkManager: { _ in MockApkManager() })
    #else
    static let preview = AppDependencies(tv: MockTVController())
    #endif
}
