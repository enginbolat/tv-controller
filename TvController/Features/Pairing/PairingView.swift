import SwiftUI

/// Pair with a TV: pick one from the network, then type the code it displays.
struct PairingView: View {
    /// The TV already in use, shown in the list with its state rather than hidden.
    struct Current {
        let name: String
        let state: ConnectionState
    }

    @State private var viewModel: PairingViewModel
    private let current: Current?
    /// Non-nil when there is already a TV to go back to, so the list is escapable.
    private let onClose: (() -> Void)?
    /// Drops the paired TV. The way out when a session will not come up.
    private let onForget: (() -> Void)?
    /// Opens an offline interactive demo remote for users/reviewers without a TV nearby.
    private let onDemo: (() -> Void)?

    init(
        viewModel: PairingViewModel,
        current: Current? = nil,
        onClose: (() -> Void)? = nil,
        onForget: (() -> Void)? = nil,
        onDemo: (() -> Void)? = nil
    ) {
        _viewModel = State(wrappedValue: viewModel)
        self.current = current
        self.onClose = onClose
        self.onForget = onForget
        self.onDemo = onDemo
    }

    var body: some View {
        ZStack {
            Theme.Colors.background.ignoresSafeArea()

            VStack(alignment: .leading, spacing: Theme.Spacing.itemSpacing) {
                Text(L10n.Pairing.title)
                    .font(Theme.Fonts.title())

                content

                Spacer()
            }
            .padding(.horizontal, Theme.Spacing.pagePadding)
            .padding(.top, Theme.Spacing.pageTopPadding)
        }
        .foregroundStyle(Theme.Colors.textPrimary)
        .task {
            viewModel.startSearching()
        }
        .onDisappear(perform: viewModel.stopSearching)
        .alert(L10n.Error.title, isPresented: errorBinding, presenting: viewModel.errorMessage) { _ in
            Button(L10n.Error.dismiss, action: viewModel.dismissError)
        } message: { message in
            Text(message)
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.step {
        case .selectingTV:
            tvList
        case .connecting(let tv):
            waiting(tv.name)
        case .enteringCode(let tv):
            codeEntry(tv)
        case .paired(let tv):
            success(tv.name)
        }
    }

    // MARK: - Steps

    private var tvList: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.mediumSpacing) {
            if viewModel.tvs.isEmpty {
                Label(viewModel.emptyMessage, systemImage: Icons.search)
                    .font(Theme.Fonts.label())
                    .foregroundStyle(Theme.Colors.textSecondary)
            } else {
                ForEach(viewModel.tvs) { tv in
                    TVRow(
                        name: tv.name,
                        state: tv.name == current?.name ? current?.state : nil
                    ) {
                        viewModel.select(tv)
                    }
                }
            }

            if onClose != nil || onForget != nil {
                HStack(spacing: Theme.Spacing.mediumSpacing) {
                    if let onClose {
                        Button(action: onClose) {
                            secondaryLabel(L10n.Pairing.keepCurrent, tint: Theme.Colors.textSecondary)
                        }
                        .buttonStyle(.plain)
                    }

                    if let onForget {
                        Button(action: onForget) {
                            secondaryLabel(L10n.Pairing.forget, tint: Theme.Colors.accent)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.top, Theme.Spacing.smallSpacing)
            }

            if let onDemo {
                Button(action: onDemo) {
                    secondaryLabel(L10n.Pairing.tryDemo, tint: Theme.Colors.textSecondary)
                }
                .buttonStyle(.plain)
                .padding(.top, Theme.Spacing.smallSpacing)
            }
        }
    }

    private func waiting(_ name: String) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.mediumSpacing) {
            Text(name)
                .font(Theme.Fonts.body())

            HStack(spacing: Theme.Spacing.searchPadding) {
                ProgressView()
                    .tint(Theme.Colors.accent)
                Text(L10n.Pairing.connecting)
                    .font(Theme.Fonts.label())
                    .foregroundStyle(Theme.Colors.textSecondary)
            }

            cancelButton
        }
    }

    private func codeEntry(_ tv: DiscoveredTV) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.mediumSpacing) {
            Text(tv.name)
                .font(Theme.Fonts.body())

            Text(L10n.Pairing.codePrompt)
                .font(Theme.Fonts.label())
                .foregroundStyle(Theme.Colors.textSecondary)

            TextField(L10n.Pairing.codePlaceholder, text: codeBinding)
                .textFieldStyle(.plain)
                .font(Theme.Fonts.code())
                .multilineTextAlignment(.center)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.characters)
                .keyboardType(.asciiCapable)
                .submitLabel(.go)
                .onSubmit(viewModel.submitCode)
                .frame(maxWidth: .infinity)
                .frame(height: Theme.Size.searchInputHeight)
                .background(Theme.Colors.surface, in: .rect(cornerRadius: Theme.Radius.textInput))

            HStack(spacing: Theme.Spacing.mediumSpacing) {
                cancelButton

                Button(action: viewModel.submitCode) {
                    primaryLabel(L10n.Pairing.pair, isEnabled: viewModel.canSubmitCode)
                }
                .buttonStyle(.plain)
                .disabled(!viewModel.canSubmitCode)
            }
        }
    }

    private func success(_ name: String) -> some View {
        HStack(spacing: Theme.Spacing.mediumSpacing) {
            Image(systemName: Icons.paired)
                .font(Theme.Fonts.largeIcon())
                .foregroundStyle(Theme.Colors.connected)

            VStack(alignment: .leading, spacing: Theme.Spacing.smallSpacing) {
                Text(name)
                    .font(Theme.Fonts.body())
                Text(L10n.Pairing.paired)
                    .font(Theme.Fonts.caption())
                    .foregroundStyle(Theme.Colors.textSecondary)
            }
        }
    }

    // MARK: - Pieces

    private var cancelButton: some View {
        Button(action: viewModel.cancel) {
            Text(L10n.Pairing.cancel)
                .font(Theme.Fonts.label())
                .foregroundStyle(Theme.Colors.textSecondary)
                .frame(maxWidth: .infinity)
                .frame(height: Theme.Size.tvTextInput)
                .background(Theme.Colors.surface, in: .rect(cornerRadius: Theme.Radius.smallButton))
        }
        .buttonStyle(.plain)
    }

    private func secondaryLabel(_ title: String, tint: Color) -> some View {
        Text(title)
            .font(Theme.Fonts.label())
            .foregroundStyle(tint)
            .frame(maxWidth: .infinity)
            .frame(height: Theme.Size.tvTextInput)
            .background(Theme.Colors.surface, in: .rect(cornerRadius: Theme.Radius.smallButton))
    }

    private func primaryLabel(_ title: String, isEnabled: Bool) -> some View {
        Text(title)
            .font(Theme.Fonts.label())
            .foregroundStyle(isEnabled ? Theme.Colors.background : Theme.Colors.textSecondary)
            .frame(maxWidth: .infinity)
            .frame(height: Theme.Size.tvTextInput)
            .background(
                isEnabled ? Theme.Colors.accent : Theme.Colors.raised,
                in: .rect(cornerRadius: Theme.Radius.smallButton)
            )
    }

    private var codeBinding: Binding<String> {
        Binding(get: { viewModel.code }, set: viewModel.updateCode)
    }

    private var errorBinding: Binding<Bool> {
        Binding(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.dismissError() } }
        )
    }
}

#Preview("TV list") {
    PairingView(viewModel: PairingViewModel(discovery: TVDiscovery(), makeClient: { _ in
        throw TLSConnection.ConnectionError.closed
    }))
}
