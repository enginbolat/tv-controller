import SwiftUI

/// A rounded, raised remote key. Shows an icon with an optional caption underneath.
/// When `onLongPressStart` and `onLongPressEnd` are provided, holding the key past
/// `AppConstants.longPressDelay` enters a continuous press instead of firing a tap.
struct RemoteButtonView: View {
    let iconName: String
    var label: String? = nil
    var isAccented: Bool = false
    let action: () -> Void
    var onLongPressStart: (() -> Void)? = nil
    var onLongPressEnd: (() -> Void)? = nil

    @State private var holdTask: Task<Void, Never>?
    @State private var isHolding = false

    var body: some View {
        if onLongPressStart != nil {
            content
                .gesture(holdGesture)
                .accessibilityAddTraits(.isButton)
        } else {
            Button(action: action) {
                content
            }
            .buttonStyle(.plain)
        }
    }

    private var content: some View {
        VStack(spacing: Theme.Spacing.titleSpacing) {
            Image(systemName: iconName)
                .font(Theme.Fonts.icon())
                .foregroundStyle(isAccented || isHolding ? Theme.Colors.accent : Theme.Colors.iconMuted)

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

    private var holdGesture: some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { _ in
                guard holdTask == nil, !isHolding else { return }
                holdTask = Task { @MainActor in
                    try? await Task.sleep(for: AppConstants.longPressDelay)
                    guard !Task.isCancelled else { return }
                    isHolding = true
                    onLongPressStart?()
                }
            }
            .onEnded { _ in
                holdTask?.cancel()
                holdTask = nil
                if isHolding {
                    isHolding = false
                    onLongPressEnd?()
                } else {
                    action()
                }
            }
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
