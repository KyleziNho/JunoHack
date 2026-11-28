import SwiftUI

/// The clay envelope art, or a drawn stand-in until the art lands.
struct EnvelopeArt: View {
    var body: some View {
        ArtImage(art: .envelopeSealed) {
            RoundedRectangle(cornerRadius: 14).fill(JM.Palette.paper)
                .overlay(Circle().fill(JM.Palette.wax).frame(width: 40)
                    .overlay(Image(systemName: "lock.fill").foregroundStyle(.white)))
                .aspectRatio(1.45, contentMode: .fit)
        }
        .accessibilityHidden(true)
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
            } keyframes: { _ in
                KeyframeTrack(\.angle) {
                    LinearKeyframe(0, duration: 1.8)
                    SpringKeyframe(-amplitude, duration: 0.18, spring: .snappy)
                    SpringKeyframe(amplitude * 0.75, duration: 0.2, spring: .snappy)
                    SpringKeyframe(-amplitude * 0.35, duration: 0.2, spring: .smooth)
                    SpringKeyframe(0, duration: 0.42, spring: .smooth)
                }
                KeyframeTrack(\.scale) {
                    LinearKeyframe(1, duration: 1.8)
                    SpringKeyframe(1.03, duration: 0.2, spring: .snappy)
                    SpringKeyframe(1, duration: 0.8, spring: .bouncy)
                }
            }
        }
    }

    struct WobbleValue { var angle = 0.0; var scale = 1.0 }
}

extension View {
    func wobble(_ amplitude: Double = 4) -> some View { modifier(Wobble(amplitude: amplitude)) }
}

/// Transcript bubble, sealed: the envelope and one short line.
struct SealedBubble: View {
    enum Side: Equatable {
        case receiver, sender(friend: String?)
        /// PSI: waiting for the other phone to finish the maths.
        case unlocking(friend: String)
        /// PSI: my phone finishes the maths on tap.
        case unlock(friend: String)

        var isTappable: Bool {
            switch self { case .receiver, .unlock: true; default: false }
        }
    }

    var side: Side
    var onOpen: () -> Void = {}

    var body: some View {
        ZStack {
            NightBackdrop()
            VStack(spacing: 10) {
                EnvelopeArt()
                    .frame(width: 190)
                    .shadow(color: .black.opacity(0.35), radius: 12, y: 10)
                    .wobble(side.isTappable ? 4 : 2)
                Text(line)
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(side.isTappable ? 1 : 0.7))
            }
            .padding(.top, 6)
        }
        .contentShape(Rectangle())
        .onTapGesture { if side.isTappable { onOpen() } }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
        .accessibilityAddTraits(side.isTappable ? .isButton : [])
        .accessibilityAction { if side.isTappable { onOpen() } }
    }

    private var line: String {
        switch side {
        case .receiver: "tap to open"
        case .sender(let friend): friend.map { "waiting for \($0.lowercased())" } ?? "waiting for them"
        case .unlocking(let friend): "waiting for \(friend.lowercased()) to unlock"
        case .unlock: "tap to unlock"
        }
    }

    private var accessibilityText: String {
        switch side {
        case .receiver: "Sealed bubble: where have we crossed paths? Tap to open."
        case .sender(let friend): "Sealed bubble you sent. Waiting for \(friend ?? "them") to open it."
        case .unlocking(let friend): "Sealing with maths. Waiting for \(friend) to unlock."
        case .unlock(let friend): "\(friend) opened your sealed bubble. Tap to unlock."
        }
    }
}
