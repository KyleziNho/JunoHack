import SwiftUI
import UIKit

// MARK: - Juno design tokens
//
// Juno borrows OnlyBills' discipline (glass only on floating chrome, one primary
// action per screen, short springs, faces not initials, plain copy) and turns the
// playfulness up: luminous blue onboarding, a navy night sky for the globe, a
// glossy green "crossed" colour, and postage stamps with handwritten captions.

enum JN {

    enum Palette {
        // Luminous blue (onboarding, picker, share card).
        static let skyTop = Color(hex: 0x78B2FF)
        static let skyBottom = Color(hex: 0x2868E2)
        static let skyDeep = Color(hex: 0x1D4FC4)

        // Night sky behind the globe.
        static let night = Color(hex: 0x0B1036)
        static let nightDeep = Color(hex: 0x050822)

        // "Crossed" green: the Emirates on time pill.
        static let crossed = Color(hex: 0x2FD36B)
        static let crossedDeep = Color(hex: 0x0FA347)
        static let crossedGlow = Color(hex: 0x6CFF9E)

        // Stamp frames.
        static let cobalt = Color(hex: 0x3A5BFF)
        static let tangerine = Color(hex: 0xFF5A1F)
        static let bubblegum = Color(hex: 0xFF6FB5)
        static let sunshine = Color(hex: 0xFFC83A)

        // Paper.
        static let paper = Color(hex: 0xFFF6E6)
        static let paperShade = Color(hex: 0xF1E4CB)
        static let ink = Color(hex: 0x1B1F3B)
        static let inkSoft = Color(hex: 0x1B1F3B).opacity(0.62)
    }

    enum Gradient {
        static let luminous = LinearGradient(colors: [Palette.skyTop, Palette.skyBottom],
                                             startPoint: .top, endPoint: .bottom)
        static let night = LinearGradient(colors: [Color(hex: 0x17205A), Palette.night, Palette.nightDeep],
                                          startPoint: .top, endPoint: .bottom)
    }

    enum Radius {
        static let small: CGFloat = 12
        static let medium: CGFloat = 20
        static let large: CGFloat = 28
        static let xl: CGFloat = 36
    }

    enum Spacing {
        static let xs: CGFloat = 4
        static let s: CGFloat = 8
        static let m: CGFloat = 12
        static let l: CGFloat = 16
        static let xl: CGFloat = 24
        static let xxl: CGFloat = 32
        static let gutter: CGFloat = 20
    }

    enum Font {
        static func rounded(_ size: CGFloat, _ weight: SwiftUI.Font.Weight = .bold) -> SwiftUI.Font {
            .system(size: size, weight: weight, design: .rounded)
        }
        static func number(_ size: CGFloat) -> SwiftUI.Font {
            .system(size: size, weight: .heavy, design: .rounded).monospacedDigit()
        }
        /// Small caps eyebrow ("JUNO · CROSSINGS").
        static let eyebrow = SwiftUI.Font.system(size: 12, weight: .bold, design: .rounded)
        static let headline = SwiftUI.Font.system(size: 38, weight: .heavy, design: .rounded)
        static let title = SwiftUI.Font.system(size: 28, weight: .bold, design: .rounded)
        static let body = SwiftUI.Font.system(.body, design: .rounded)
        static let callout = SwiftUI.Font.system(.callout, design: .rounded).weight(.medium)
    }

    enum Motion {
        static let snappy = Animation.snappy(duration: 0.28)
        static let smooth = Animation.smooth(duration: 0.4)
        static let bouncy = Animation.bouncy(duration: 0.45, extraBounce: 0.12)
        static let pop = Animation.spring(response: 0.38, dampingFraction: 0.62)
        static func stagger(_ index: Int, base: Double = 0.045) -> Animation {
            .spring(response: 0.42, dampingFraction: 0.72).delay(Double(min(index, 12)) * base)
        }
    }
}

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255,
                  opacity: opacity)
    }
}

// MARK: - Haptics

enum Haptics {
    static func tap() { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
    static func press() { UIImpactFeedbackGenerator(style: .medium).impactOccurred() }
    static func drop() { UIImpactFeedbackGenerator(style: .rigid).impactOccurred(intensity: 0.8) }
    static func soft() { UIImpactFeedbackGenerator(style: .soft).impactOccurred() }
    static func select() { UISelectionFeedbackGenerator().selectionChanged() }
    static func success() { UINotificationFeedbackGenerator().notificationOccurred(.success) }
}
