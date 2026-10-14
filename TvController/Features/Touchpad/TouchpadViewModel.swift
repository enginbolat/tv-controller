import CoreGraphics
import Foundation

@MainActor
@Observable
final class TouchpadViewModel {
    private let tv: TVControlling

    var cursor: CGPoint = .zero
    var isDragging = false

    /// How much of the current drag has already been turned into key presses.
    private var consumed: CGSize = .zero

    init(tv: TVControlling) {
        self.tv = tv
    }

    /// The remote protocol carries no pointer: `remotemessage.proto` has 25 messages and
    /// none of them moves a cursor. So a drag becomes D-pad presses, one per step of
    /// travel, which is what the Google TV app does with the same protocol. The dot on
    /// screen is local feedback only.
    func drag(translation: CGSize, in bounds: CGSize) {
        isDragging = true
        let limit = min(bounds.width, bounds.height) / 2 - Theme.Size.touchpadCursorSize
        cursor = CGPoint(
            x: translation.width.clamped(to: -limit...limit),
            y: translation.height.clamped(to: -limit...limit)
        )

        let dx = translation.width - consumed.width
        let dy = translation.height - consumed.height
        let step = AppConstants.touchpadSwipeStep

        // Whichever axis dominates wins, so a sloppy diagonal does not fire both.
        if abs(dx) >= abs(dy), abs(dx) >= step {
            let steps = Int(abs(dx) / step)
            press(dx > 0 ? .right : .left, times: steps)
            consumed.width += CGFloat(steps) * step * (dx > 0 ? 1 : -1)
        } else if abs(dy) >= step {
            let steps = Int(abs(dy) / step)
            // On screen y grows downwards.
            press(dy > 0 ? .down : .up, times: steps)
            consumed.height += CGFloat(steps) * step * (dy > 0 ? 1 : -1)
        }
    }

    func endDrag(translation: CGSize) {
        let distance = hypot(translation.width, translation.height)
        if distance < AppConstants.touchpadTapSlop {
            press(.ok, times: 1)
        }
        isDragging = false
        cursor = .zero
        consumed = .zero
    }

    private func press(_ key: RemoteKey, times: Int) {
        guard times > 0 else { return }
        Task { [tv] in
            for _ in 0..<times {
                try? await tv.sendKey(key)
            }
        }
    }
}

extension Comparable {
    func clamped(to range: ClosedRange<Self>) -> Self {
        min(max(self, range.lowerBound), range.upperBound)
    }
}
