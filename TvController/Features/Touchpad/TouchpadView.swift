import SwiftUI

/// Drag to move the TV cursor, tap to click.
struct TouchpadView: View {
    @State private var viewModel: TouchpadViewModel

    init(viewModel: TouchpadViewModel) {
        _viewModel = State(wrappedValue: viewModel)
    }

    var body: some View {
        GeometryReader { geometry in
            let bounds = geometry.size

            ZStack {
                RoundedRectangle(cornerRadius: Theme.Radius.touchpadCard)
                    .fill(Theme.Colors.surface)

                Circle()
                    .fill(Theme.Colors.iconMuted.opacity(Theme.Opacity.touchpadDot))
                    .frame(width: Theme.Size.touchpadDotSize, height: Theme.Size.touchpadDotSize)

                if viewModel.isDragging {
                    Circle()
                        .fill(Theme.Colors.accent)
                        .frame(width: Theme.Size.touchpadCursorSize, height: Theme.Size.touchpadCursorSize)
                        .position(
                            x: bounds.width / 2 + viewModel.cursor.x,
                            y: bounds.height / 2 + viewModel.cursor.y
                        )
                } else {
                    Text(L10n.Touchpad.hint)
                        .font(Theme.Fonts.caption())
                        .foregroundStyle(Theme.Colors.textSecondary)
                        .offset(y: Theme.Size.touchpadDotSize)
                }
            }
            .contentShape(.rect(cornerRadius: Theme.Radius.touchpadCard))
            .gesture(
                DragGesture(minimumDistance: Theme.Spacing.none)
                    .onChanged { value in
                        viewModel.drag(translation: value.translation, in: bounds)
                    }
                    .onEnded { value in
                        withAnimation(.easeOut(duration: AppConstants.cursorReturnAnimationDuration)) {
                            viewModel.endDrag(translation: value.translation)
                        }
                    }
            )
        }
        .frame(height: Theme.Size.touchpadHeight)
    }
}

#Preview {
    TouchpadView(viewModel: TouchpadViewModel(tv: AppDependencies.preview.tv))
        .padding(Theme.Spacing.pagePadding)
        .background(Theme.Colors.background)
}
