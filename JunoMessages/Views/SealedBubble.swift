import SwiftUI

/// The clay envelope art, or a drawn clay envelope with a wax seal until the
/// art lands.
struct EnvelopeArt: View {
    var body: some View {
        ArtImage(art: .envelopeSealed) { DrawnEnvelope() }
            .accessibilityHidden(true)
    }
}

/// Placeholder: cream clay envelope, sage piping, tangerine wax seal + lock.
struct DrawnEnvelope: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            ZStack {
                RoundedRectangle(cornerRadius: w * 0.07).fill(JM.Palette.paper)
                    .shadow(color: .black.opacity(0.12), radius: 3, y: 2)
                Path { p in
                    p.move(to: CGPoint(x: w * 0.04, y: h * 0.08))
                    p.addLine(to: CGPoint(x: w * 0.5, y: h * 0.58))
                    p.addLine(to: CGPoint(x: w * 0.96, y: h * 0.08))
                }
                .stroke(JM.Palette.mint, style: StrokeStyle(lineWidth: w * 0.025, lineCap: .round, lineJoin: .round))
                Circle().fill(JM.Palette.wax)
                    .frame(width: w * 0.24)
                    .overlay(Image(systemName: "lock.fill").font(.system(size: w * 0.09, weight: .bold))
                        .foregroundStyle(JM.Palette.wax.mix(with: .black, by: 0.25)))
                    .shadow(color: .black.opacity(0.2), radius: 3, y: 2)
                    .position(x: w * 0.5, y: h * 0.58)
            }
        }
        .aspectRatio(1.45, contentMode: .fit)
        .padding(.vertical, 20)
    }
}

/// The gentle wobble: still for a couple of seconds, then a few-degree
/// rocking spring that settles. Off under Reduce Motion.
struct Wobble: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var amplitude: Double = 4

    func body(content: Content) -> some View {
        if reduceMotion {
            content
        } else {
            content.keyframeAnimator(initialValue: WobbleValue(), repeating: true) { view, value in
                view
                    .rotationEffect(.degrees(value.angle), anchor: .bottom)
                    .scaleEffect(value.scale, anchor: .bottom)
                    .offset(y: value.lift)
            } keyframes: { _ in
                KeyframeTrack(\.angle) {
                    LinearKeyframe(0, duration: 1.6)
                    SpringKeyframe(-amplitude, duration: 0.18, spring: .snappy)
                    SpringKeyframe(amplitude * 0.8, duration: 0.2, spring: .snappy)
                    SpringKeyframe(-amplitude * 0.4, duration: 0.2, spring: .smooth)
                    SpringKeyframe(0, duration: 0.42, spring: .smooth)
                }
                KeyframeTrack(\.scale) {
                    LinearKeyframe(1, duration: 1.6)
                    SpringKeyframe(1.035, duration: 0.2, spring: .snappy)
                    SpringKeyframe(1, duration: 0.8, spring: .bouncy)
                }
                KeyframeTrack(\.lift) {
                    LinearKeyframe(0, duration: 1.6)
                    SpringKeyframe(-4, duration: 0.2, spring: .snappy)
                    SpringKeyframe(0, duration: 0.8, spring: .bouncy)
                }
            }
        }
    }

    struct WobbleValue { var angle = 0.0; var scale = 1.0; var lift = 0.0 }
}

extension View {
    func wobble(_ amplitude: Double = 4) -> some View { modifier(Wobble(amplitude: amplitude)) }
}

/// A face tucked behind the envelope, as if leaning in to look.
struct PeekingFace: View {
    var name: String
    var tilt: Double
    var body: some View {
        Group {
            if let image = JunoArt.avatar(for: name) {
                Image(uiImage: image).resizable().scaledToFit()
            } else {
                Circle().fill(.white.opacity(0.6))
            }
        }
        .frame(width: 58, height: 58)
        .overlay(Circle().strokeBorder(.white, lineWidth: 2.5))
        .shadow(color: .black.opacity(0.2), radius: 5, y: 3)
        .rotationEffect(.degrees(tilt))
        .accessibilityHidden(true)
    }
}

/// Transcript bubble, sealed. The receiver sees "Tap to open"; the sender
/// sees who it is waiting for.
struct SealedBubble: View {
    enum Side: Equatable { case receiver, sender(friend: String?) }
    var side: Side
    /// Who is on each side of the envelope: the sender and the receiver.
    var faces: (left: String, right: String) = ("You", "Maya")
    var onOpen: () -> Void = {}

    var body: some View {
        ZStack {
            LuminousBackdrop()
            VStack(spacing: 2) {
                Text("Where have we crossed paths?")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.92))
                    .padding(.top, 14)
                ZStack {
                    // Contact shadow stays put while the envelope rocks.
                    Ellipse().fill(.black.opacity(0.18)).frame(width: 130, height: 14).blur(radius: 6)
                        .offset(y: 58)
                    // Both faces peek out from behind the envelope.
                    PeekingFace(name: faces.left, tilt: -14).offset(x: -70, y: -34)
                    PeekingFace(name: faces.right, tilt: 14).offset(x: 70, y: -34)
                    EnvelopeArt()
                        .frame(width: 176)
                        .wobble(side == .receiver ? 4 : 2.5)
                }
                .frame(height: 140)
                status.padding(.bottom, 14)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { if side == .receiver { onOpen() } }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
        .accessibilityAddTraits(side == .receiver ? .isButton : [])
        .accessibilityAction { if side == .receiver { onOpen() } }
    }

    @ViewBuilder private var status: some View {
        switch side {
        case .receiver:
            GlassLabel(text: "Tap to open", symbol: "hand.tap.fill", prominent: true)
        case .sender(let friend):
            GlassLabel(text: friend.map { "Waiting for \($0)" } ?? "Waiting for them to open", symbol: "hourglass")
        }
    }

    private var accessibilityText: String {
        switch side {
        case .receiver: "Sealed bubble: where have we crossed paths? Tap to open."
        case .sender(let friend): "Sealed bubble you sent. Waiting for \(friend ?? "them") to open it."
        }
    }
}

#Preview("Sealed") {
    HStack(spacing: 16) {
        SealedBubble(side: .receiver).frame(width: 264, height: 236).clipShape(RoundedRectangle(cornerRadius: 22))
        SealedBubble(side: .sender(friend: "Maya")).frame(width: 264, height: 236).clipShape(RoundedRectangle(cornerRadius: 22))
    }
    .padding()
}
