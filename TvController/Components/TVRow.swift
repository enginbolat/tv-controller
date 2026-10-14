import SwiftUI

/// One discovered TV, tappable to start pairing.
struct TVRow: View {
    let name: String
    /// Non-nil for the TV currently in use; shows its state instead of a disclosure arrow.
    var state: ConnectionState? = nil
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.mediumSpacing) {
                Image(systemName: Icons.tv)
                    .font(Theme.Fonts.icon())
                    .foregroundStyle(Theme.Colors.iconMuted)

                Text(name)
                    .font(Theme.Fonts.label())

                Spacer()

                if let state {
                    ConnectionPill(state: state)
                } else {
                    Image(systemName: Icons.disclosure)
                        .foregroundStyle(Theme.Colors.textSecondary)
                }
            }
            .padding(.horizontal, Theme.Spacing.mediumSpacing)
            .frame(height: Theme.Size.navItemHeight)
            .background(Theme.Colors.surface, in: .rect(cornerRadius: Theme.Radius.button))
            .contentShape(.rect(cornerRadius: Theme.Radius.button))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(L10n.Pairing.pairWith(name))
    }
}

#Preview {
    VStack(spacing: Theme.Spacing.mediumSpacing) {
        TVRow(name: L10n.Remote.tvName) {}
        TVRow(name: "Android TV") {}
    }
    .padding(Theme.Spacing.pagePadding)
    .background(Theme.Colors.background)
    .foregroundStyle(Theme.Colors.textPrimary)
}
