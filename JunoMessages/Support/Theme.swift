import SwiftUI
import UIKit
import CoreText

// MARK: - Juno iMessage tokens
//
// Mirrors the app's JN tokens (luminous blue, navy night, crossed green, stamp
// colours, cream paper) without importing the app target. Glass only on
// floating chrome; content sits on clay, paper and night sky.

enum JM {
    enum Palette {
        static let skyTop = Color(hex: 0x78B2FF)
        static let skyBottom = Color(hex: 0x2868E2)
        static let night = Color(hex: 0x0B1036)
        static let nightTop = Color(hex: 0x1A2466)
        static let nightDeep = Color(hex: 0x050822)
        static let crossed = Color(hex: 0x2FD36B)
        static let crossedDeep = Color(hex: 0x0FA347)
        static let crossedGlow = Color(hex: 0x6CFF9E)
        static let cobalt = Color(hex: 0x3A5BFF)
        static let tangerine = Color(hex: 0xFF5A1F)
        static let wax = Color(hex: 0xF0743E)
        static let paper = Color(hex: 0xFFF6E6)
        static let paperShade = Color(hex: 0xF1E4CB)
        static let ink = Color(hex: 0x1B1F3B)
        static let lilac = Color(hex: 0xB9A8F0)
        static let lilacDeep = Color(hex: 0x8C78DA)
        static let mint = Color(hex: 0x9ED9B4)
    }

    enum Gradient {
        static let luminous = LinearGradient(colors: [Palette.skyTop, Palette.skyBottom],
                                             startPoint: .top, endPoint: .bottom)
        static let night = LinearGradient(colors: [Palette.nightTop, Palette.night, Palette.nightDeep],
                                          startPoint: .top, endPoint: .bottom)
    }

    enum Motion {
        static let snappy = Animation.spring(response: 0.28, dampingFraction: 0.82)
        static let smooth = Animation.spring(response: 0.4, dampingFraction: 0.86)
        static let bouncy = Animation.spring(response: 0.45, dampingFraction: 0.62)
    }

    /// Rounded heavy digits for the hero number.
    static func rounded(_ size: CGFloat, _ weight: Font.Weight = .bold) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }

    /// Caveat Brush for handwritten captions; falls back to rounded if the
    /// font failed to register.
    static func hand(_ size: CGFloat) -> Font {
        Fonts.isRegistered ? .custom(Fonts.caveatBrush, size: size) : .system(size: size, weight: .semibold, design: .rounded)
    }
}

/// Registers the bundled handwriting font for the extension process. Also
/// listed in UIAppFonts; registering at runtime keeps previews and the debug
/// harness working too.
enum Fonts {
    static let caveatBrush = "CaveatBrush-Regular"
    private(set) static var isRegistered = false

    static func register() {
        guard !isRegistered else { return }
        if UIFont(name: caveatBrush, size: 12) != nil { isRegistered = true; return }
        for bundle in [Bundle.main, Bundle(for: BundleToken.self)] {
            if let url = bundle.url(forResource: caveatBrush, withExtension: "ttf") {
                CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
            }
        }
        isRegistered = UIFont(name: caveatBrush, size: 12) != nil
    }

    private final class BundleToken {}
}

extension Color {
    init(hex: UInt32, alpha: Double = 1) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255,
                  opacity: alpha)
    }
}
