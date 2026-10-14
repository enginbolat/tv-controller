import SwiftUI

/// Circular D-Pad with a centred OK button.
struct DPadView: View {
    let diameter: CGFloat
    let onDirection: (Direction) -> Void
    let onOk: () -> Void

    var body: some View {
        ZStack {
            Circle()
                .fill(Theme.Colors.surface)

            arrow(Icons.arrowUp, .up).offset(y: -arrowOffset)
            arrow(Icons.arrowDown, .down).offset(y: arrowOffset)
            arrow(Icons.arrowLeft, .left).offset(x: -arrowOffset)
            arrow(Icons.arrowRight, .right).offset(x: arrowOffset)

            Button(action: onOk) {
                Text(L10n.Remote.ok)
                    .font(Theme.Fonts.body())
                    .foregroundStyle(Theme.Colors.textPrimary)
                    .frame(width: okDiameter, height: okDiameter)
                    .background(Theme.Colors.selected, in: .circle)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(L10n.Remote.okAccessibility)
        }
        .frame(width: diameter, height: diameter)
    }

    private var okDiameter: CGFloat { diameter * Theme.Size.dPadOkRatio }
    private var arrowSide: CGFloat { diameter * Theme.Size.dPadArrowRatio }
    private var arrowOffset: CGFloat { diameter * Theme.Size.dPadArrowOffsetRatio }

    private func arrow(_ icon: String, _ direction: Direction) -> some View {
        Button {
            onDirection(direction)
        } label: {
            Image(systemName: icon)
                .font(Theme.Fonts.largeIcon())
                .foregroundStyle(Theme.Colors.iconMuted)
                .frame(width: arrowSide, height: arrowSide)
                .contentShape(.circle)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(direction.title)
    }
}

#Preview {
    DPadView(diameter: Theme.Size.dPadDiameter, onDirection: { _ in }, onOk: {})
        .padding(Theme.Spacing.pagePadding)
        .background(Theme.Colors.background)
}
