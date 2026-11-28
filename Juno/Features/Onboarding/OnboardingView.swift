import SwiftUI

/// Beat 1 (0 to 2s). Luminous blue, three stamps fanned like photos in a hand,
/// glass badges floating round them on thin orbit rings, one white CTA.
struct OnboardingView: View {
    var model: AppModel
    @State private var fanned = false
    @State private var float = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var fan: [Crossing] {
        let pick = ["tokyo", "lisbon", "paris"]
        return pick.compactMap { k in model.crossings.first { $0.cityKey == k } }
    }

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 8)
            hero
                .frame(height: 400)
            Spacer(minLength: 12)
            copy
            Spacer(minLength: 24)
            Button("Find my crossings") { model.start() }
                .buttonStyle(.junoPrimary)
                .demoAnchor("cta", in: model)
                .padding(.horizontal, JN.Spacing.gutter + 4)
                .opacity(fanned ? 1 : 0)
                .offset(y: fanned ? 0 : 20)
            Text("Photos stay on your phone")
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.75))
                .padding(.top, 12)
                .padding(.bottom, 6)
                .opacity(fanned ? 1 : 0)
        }
        .onAppear {
            withAnimation(reduceMotion ? .easeOut(duration: 0.3) : .spring(response: 0.7, dampingFraction: 0.72).delay(0.1)) {
                fanned = true
            }
            if !reduceMotion {
                withAnimation(.easeInOut(duration: 2.2).repeatCount(5, autoreverses: true).delay(0.6)) { float = true }
            }
        }
    }

    // MARK: Hero

    private var hero: some View {
        ZStack {
            OrbitRings()
                .scaleEffect(fanned ? 1 : 0.7)
                .opacity(fanned ? 1 : 0)
                .offset(y: 10)

            ForEach(Array(fan.enumerated()), id: \.element.id) { i, c in
                let spread = Double(i - 1)
                card(c, index: i)
                    .rotationEffect(.degrees(fanned ? spread * 13 + (i == 1 ? -2 : 0) : 0), anchor: .bottom)
                    .offset(x: fanned ? spread * 86 : 0, y: fanned ? abs(spread) * 22 : 30)
                    .zIndex(i == 1 ? 2 : 1)
                    .scaleEffect(fanned ? 1 : 0.85)
            }

            // Floating glass badges.
            badge(at: CGPoint(x: -150, y: -150), delay: 0) {
                FaceView(assetName: MockData.maya.faceAsset, style: MockData.maya.face, size: 46, ring: nil)
            }
            badge(at: CGPoint(x: 152, y: -118), delay: 0.08, size: 50) {
                FaceView(assetName: MockData.you.faceAsset, style: MockData.you.face, size: 42, ring: nil)
            }
            badge(at: CGPoint(x: -160, y: 120), delay: 0.16, size: 44) {
                Image(systemName: "mappin.and.ellipse").font(.system(size: 18, weight: .bold)).foregroundStyle(.white)
            }
            badge(at: CGPoint(x: 160, y: 150), delay: 0.24, size: 48) {
                Image(systemName: "camera.fill").font(.system(size: 18, weight: .bold)).foregroundStyle(.white)
            }
            badge(at: CGPoint(x: 6, y: -186), delay: 0.3, size: 38) {
                Image(systemName: "heart.fill").font(.system(size: 14, weight: .bold)).foregroundStyle(JN.Palette.bubblegum)
            }
            badge(at: CGPoint(x: 104, y: 192), delay: 0.36, size: 34) {
                Image(systemName: "airplane").font(.system(size: 13, weight: .bold)).foregroundStyle(.white)
            }
        }
    }

    private func card(_ c: Crossing, index: Int) -> some View {
        StampView(asset: c.stampAsset, edge: index == 1 ? .perforated : (index == 0 ? .scalloped : .starburst),
                  width: 168, aspect: 1.26)
            .overlay(alignment: .bottom) {
                HStack(spacing: 6) {
                    Text(c.monthLabel)
                        .font(.system(size: 12, weight: .heavy, design: .rounded))
                    Circle().frame(width: 3, height: 3)
                    Text(c.place.lowercased())
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                }
                .foregroundStyle(JN.Palette.ink)
                .padding(.horizontal, 10)
                .frame(height: 26)
                .background(Capsule().fill(.white.opacity(0.9)))
                .glassEffect(.regular.tint(.white.opacity(0.3)), in: Capsule())
                .offset(y: 10)
            }
    }

    private func badge<C: View>(at p: CGPoint, delay: Double, size: CGFloat = 54,
                                @ViewBuilder content: () -> C) -> some View {
        GlassBadge(size: size) { content() }
            .offset(x: p.x, y: p.y + (float ? (p.x > 0 ? -6 : 6) : 0))
            .scaleEffect(fanned ? 1 : 0.2)
            .opacity(fanned ? 1 : 0)
            .animation(reduceMotion ? .easeOut(duration: 0.3) : JN.Motion.pop.delay(0.25 + delay), value: fanned)
    }

    // MARK: Copy

    private var copy: some View {
        VStack(spacing: 12) {
            Eyebrow(text: "Juno")
            Text("You've crossed\npaths before.")
                .font(JN.Font.headline)
                .multilineTextAlignment(.center)
                .foregroundStyle(.white)
                .shadow(color: JN.Palette.skyDeep.opacity(0.3), radius: 12, y: 4)
            Text("See every place you and a friend were,\noften before you even met.")
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .multilineTextAlignment(.center)
                .foregroundStyle(.white.opacity(0.85))
        }
        .opacity(fanned ? 1 : 0)
        .offset(y: fanned ? 0 : 16)
        .animation(reduceMotion ? .easeOut(duration: 0.3) : JN.Motion.smooth.delay(0.2), value: fanned)
    }
}
