import SwiftUI

struct RemoteView: View {
    private let dependencies: AppDependencies
    private let tvName: String
    private let onChangeTV: (() -> Void)?
    @State private var viewModel: RemoteViewModel

    init(
        dependencies: AppDependencies,
        tvName: String = L10n.Remote.tvName,
        onChangeTV: (() -> Void)? = nil
    ) {
        self.dependencies = dependencies
        self.onChangeTV = onChangeTV
        self.tvName = tvName
        _viewModel = State(wrappedValue: RemoteViewModel(tv: dependencies.tv, tvName: tvName))
    }

    var body: some View {
        ZStack {
            Theme.Colors.background.ignoresSafeArea()

            ScrollView {
                VStack(spacing: Theme.Spacing.itemSpacing) {
                    header
                    ModeSwitcherView(selection: $viewModel.mode)
                    content
                }
                .padding(.horizontal, Theme.Spacing.pagePadding)
                .padding(.bottom, Theme.Spacing.veryLargeSpacing)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .foregroundStyle(Theme.Colors.textPrimary)
        .task { await viewModel.observe() }
        .alert(L10n.Error.title, isPresented: errorBinding, presenting: viewModel.errorMessage) { _ in
            Button(L10n.Error.dismiss, action: viewModel.dismissError)
        } message: { message in
            Text(message)
        }
    }

    private var errorBinding: Binding<Bool> {
        Binding(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.dismissError() } }
        )
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.mode {
        case .keys:
            keysMode
        case .touchpad:
            touchpadMode
        case .apps:
            #if APP_STORE_BUILD
            AppsView(
                viewModel: AppsViewModel(tv: dependencies.tv)
            )
            #else
            AppsView(
                viewModel: AppsViewModel(tv: dependencies.tv),
                apkManager: dependencies.apk(for: tvName)
            )
            #endif
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: Theme.Spacing.titleSpacing) {
                HStack(spacing: Theme.Spacing.smallSpacing) {
                    Text(viewModel.roomName)
                        .font(Theme.Fonts.caption())
                        .foregroundStyle(Theme.Colors.textSecondary)

                    if let appName = viewModel.currentAppName {
                        Text("· \(appName)")
                            .font(Theme.Fonts.caption())
                            .foregroundStyle(Theme.Colors.accent)
                            .lineLimit(AppConstants.appNameLineLimit)
                    }
                }

                HStack(spacing: Theme.Spacing.searchPadding) {
                    Text(viewModel.tvName)
                        .font(Theme.Fonts.title())
                    ConnectionPill(state: viewModel.connection)
                }
            }

            Spacer()

            if let onChangeTV {
                Button(action: onChangeTV) {
                    Image(systemName: Icons.tv)
                        .font(Theme.Fonts.icon())
                        .foregroundStyle(Theme.Colors.iconMuted)
                        .frame(
                            width: Theme.Size.headerButtonSize.width,
                            height: Theme.Size.headerButtonSize.height
                        )
                        .background(Theme.Colors.surface, in: .circle)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(L10n.Pairing.changeTV)
            }

            Button(action: viewModel.togglePower) {
                Image(systemName: Icons.power)
                    .font(Theme.Fonts.icon())
                    .foregroundStyle(viewModel.isConnected ? Theme.Colors.accent : Theme.Colors.textSecondary)
                    .frame(
                        width: Theme.Size.headerButtonSize.width,
                        height: Theme.Size.headerButtonSize.height
                    )
                    .background(Theme.Colors.surface, in: .circle)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(viewModel.isConnected ? L10n.Remote.powerOff : L10n.Remote.powerOn)
        }
        .padding(.top, Theme.Spacing.mediumSpacing)
    }

    // MARK: - Keys mode

    private var keysMode: some View {
        VStack(spacing: Theme.Spacing.itemSpacing) {
            DPadView(
                diameter: Theme.Size.dPadDiameter,
                onDirection: viewModel.press,
                onOk: { viewModel.press(.ok) },
                onDirectionLongPressStart: viewModel.beginLongPress,
                onDirectionLongPressEnd: viewModel.endLongPress
            )
            navigationRow
            volumeRow
            textInput
        }
    }

    private var touchpadMode: some View {
        VStack(spacing: Theme.Spacing.itemSpacing) {
            TouchpadView(viewModel: TouchpadViewModel(tv: dependencies.tv))
            navigationRow
            volumeRow
        }
    }

    private var navigationRow: some View {
        HStack(spacing: Theme.Spacing.mediumSpacing) {
            RemoteButtonView(iconName: Icons.back, label: L10n.Remote.back) { viewModel.press(.back) }
            RemoteButtonView(iconName: Icons.home, label: L10n.Remote.home) { viewModel.press(.home) }
            RemoteButtonView(iconName: Icons.menu, label: L10n.Remote.menu) { viewModel.press(.menu) }
        }
    }

    private var volumeRow: some View {
        HStack(spacing: Theme.Spacing.mediumSpacing) {
            RemoteButtonView(
                iconName: Icons.volumeDown,
                action: { viewModel.changeVolume(by: -AppConstants.volumeStep) },
                onLongPressStart: { viewModel.beginLongPress(.volumeDown) },
                onLongPressEnd: { viewModel.endLongPress(.volumeDown) }
            )
            .accessibilityLabel(L10n.Remote.volumeDown)

            VStack(spacing: Theme.Spacing.smallSpacing) {
                Text(L10n.Remote.volume)
                    .font(Theme.Fonts.caption())
                    .foregroundStyle(Theme.Colors.textSecondary)

                Text(viewModel.volumeText)
                    .font(Theme.Fonts.body())
                    .contentTransition(.numericText())
            }
            .frame(maxWidth: .infinity)
            .frame(height: Theme.Size.remoteButtonHeight)
            .background(Theme.Colors.surface, in: .rect(cornerRadius: Theme.Radius.largeButton))

            RemoteButtonView(
                iconName: Icons.volumeUp,
                action: { viewModel.changeVolume(by: AppConstants.volumeStep) },
                onLongPressStart: { viewModel.beginLongPress(.volumeUp) },
                onLongPressEnd: { viewModel.endLongPress(.volumeUp) }
            )
            .accessibilityLabel(L10n.Remote.volumeUp)

            RemoteButtonView(iconName: Icons.mute, isAccented: viewModel.isMuted) {
                viewModel.toggleMute()
            }
            .accessibilityLabel(L10n.Remote.mute)
        }
    }

    private var textInput: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.smallSpacing) {
            Text(viewModel.textFieldContext.isActive ? L10n.Keyboard.tvFieldActive : L10n.Keyboard.title)
                .font(Theme.Fonts.caption())
                .foregroundStyle(
                    viewModel.textFieldContext.isActive ? Theme.Colors.accent : Theme.Colors.textSecondary
                )

            HStack(spacing: Theme.Spacing.searchPadding) {
                Image(systemName: Icons.keyboard)
                    .foregroundStyle(
                        viewModel.textFieldContext.isActive ? Theme.Colors.accent : Theme.Colors.textSecondary
                    )

                TextField(L10n.Keyboard.placeholder, text: $viewModel.draftText)
                    .textFieldStyle(.plain)
                    .font(Theme.Fonts.label())
                    .autocorrectionDisabled()
                    .submitLabel(.send)
                    .onSubmit(viewModel.submitText)

                Button(action: viewModel.submitText) {
                    Image(systemName: Icons.plus)
                        .foregroundStyle(Theme.Colors.accent)
                }
                .buttonStyle(.plain)
                .disabled(!viewModel.canSendText)
                .accessibilityLabel(L10n.Keyboard.send)
            }
            .padding(.horizontal, Theme.Spacing.mediumSpacing)
            .frame(height: Theme.Size.tvTextInput)
            .background(Theme.Colors.surface, in: .rect(cornerRadius: Theme.Radius.textInput))
        }
    }
}

#Preview {
    RemoteView(dependencies: .preview)
}
