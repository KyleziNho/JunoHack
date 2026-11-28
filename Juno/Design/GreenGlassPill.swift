import SwiftUI

/// The "crossed" status pill, after the Emirates "on time" capsule: saturated
/// glossy green, an inner highlight across the top, a soft glow underneath, a
/// tiny SF Symbol and a rounded bold lowercase label ("200m apart").
struct GreenGlassPill: View {
    var text: String
    var symbol: String = "arrow.up.right"
    var size: Size = .regular
    var tint: Color = JN.Palette.crossed

    enum Size {
        case small, regular, large
        var font: CGFloat { switch self { case .small: 12; case .regular: 15; case .large: 19 } }
        var height: CGFloat { switch self { case .small: 24; case .regular: 32; case .large: 42 } }
    }

    var body: some View {
        HStack(spacing: size.font * 0.35) {
            Image(systemName: symbol)
                .font(.system(size: size.font * 0.78, weight: .black))
            Text(text.lowercased())
                .font(.system(size: size.font, weight: .heavy, design: .rounded))
                .lineLimit(1)
                .fixedSize()
        }
        .foregroundStyle(.white)
        .shadow(color: JN.Palette.crossedDeep.opacity(0.7), radius: 0.5, y: 0.5)
        .padding(.horizontal, size.height * 0.42)
        .frame(height: size.height)
        .background {
            ZStack {
                Capsule().fill(
                    LinearGradient(colors: [tint.mix(with: .white, by: 0.18), tint, tint.mix(with: .black, by: 0.18)],
                                   startPoint: .top, endPoint: .bottom))
                // Inner highlight: the glossy band across the top half.
                Capsule()
                    .fill(LinearGradient(colors: [.white.opacity(0.75), .white.opacity(0.0)],
                                         startPoint: .top, endPoint: .center))
                    .padding(.horizontal, size.height * 0.18)
                    .padding(.top, 1.5)
                    .padding(.bottom, size.height * 0.45)
                    .blendMode(.screen)
                Capsule().strokeBorder(
                    LinearGradient(colors: [.white.opacity(0.85), .white.opacity(0.1), tint.opacity(0.4)],
                                   startPoint: .top, endPoint: .bottom),
                    lineWidth: 1)
            }
        }
        .glassEffect(.regular.tint(tint.opacity(0.35)), in: Capsule())
        .shadow(color: tint.opacity(0.55), radius: size.height * 0.35, y: size.height * 0.12)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(text)
    }
}

/// A quieter companion pill (white glass, ink label) for secondary facts.
struct SoftPill: View {
    var text: String
    var symbol: String?
    var dark = false
    var body: some View {
        HStack(spacing: 5) {
            if let symbol { Image(systemName: symbol).font(.system(size: 11, weight: .bold)) }
            Text(text.lowercased()).font(.system(size: 14, weight: .bold, design: .rounded)).fixedSize()
        }
        .foregroundStyle(dark ? .white : JN.Palette.ink)
        .padding(.horizontal, 12)
        .frame(height: 30)
        .glassSurface(in: Capsule(), tint: dark ? .white.opacity(0.08) : .white.opacity(0.55))
    }
}

#Preview {
    VStack(spacing: 20) {
        GreenGlassPill(text: "200m apart", size: .large)
        GreenGlassPill(text: "same day")
        GreenGlassPill(text: "3 times", symbol: "sparkles", size: .small)
        SoftPill(text: "2 hours apart", symbol: "clock")
    }
    .padding(40)
    .background(JN.Palette.night)
}
