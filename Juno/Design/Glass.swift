import SwiftUI

// MARK: - Liquid Glass helpers (iOS 26 only, no fallbacks needed)
//
// Glass is for chrome that floats: CTAs, chips, badges, pills, toolbar circles.
// Never for content cards (stamps and the detail card are paper, not glass).

extension View {
    /// Liquid Glass in any shape. Sets the content shape so the whole glass is tappable.
    func glassSurface<S: Shape>(in shape: S, tint: Color? = nil, interactive: Bool = false) -> some View {
        self
            .glassEffect(interactive ? Glass.regular.tint(tint).interactive() : Glass.regular.tint(tint),
                         in: shape)
            .contentShape(shape)
    }

    func glassCapsule(tint: Color? = nil, interactive: Bool = true) -> some View {
        glassSurface(in: Capsule(), tint: tint, interactive: interactive)
    }
}

/// Groups glass so neighbouring pieces blend and morph.
struct GlassGroup<Content: View>: View {
    var spacing: CGFloat = 20
    @ViewBuilder var content: Content
    var body: some View { GlassEffectContainer(spacing: spacing) { content } }
}

// MARK: - Buttons

/// The one primary CTA: a white glass capsule with a bold ink label, the
/// luminous onboarding's "Find my crossings".
struct PrimaryCapsuleStyle: ButtonStyle {
    var tint: Color = .white
    var label: Color = JN.Palette.skyDeep

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(JN.Font.rounded(18, .bold))
            .foregroundStyle(label)
            .frame(maxWidth: .infinity)
            .frame(height: 58)
            .background(Capsule().fill(tint.opacity(0.92)))
            .overlay(
                Capsule().strokeBorder(
                    LinearGradient(colors: [.white, .white.opacity(0.2)], startPoint: .top, endPoint: .bottom),
                    lineWidth: 1)
            )
            .glassEffect(.regular.tint(tint.opacity(0.5)).interactive(), in: Capsule())
            .shadow(color: JN.Palette.skyDeep.opacity(0.35), radius: 18, y: 10)
            .contentShape(Capsule())
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(JN.Motion.snappy, value: configuration.isPressed)
    }
}

/// Quiet glass capsule with a white label, for dark or blue backgrounds.
struct GlassCapsuleStyle: ButtonStyle {
    var compact = false
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(JN.Font.rounded(compact ? 15 : 17, .semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, compact ? 16 : 22)
            .frame(maxWidth: compact ? nil : .infinity)
            .frame(height: compact ? 40 : 54)
            .glassCapsule()
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(JN.Motion.snappy, value: configuration.isPressed)
    }
}

/// 44pt glass circle for close/back/share.
struct GlassIconStyle: ButtonStyle {
    var size: CGFloat = 44
    var foreground: Color = .white
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: size * 0.38, weight: .bold))
            .foregroundStyle(foreground)
            .frame(width: size, height: size)
            .glassSurface(in: Circle(), interactive: true)
            .scaleEffect(configuration.isPressed ? 0.9 : 1)
            .animation(JN.Motion.snappy, value: configuration.isPressed)
    }
}

/// Subtle press scale for cards and stamps.
struct PressableStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(JN.Motion.snappy, value: configuration.isPressed)
    }
}

extension ButtonStyle where Self == PrimaryCapsuleStyle {
    static var junoPrimary: PrimaryCapsuleStyle { PrimaryCapsuleStyle() }
}
extension ButtonStyle where Self == GlassCapsuleStyle {
    static var junoGlass: GlassCapsuleStyle { GlassCapsuleStyle() }
    static var junoGlassCompact: GlassCapsuleStyle { GlassCapsuleStyle(compact: true) }
}
extension ButtonStyle where Self == GlassIconStyle {
    static var junoIcon: GlassIconStyle { GlassIconStyle() }
}
extension ButtonStyle where Self == PressableStyle {
    static var junoPressable: PressableStyle { PressableStyle() }
}

// MARK: - Floating glass badge (onboarding orbit)

/// A small glass circle holding a face or a symbol, floating near the stamps.
struct GlassBadge<Content: View>: View {
    var size: CGFloat = 54
    @ViewBuilder var content: Content
    var body: some View {
        content
            .frame(width: size, height: size)
            .glassSurface(in: Circle(), tint: .white.opacity(0.12))
            .shadow(color: JN.Palette.skyDeep.opacity(0.25), radius: 10, y: 6)
    }
}

/// Eyebrow: small caps, letterspaced.
struct Eyebrow: View {
    var text: String
    var color: Color = .white.opacity(0.85)
    var body: some View {
        Text(text.uppercased())
            .font(JN.Font.eyebrow)
            .tracking(2.4)
            .foregroundStyle(color)
    }
}
