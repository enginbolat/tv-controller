import Foundation

enum SiriTVError: LocalizedError {
    case noPairedTV
    case unknownApp(String)

    var errorDescription: String? {
        switch self {
        case .noPairedTV:
            return L10n.Siri.errorNoPairedTV
        case .unknownApp(let name):
            return L10n.Error.appNotLaunchable(name)
        }
    }
}

/// Runs a single TV command from an App Intent, reusing the app's live session when open
/// or opening a short-lived background session when Siri invokes the intent cold.
@MainActor
enum SiriTVExecutor {
    static weak var sharedController: AndroidTVController?

    static func run(_ action: @MainActor (AndroidTVController) async throws -> Void) async throws {
        let tvName = UserDefaults.standard.string(forKey: AppConstants.pairedTVNameKey) ?? ""
        guard !tvName.isEmpty else { throw SiriTVError.noPairedTV }

        if let shared = sharedController, shared.connection.isConnected {
            try await action(shared)
            return
        }

        let identity = try ClientIdentity.loadOrCreate()
        let controller = AndroidTVController(identity: identity)
        try await controller.connect(to: tvName)
        defer { controller.disconnect() }

        try await action(controller)
        // Give the TLS socket a brief moment to flush the last frame before closing.
        try? await Task.sleep(for: AppConstants.siriFlushDelay)
    }
}
