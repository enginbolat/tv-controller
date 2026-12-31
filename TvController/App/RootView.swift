import SwiftUI

/// Decides between pairing and the remote: a TV has to be paired before it can be driven.
struct RootView: View {
    let dependencies: AppDependencies

    @AppStorage(AppConstants.pairedTVNameKey) private var pairedTVName = ""
    @Environment(\.scenePhase) private var scenePhase
    @State private var connectError: String?
    @State private var grace = BackgroundGrace()
    /// The user asked for the TV list while already paired with one.
    @State private var isChoosingTV = false
    /// Interactive offline demo mode (useful for testing or App Review without a TV nearby).
    @State private var isDemoMode = false

    var body: some View {
        content
            .onChange(of: scenePhase) { _, phase in
                // A short trip to another app is covered by the grace period, so the session
                // survives it. Past that iOS suspends the socket and the TV drops us after
                // three unanswered pings, so we close and reconnect on return.
                // `.inactive` is transient; ignore it.
                switch phase {
                case .active:
                    grace.end()
                    Task { await connect() }
                case .background:
                    grace.begin { dependencies.androidTV?.disconnect() }
                default:
                    break
                }
            }
            .alert(L10n.Error.title, isPresented: errorBinding, presenting: message) { _ in
                Button(L10n.Error.dismiss) { connectError = nil }
                Button(L10n.Pairing.forget, role: .destructive) { forgetTV() }
            } message: { message in
                Text(message)
            }
    }

    @ViewBuilder
    private var content: some View {
        if isDemoMode {
            RemoteView(
                dependencies: .preview,
                tvName: L10n.Remote.tvName,
                onChangeTV: { isDemoMode = false }
            )
        } else if pairedTVName.isEmpty || isChoosingTV {
            PairingView(
                viewModel: PairingViewModel(onPaired: select),
                current: currentTV,
                onClose: closeAction,
                onForget: forgetAction,
                onDemo: { isDemoMode = true }
            )
        } else {
            RemoteView(
                dependencies: dependencies,
                tvName: pairedTVName,
                onChangeTV: { isChoosingTV = true }
            )
            .task(id: pairedTVName) { await connect() }
        }
    }

    /// Switching TVs has to drop the old session first; `connect` only opens one when
    /// nothing is connected.
    private func select(_ tv: DiscoveredTV) {
        if tv.name != pairedTVName {
            dependencies.androidTV?.disconnect()
            pairedTVName = tv.name
        }
        isChoosingTV = false
        // Picking the TV that is already set leaves the name unchanged, so the `.task` that
        // keys off it never re-runs. Ask for a session explicitly; `connect` is a no-op
        // when one is already open.
        Task { await connect() }
    }

    private func connect() async {
        guard let androidTV = dependencies.androidTV else { return }
        do {
            try await androidTV.connect(to: pairedTVName)
        } catch {
            connectError = error.localizedDescription
        }
    }

    private func forgetTV() {
        dependencies.androidTV?.forget(pairedTVName)
        connectError = nil
        pairedTVName = ""
    }

    /// Both are offered only once a TV is paired: there is nothing to go back to or to
    /// forget before that.
    private var closeAction: (() -> Void)? {
        guard !pairedTVName.isEmpty else { return nil }
        return { isChoosingTV = false }
    }

    private var forgetAction: (() -> Void)? {
        guard !pairedTVName.isEmpty else { return nil }
        return forgetTV
    }

    /// The TV in use, so the list can show it with its real state instead of claiming it is
    /// connected when the session has dropped.
    private var currentTV: PairingView.Current? {
        guard !pairedTVName.isEmpty else { return nil }
        return PairingView.Current(
            name: pairedTVName,
            state: dependencies.androidTV?.connection ?? dependencies.tv.connection
        )
    }

    /// The setup failure outlives any connection attempt, so it wins.
    private var message: String? {
        dependencies.setupError ?? connectError
    }

    private var errorBinding: Binding<Bool> {
        Binding(
            get: { message != nil },
            set: { if !$0 { connectError = nil } }
        )
    }
}

#Preview {
    RootView(dependencies: .preview)
}
