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

    init(tv: TVControlling, androidTV: AndroidTVController? = nil, setupError: String? = nil) {
        self.tv = tv
        self.androidTV = androidTV
        self.setupError = setupError
    }

    /// Talks to a real Android TV. Falls back to the mock if the client certificate cannot
    /// be loaded: without it nothing can reach a TV, and launching is still better than
    /// crashing — `setupError` carries the reason to the screen.
    @MainActor
    static func live() -> AppDependencies {
        do {
            let controller = AndroidTVController(identity: try ClientIdentity.loadFromBundle())
            return AppDependencies(tv: controller, androidTV: controller)
        } catch {
            Logger(subsystem: AppConstants.logSubsystem, category: "AndroidTVRemote")
                .error("Falling back to the mock: \(error.localizedDescription, privacy: .public)")
            return AppDependencies(tv: MockTVController(), setupError: error.localizedDescription)
        }
    }

    static let preview = AppDependencies(tv: MockTVController())
}
