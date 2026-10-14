import SwiftUI

/// Segmented control for the three remote modes.
struct ModeSwitcherView: View {
    @Binding var selection: RemoteMode
    @Namespace private var indicator

    var body: some View {
        HStack(spacing: Theme.Spacing.none) {
            ForEach(RemoteMode.allCases) { mode in
                segment(for: mode)
            }
        }
        .padding(Theme.Size.segmentInset)
        .background(Theme.Colors.surface, in: .rect(cornerRadius: Theme.Radius.segmentedBorder))
    }

    private func segment(for mode: RemoteMode) -> some View {
        let isActive = mode == selection

        return Button {
            withAnimation(.snappy(duration: AppConstants.modeChangeAnimationDuration)) {
                selection = mode
            }
        } label: {
            Text(mode.title)
                .font(Theme.Fonts.label())
                .fontWeight(isActive ? .bold : .medium)
                .foregroundStyle(isActive ? Theme.Colors.textPrimary : Theme.Colors.textSecondary)
                .frame(maxWidth: .infinity)
                .frame(height: Theme.Size.segmentHeight)
                .background {
                    if isActive {
                        RoundedRectangle(cornerRadius: Theme.Radius.segmentedActive)
                            .fill(Theme.Colors.selected)
                            .matchedGeometryEffect(id: "active", in: indicator)
                    }
                }
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    ModeSwitcherPreview()
        .padding(Theme.Spacing.pagePadding)
        .background(Theme.Colors.background)
}

private struct ModeSwitcherPreview: View {
    @State private var mode: RemoteMode = .keys
    var body: some View { ModeSwitcherView(selection: $mode) }
}
