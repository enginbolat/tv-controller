import SwiftUI

/// Small status pill next to the TV name.
struct ConnectionPill: View {
    let state: ConnectionState

    var body: some View {
        HStack(spacing: Theme.Spacing.smallSpacing) {
            Circle()
                .fill(state.isConnected ? Theme.Colors.connected : Theme.Colors.textSecondary)
                .frame(width: Theme.Size.statusDot, height: Theme.Size.statusDot)

            Text(state.title)
                .font(Theme.Fonts.caption())
                .foregroundStyle(Theme.Colors.textSecondary)
        }
        .padding(.horizontal, Theme.Size.pillHorizontalPadding)
        .padding(.vertical, Theme.Size.pillVerticalPadding)
        .background(Theme.Colors.surface, in: .rect(cornerRadius: Theme.Radius.pill))
    }
}

#Preview {
    VStack(spacing: Theme.Spacing.mediumSpacing) {
        ConnectionPill(state: .connected)
        ConnectionPill(state: .disconnected)
    }
    .padding(Theme.Spacing.pagePadding)
    .background(Theme.Colors.background)
}
