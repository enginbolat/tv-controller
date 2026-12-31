import SwiftUI

/// Circular D-Pad with a centred OK button.
struct DPadView: View {
    let diameter: CGFloat
    let onDirection: (Direction) -> Void
    let onOk: () -> Void
    var onDirectionLongPressStart: ((Direction) -> Void)? = nil
    var onDirectionLongPressEnd: ((Direction) -> Void)? = nil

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
        DPadArrowButton(
            icon: icon,
            direction: direction,
            side: arrowSide,
            onTap: { onDirection(direction) },
            onLongPressStart: onDirectionLongPressStart.map { cb in { cb(direction) } },
            onLongPressEnd: onDirectionLongPressEnd.map { cb in { cb(direction) } }
        )
    }
}

private struct DPadArrowButton: View {
    let icon: String
    let direction: Direction
    let side: CGFloat
    let onTap: () -> Void
    let onLongPressStart: (() -> Void)?
    let onLongPressEnd: (() -> Void)?

    @State private var holdTask: Task<Void, Never>?
    @State private var isHolding = false

    var body: some View {
        Image(systemName: icon)
            .font(Theme.Fonts.largeIcon())
            .foregroundStyle(isHolding ? Theme.Colors.accent : Theme.Colors.iconMuted)
            .frame(width: side, height: side)
            .contentShape(.circle)
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in
                        guard onLongPressStart != nil, holdTask == nil, !isHolding else { return }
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
                            onTap()
                        }
                    }
            )
            .accessibilityLabel(direction.title)
            .accessibilityAddTraits(.isButton)
    }
}

#Preview {
    DPadView(diameter: Theme.Size.dPadDiameter, onDirection: { _ in }, onOk: {})
        .padding(Theme.Spacing.pagePadding)
        .background(Theme.Colors.background)
}
