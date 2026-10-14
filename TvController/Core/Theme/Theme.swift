import SwiftUI

enum Theme {
    enum Colors {
        static let background = Color(hex: "0E0F11")
        static let surface = Color(hex: "1A1C20")
        static let raised = Color(hex: "24272C")
        static let selected = Color(hex: "2C2F35")
        static let textPrimary = Color(hex: "F2F2F0")
        static let textSecondary = Color(hex: "9A9EA6")
        static let iconMuted = Color(hex: "C9CCD2")
        static let accent = Color(hex: "FF7A1A")
        static let connected = Color(hex: "3DDC6B")
    }

    enum Fonts {
        static func caption() -> Font { .system(size: 12, weight: .medium) }
        static func label() -> Font { .system(size: 14, weight: .medium) }
        static func body() -> Font { .system(size: 17, weight: .semibold) }
        static func title() -> Font { .system(size: 22, weight: .bold) }
        static func icon() -> Font { .system(size: 20, weight: .semibold) }
        /// Pairing code: monospaced so the six symbols do not shift as they are typed.
        static func code() -> Font { .system(size: 28, weight: .bold, design: .monospaced) }
        static func largeIcon() -> Font { .system(size: 26, weight: .semibold) }
    }

    enum Spacing {
        static let none: CGFloat = 0
        static let pagePadding: CGFloat = 20
        static let pageTopPadding: CGFloat = 56
        static let itemSpacing: CGFloat = 22
        static let smallSpacing: CGFloat = 4
        static let mediumSpacing: CGFloat = 12
        static let largeSpacing: CGFloat = 20
        static let veryLargeSpacing: CGFloat = 32
        static let titleSpacing: CGFloat = 4
        static let searchPadding: CGFloat = 8
    }

    enum Radius {
        static let button: CGFloat = 18
        static let smallButton: CGFloat = 16
        static let largeButton: CGFloat = 20
        static let segmentedBorder: CGFloat = 14
        static let segmentedActive: CGFloat = 10
        static let touchpadCard: CGFloat = 28
        static let appSquare: CGFloat = 20
        static let textInput: CGFloat = 16
        static let pill: CGFloat = 999
    }

    enum Size {
        static let dPadDiameter: CGFloat = 270
        static let appSquareSize = CGSize(width: 64, height: 64)
        static let recentAppSize = CGSize(width: 96, height: 96)
        static let okButtonSize = CGSize(width: 110, height: 110)
        static let headerButtonSize = CGSize(width: 48, height: 48)
        static let dPadButtonSize: CGFloat = 72
        static let navItemHeight: CGFloat = 56
        static let searchInputHeight: CGFloat = 48
        static let tvTextInput: CGFloat = 44
        static let touchpadDotSize: CGFloat = 44
        static let touchpadCursorSize: CGFloat = 16
        static let appInitialSize = CGSize(width: 34, height: 34)

        /// Diameter of the status dot inside the connection pill.
        static let statusDot: CGFloat = 6
        /// Height of one segment in the mode switcher.
        static let segmentHeight: CGFloat = 38
        /// Height of a standard remote button row.
        static let remoteButtonHeight: CGFloat = 60
        static let touchpadHeight: CGFloat = 260
        /// Side of the OK button relative to the D-Pad diameter.
        static let dPadOkRatio: CGFloat = 0.4
        /// Side of an arrow hit area relative to the D-Pad diameter.
        static let dPadArrowRatio: CGFloat = 0.26
        /// Distance of an arrow from the D-Pad centre, relative to the diameter.
        static let dPadArrowOffsetRatio: CGFloat = 1.0 / 3.0
        /// Extra width given to an app tile's caption so names can breathe.
        static let appCaptionOverhang: CGFloat = 16
        static let pillHorizontalPadding: CGFloat = 10
        static let pillVerticalPadding: CGFloat = 4
        static let segmentInset: CGFloat = 4
    }

    enum Opacity {
        static let touchpadDot: Double = 0.22
        static let overlay: Double = 0.30
    }
}

extension Color {
    /// Accepts "RGB", "RRGGBB", "AARRGGBB" with or without a leading "#".
    init(hex: String) {
        self = Color.parseHex(hex) ?? Color(white: 1)
    }

    static func parseHex(_ hex: String) -> Color? {
        var s = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if s.hasPrefix("#") { s.removeFirst() }
        guard let value = UInt64(s, radix: 16) else { return nil }

        let r, g, b, a: Double
        switch s.count {
        case 3: // RGB (4 bit each)
            r = Double((value >> 8) & 0xF) / 15
            g = Double((value >> 4) & 0xF) / 15
            b = Double(value & 0xF) / 15
            a = 1
        case 6: // RRGGBB
            r = Double((value >> 16) & 0xFF) / 255
            g = Double((value >> 8) & 0xFF) / 255
            b = Double(value & 0xFF) / 255
            a = 1
        case 8: // AARRGGBB
            a = Double((value >> 24) & 0xFF) / 255
            r = Double((value >> 16) & 0xFF) / 255
            g = Double((value >> 8) & 0xFF) / 255
            b = Double(value & 0xFF) / 255
        default:
            return nil
        }
        return Color(red: r, green: g, blue: b, opacity: a)
    }
}
