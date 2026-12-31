#if !APP_STORE_BUILD
import SwiftUI

/// Pick an APK on the phone and install it on the TV, or remove one that is already there.
struct ApkView: View {
    @State private var viewModel: ApkViewModel
    @State private var isPickingFile = false
    @State private var isPairingWireless = false
    @State private var wirelessCode = ""

    init(viewModel: ApkViewModel) {
        _viewModel = State(wrappedValue: viewModel)
    }

    var body: some View {
        ZStack {
            Theme.Colors.background.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.largeSpacing) {
                    pickButton
                    statusRow
                    installedList
                }
                .padding(.horizontal, Theme.Spacing.pagePadding)
                .padding(.bottom, Theme.Spacing.veryLargeSpacing)
            }
        }
        .foregroundStyle(Theme.Colors.textPrimary)
        .task { await viewModel.load() }
        .fileImporter(
            isPresented: $isPickingFile,
            allowedContentTypes: [ApkViewModel.apkType],
            onCompletion: viewModel.handlePicked
        )
        .alert(L10n.Apk.pairWirelessTitle, isPresented: $isPairingWireless) {
            TextField(L10n.Apk.pairWirelessPlaceholder, text: $wirelessCode)
                .keyboardType(.numberPad)
            Button(L10n.Apk.cancel, role: .cancel) { wirelessCode = "" }
            Button(L10n.Apk.pairWirelessConfirm) {
                let code = wirelessCode
                wirelessCode = ""
                viewModel.pairWireless(code: code)
            }
        } message: {
            Text(L10n.Apk.pairWirelessPrompt)
        }
        .confirmationDialogs(viewModel: $viewModel)
    }

    // MARK: - Picking

    private var pickButton: some View {
        Button {
            isPickingFile = true
        } label: {
            HStack(spacing: Theme.Spacing.searchPadding) {
                Image(systemName: Icons.plus)
                Text(L10n.Apk.pickButton)
                    .font(Theme.Fonts.body())
            }
            .frame(maxWidth: .infinity)
            .frame(height: Theme.Size.searchInputHeight)
            .background(Theme.Colors.accent, in: .rect(cornerRadius: Theme.Radius.button))
            .foregroundStyle(Theme.Colors.background)
        }
        .buttonStyle(.plain)
        .disabled(viewModel.isBusy)
        .opacity(viewModel.isBusy ? Theme.Opacity.overlay : 1)
        .padding(.top, Theme.Spacing.mediumSpacing)
    }

    // MARK: - Status

    @ViewBuilder
    private var statusRow: some View {
        switch viewModel.phase {
        case .idle:
            EmptyView()
        case .loading:
            label(L10n.Apk.loading)
        case .pairingWireless:
            label(L10n.Apk.pairingWireless)
        case .installing(let progress):
            VStack(alignment: .leading, spacing: Theme.Spacing.smallSpacing) {
                label(progress < 1 ? L10n.Apk.pushing(Int(progress * 100)) : L10n.Apk.installingOnTV)
                ProgressView(value: progress)
                    .tint(Theme.Colors.accent)
            }
        case .uninstalling(let package):
            label(L10n.Apk.removing(package.displayName))
        }
    }

    private func label(_ text: String) -> some View {
        Text(text)
            .font(Theme.Fonts.caption())
            .foregroundStyle(Theme.Colors.textSecondary)
    }

    // MARK: - Installed apps

    private var installedList: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.mediumSpacing) {
            Text(L10n.Apk.installedSection)
                .font(Theme.Fonts.caption())
                .foregroundStyle(Theme.Colors.textSecondary)

            if viewModel.listFailed {
                retryRow
            } else if viewModel.isLoadingList {
                label(L10n.Apk.loading)
            } else if viewModel.packages.isEmpty {
                label(L10n.Apk.empty)
            } else {
                ForEach(viewModel.packages) { package in
                    row(for: package)
                }
            }
        }
    }

    /// Listing can fail while installing still works, so this explains itself and offers
    /// another go instead of leaving an empty list that looks like an empty TV.
    private var retryRow: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.mediumSpacing) {
            label(L10n.Apk.listFailed)
            HStack(spacing: Theme.Spacing.largeSpacing) {
                Button(L10n.Apk.pairWirelessButton) {
                    isPairingWireless = true
                }
                .font(Theme.Fonts.label())
                .foregroundStyle(Theme.Colors.accent)
                .buttonStyle(.plain)

                Button(L10n.Apk.refresh) {
                    Task { await viewModel.load() }
                }
                .font(Theme.Fonts.label())
                .foregroundStyle(Theme.Colors.textSecondary)
                .buttonStyle(.plain)
            }
        }
        .padding(Theme.Spacing.mediumSpacing)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.Colors.surface, in: .rect(cornerRadius: Theme.Radius.smallButton))
    }

    private func row(for package: InstalledPackage) -> some View {
        HStack(spacing: Theme.Spacing.mediumSpacing) {
            VStack(alignment: .leading, spacing: Theme.Spacing.smallSpacing) {
                Text(package.displayName)
                    .font(Theme.Fonts.label())
                // Only worth repeating when the name above is not the package itself.
                if package.isRecognised {
                    Text(package.packageName)
                        .font(Theme.Fonts.caption())
                        .foregroundStyle(Theme.Colors.textSecondary)
                }
            }
            Spacer()

            Button(L10n.Apk.uninstall) {
                viewModel.pendingUninstall = package
            }
            .font(Theme.Fonts.caption())
            .foregroundStyle(Theme.Colors.accent)
            .buttonStyle(.plain)
            .disabled(viewModel.isBusy)
        }
        .padding(Theme.Spacing.mediumSpacing)
        .background(Theme.Colors.surface, in: .rect(cornerRadius: Theme.Radius.smallButton))
    }
}

