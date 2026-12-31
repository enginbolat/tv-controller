import SwiftUI

/// Searchable app launcher with a "recently used" row.
struct AppsView: View {
    @State private var viewModel: AppsViewModel
    #if !APP_STORE_BUILD
    @State private var isManagingApks = false

    /// Supplied once a TV is paired; without one there is nothing to install onto.
    private let apkManager: (any ApkManaging)?

    init(viewModel: AppsViewModel, apkManager: (any ApkManaging)? = nil) {
        _viewModel = State(wrappedValue: viewModel)
        self.apkManager = apkManager
    }
    #else
    init(viewModel: AppsViewModel) {
        _viewModel = State(wrappedValue: viewModel)
    }
    #endif

    private var columns: [GridItem] {
        [GridItem(
            .adaptive(minimum: Theme.Size.appSquareSize.width + Theme.Size.appCaptionOverhang),
            spacing: Theme.Spacing.largeSpacing
        )]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.largeSpacing) {
            #if !APP_STORE_BUILD
            if apkManager != nil {
                manageButton
            }
            #endif

            SearchField(
                placeholder: L10n.Apps.searchPlaceholder,
                text: $viewModel.searchText,
                onClear: viewModel.clearSearch
            )

            if !viewModel.recents.isEmpty {
                section(L10n.Apps.recents) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: Theme.Spacing.mediumSpacing) {
                            ForEach(viewModel.recents) { app in
                                tile(app, side: Theme.Size.recentAppSize.width)
                            }
                        }
                    }
                }
            }

            section(L10n.Apps.all) {
                if viewModel.filteredApps.isEmpty {
                    Text(L10n.Apps.empty)
                        .font(Theme.Fonts.label())
                        .foregroundStyle(Theme.Colors.textSecondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, Theme.Spacing.largeSpacing)
                } else {
                    LazyVGrid(columns: columns, spacing: Theme.Spacing.largeSpacing) {
                        ForEach(viewModel.filteredApps) { app in
                            tile(app, side: Theme.Size.appSquareSize.width)
                        }
                    }
                }
            }
        }
        .task { await viewModel.load() }
    }

    #if !APP_STORE_BUILD
    /// Opens the APK screen, which installs from the phone over ADB rather than launching
    /// something already on the TV.
    private var manageButton: some View {
        Button {
            isManagingApks = true
        } label: {
            HStack(spacing: Theme.Spacing.searchPadding) {
                Image(systemName: Icons.plus)
                Text(L10n.Apk.pickButton)
                    .font(Theme.Fonts.label())
                Spacer()
            }
            .padding(.horizontal, Theme.Spacing.mediumSpacing)
            .frame(height: Theme.Size.searchInputHeight)
            .background(Theme.Colors.surface, in: .rect(cornerRadius: Theme.Radius.textInput))
            .foregroundStyle(Theme.Colors.accent)
        }
        .buttonStyle(.plain)
        .sheet(isPresented: $isManagingApks) {
            if let apkManager {
                NavigationStack {
                    ApkView(viewModel: ApkViewModel(apk: apkManager))
                        .navigationTitle(L10n.Apk.title)
                        .navigationBarTitleDisplayMode(.inline)
                        .toolbar {
                            ToolbarItem(placement: .confirmationAction) {
                                Button(L10n.Apk.close) { isManagingApks = false }
                            }
                        }
                }
                .preferredColorScheme(.dark)
            }
        }
    }
    #endif

    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.mediumSpacing) {
            Text(title)
                .font(Theme.Fonts.caption())
                .foregroundStyle(Theme.Colors.textSecondary)
            content()
        }
    }

    private func tile(_ app: TVApp, side: CGFloat) -> some View {
        Button {
            viewModel.launch(app)
        } label: {
            VStack(spacing: Theme.Spacing.smallSpacing) {
                Text(app.initial)
                    .font(Theme.Fonts.title())
                    .foregroundStyle(Theme.Colors.textPrimary)
                    .frame(width: side, height: side)
                    .background(app.tint, in: .rect(cornerRadius: Theme.Radius.appSquare))

                Text(app.name)
                    .font(Theme.Fonts.caption())
                    .foregroundStyle(Theme.Colors.textSecondary)
                    .lineLimit(AppConstants.appNameLineLimit)
                    .frame(width: side + Theme.Size.appCaptionOverhang)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(L10n.Apps.launch(app.name))
    }
}

#Preview {
    ScrollView {
        AppsView(viewModel: AppsViewModel(tv: AppDependencies.preview.tv))
            .padding(Theme.Spacing.pagePadding)
    }
    .background(Theme.Colors.background)
}
