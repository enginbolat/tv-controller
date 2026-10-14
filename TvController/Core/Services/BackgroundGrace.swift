import OSLog

#if canImport(UIKit)
import UIKit
#endif

/// Keeps the app running for the short while iOS grants after it leaves the screen, so a
/// quick switch to another app does not cost the TV session.
///
/// This is the most that is possible: iOS gives a plain app roughly half a minute of
/// background execution and no way to hold a socket open past it. A session that outlives
/// that would need a background mode Apple does not grant remote controls, so when the time
/// runs out the session is closed deliberately instead of dying halfway.
///
/// On macOS there is nothing to do: an app that is not in front keeps running.
@MainActor
final class BackgroundGrace {
    private let logger = Logger(subsystem: AppConstants.logSubsystem, category: "AndroidTVRemote")

    #if canImport(UIKit)
    private var taskID: UIBackgroundTaskIdentifier = .invalid

    /// - Parameter onExpiry: called if iOS runs the clock out before `end()`.
    func begin(onExpiry: @escaping () -> Void) {
        guard taskID == .invalid else { return }

        taskID = UIApplication.shared.beginBackgroundTask(withName: AppConstants.backgroundTaskName) {
            [weak self] in
            guard let self else { return }
            self.logger.info("Background time expired; closing the TV session")
            onExpiry()
            self.finish()
        }
    }

    /// Back on screen within the grace period: give the time back, session untouched.
    func end() {
        finish()
    }

    private func finish() {
        guard taskID != .invalid else { return }
        UIApplication.shared.endBackgroundTask(taskID)
        taskID = .invalid
    }
    #else
    func begin(onExpiry: @escaping () -> Void) {}
    func end() {}
    #endif
}
