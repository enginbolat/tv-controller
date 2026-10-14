import SwiftUI

/// A rounded, raised remote key. Shows an icon with an optional caption underneath.
struct RemoteButtonView: View {
    let iconName: String
    var label: String? = nil
    var isAccented: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.titleSpacing) {
                Image(systemName: iconName)
                    .font(Theme.Fonts.icon())
                    .foregroundStyle(isAccented ? Theme.Colors.accent : Theme.Colors.iconMuted)

                if let label {
                    Text(label)
                        .font(Theme.Fonts.caption())
                        .foregroundStyle(Theme.Colors.textSecondary)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: Theme.Size.remoteButtonHeight)
            .background(Theme.Colors.surface, in: .rect(cornerRadius: Theme.Radius.largeButton))
            .contentShape(.rect(cornerRadius: Theme.Radius.largeButton))
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    HStack(spacing: Theme.Spacing.mediumSpacing) {
        RemoteButtonView(iconName: Icons.back, label: L10n.Remote.back) {}
        RemoteButtonView(iconName: Icons.home, label: L10n.Remote.home) {}
        RemoteButtonView(iconName: Icons.menu, label: L10n.Remote.menu) {}
    }
    .padding(Theme.Spacing.pagePadding)
    .background(Theme.Colors.background)
}