// MARK: - Confirmations

private extension View {
    /// Both actions change what is installed on a device the user is not holding, so each
    /// one is confirmed and names what it will touch.
    func confirmationDialogs(viewModel: Binding<ApkViewModel>) -> some View {
        let model = viewModel.wrappedValue

        return self
            .alert(
                L10n.Apk.installTitle,
                isPresented: Binding(
                    get: { model.pendingInstall != nil },
                    set: { if !$0 { model.pendingInstall = nil } }
                ),
                presenting: model.pendingInstall
            ) { _ in
                Button(L10n.Apk.cancel, role: .cancel) { model.pendingInstall = nil }
                Button(L10n.Apk.installConfirm) { model.confirmInstall() }
            } message: { url in
                Text(L10n.Apk.installMessage(url.lastPathComponent))
            }
            .alert(
                L10n.Apk.uninstallTitle,
                isPresented: Binding(
                    get: { model.pendingUninstall != nil },
                    set: { if !$0 { model.pendingUninstall = nil } }
                ),
                presenting: model.pendingUninstall
            ) { _ in
                Button(L10n.Apk.cancel, role: .cancel) { model.pendingUninstall = nil }
                Button(L10n.Apk.uninstallConfirm, role: .destructive) { model.confirmUninstall() }
            } message: { package in
                Text(L10n.Apk.uninstallMessage(package.displayName))
            }
            .alert(
                L10n.Error.title,
                isPresented: Binding(
                    get: { model.errorMessage != nil },
                    set: { if !$0 { model.dismissError() } }
                ),
                presenting: model.errorMessage
            ) { _ in
                Button(L10n.Error.dismiss) { model.dismissError() }
            } message: { Text($0) }
            .alert(
                L10n.Apk.successTitle,
                isPresented: Binding(
                    get: { model.successMessage != nil },
                    set: { if !$0 { model.dismissSuccess() } }
                ),
                presenting: model.successMessage
            ) { _ in
                Button(L10n.Error.dismiss) { model.dismissSuccess() }
            } message: { Text($0) }
    }
}

#Preview("Liste") {
    ApkView(viewModel: ApkViewModel(apk: MockApkManager()))
}

#Preview("Boş") {
    ApkView(viewModel: ApkViewModel(apk: MockApkManager(packages: [])))
}

#Preview("Kurulum hatası") {
    ApkView(viewModel: ApkViewModel(apk: MockApkManager(failInstallWith: "INSTALL_FAILED_INSUFFICIENT_STORAGE")))
}
#endif
