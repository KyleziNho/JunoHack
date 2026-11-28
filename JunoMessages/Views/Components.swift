import SwiftUI

// MARK: - Green glass status pill

/// The "crossed" pill: saturated glossy green capsule, inner highlight, soft
/// glow, a tiny SF Symbol and a rounded bold lowercase label.
struct CrossedPill: View {
    var text: String
    var symbol: String = "arrow.up.right"
    var height: CGFloat = 30

    private var font: CGFloat { height * 0.47 }

    var body: some View {
        HStack(spacing: font * 0.35) {
            Image(systemName: symbol).font(.system(size: font * 0.78, weight: .black))
            Text(text.lowercased())
                .font(.system(size: font, weight: .heavy, design: .rounded))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .foregroundStyle(.white)
        .shadow(color: JM.Palette.crossedDeep.opacity(0.8), radius: 0.5, y: 0.5)
        .padding(.horizontal, height * 0.44)
        .frame(height: height)
        .background {
            ZStack {
                Capsule().fill(LinearGradient(
                    colors: [JM.Palette.crossed.mix(with: .white, by: 0.2), JM.Palette.crossed,
                             JM.Palette.crossed.mix(with: .black, by: 0.16)],
                    startPoint: .top, endPoint: .bottom))
                Capsule()
                    .fill(LinearGradient(colors: [.white.opacity(0.75), .white.opacity(0)],
                                         startPoint: .top, endPoint: .center))
                    .padding(.horizontal, height * 0.2)
                    .padding(.top, 1.5)
                    .padding(.bottom, height * 0.46)
                    .blendMode(.screen)
                Capsule().strokeBorder(LinearGradient(
                    colors: [.white.opacity(0.85), .white.opacity(0.1), JM.Palette.crossed.opacity(0.4)],
                    startPoint: .top, endPoint: .bottom), lineWidth: 1)
            }
        }
        .glassEffect(.regular.tint(JM.Palette.crossed.opacity(0.3)), in: Capsule())
        .shadow(color: JM.Palette.crossed.opacity(0.55), radius: height * 0.35, y: height * 0.12)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(text)
    }
}

/// A quiet white-glass capsule for floating labels ("Tap to open").
struct GlassLabel: View {
    var text: String
    var symbol: String?
    var prominent = false

    var body: some View {
        HStack(spacing: 6) {
            if let symbol { Image(systemName: symbol).font(.system(size: 12, weight: .bold)) }
            Text(text).font(.system(size: 14, weight: .bold, design: .rounded)).lineLimit(1)
        }
        .foregroundStyle(prominent ? JM.Palette.skyBottom : .white)
        .padding(.horizontal, 14)
        .frame(height: 32)
        .background(Capsule().fill(prominent ? Color.white.opacity(0.92) : Color.white.opacity(0.16)))
        .glassEffect(.regular.tint(.white.opacity(prominent ? 0.5 : 0.08)), in: Capsule())
        .shadow(color: .black.opacity(prominent ? 0.18 : 0), radius: 8, y: 3)
    }
}

/// The white glass capsule CTA (one per screen).
struct GlassCapsuleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 18, weight: .bold, design: .rounded))
            .foregroundStyle(JM.Palette.skyBottom)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(Capsule().fill(.white.opacity(0.9)))
            .glassEffect(.regular.tint(.white.opacity(0.55)).interactive(), in: Capsule())
            .shadow(color: JM.Palette.skyBottom.opacity(0.35), radius: 16, y: 8)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(JM.Motion.snappy, value: configuration.isPressed)
            .contentShape(Capsule())
    }
}

// MARK: - Stamp

/// Postage-stamp outline: perforated bites or scalloped bumps.
struct PostageStampShape: Shape {
    enum Edge: CaseIterable { case perforated, scalloped }
    var edge: Edge = .perforated
    var toothScale: CGFloat = 0.05

    func path(in rect: CGRect) -> Path {
        let r = max(2.2, min(9, min(rect.width, rect.height) * toothScale))
        let outward = edge == .scalloped
        let base = outward ? rect.insetBy(dx: r, dy: r) : rect
        let corners = [CGPoint(x: base.minX, y: base.minY), CGPoint(x: base.maxX, y: base.minY),
                       CGPoint(x: base.maxX, y: base.maxY), CGPoint(x: base.minX, y: base.maxY)]
        var path = Path()
        path.move(to: corners[0])
        for i in 0..<4 {
            let a = corners[i], b = corners[(i + 1) % 4]
            let length = hypot(b.x - a.x, b.y - a.y)
            let u = CGPoint(x: (b.x - a.x) / length, y: (b.y - a.y) / length)
            let inward = CGPoint(x: -u.y, y: u.x)
            let n = outward ? CGPoint(x: -inward.x, y: -inward.y) : inward
            let pitch = outward ? 2 * r : 4.2 * r
            let count = max(2, Int((length / pitch).rounded()))
            let step = length / CGFloat(count)
            for k in 0..<count {
                let c = CGPoint(x: a.x + u.x * step * (CGFloat(k) + 0.5), y: a.y + u.y * step * (CGFloat(k) + 0.5))
                let rr = outward ? step / 2 : r
                path.addLine(to: CGPoint(x: c.x - u.x * rr, y: c.y - u.y * rr))
                for s in 1...12 {
                    let phi = CGFloat.pi * CGFloat(s) / 12
                    path.addLine(to: CGPoint(x: c.x + rr * (-cos(phi) * u.x + sin(phi) * n.x),
                                             y: c.y + rr * (-cos(phi) * u.y + sin(phi) * n.y)))
                }
            }
            path.addLine(to: b)
        }
        path.closeSubpath()
        return path
    }
}

/// A photo cut into a stamp: cream paper border, the photo inset, slightly
/// rotated, with a soft paper shadow.
struct StampPhoto: View {
    var image: UIImage?
    var place: String
    var edge: PostageStampShape.Edge = .perforated
    var frame: Color = JM.Palette.paper
    var rotation: Double = -3

    var body: some View {
        ZStack {
            PostageStampShape(edge: edge).fill(frame)
            Group {
                if let image {
                    Image(uiImage: image).resizable().scaledToFill()
                } else {
                    LinearGradient(colors: [JM.Palette.skyTop, JM.Palette.cobalt], startPoint: .top, endPoint: .bottom)
                        .overlay(Image(systemName: "photo").font(.title2).foregroundStyle(.white.opacity(0.7)))
                }
            }
            .padding(9)
            .clipShape(RoundedRectangle(cornerRadius: 3))
            .padding(1)
        }
        .compositingGroup()
        .shadow(color: .black.opacity(0.28), radius: 6, y: 4)
        .rotationEffect(.degrees(rotation))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Photo stamp, \(place)")
    }
}

// MARK: - Face

/// A person's face (art agent avatar) or a flag fallback, in a white ring.
struct FaceBadge: View {
    var name: String
    var flag: String
    var size: CGFloat = 34

    var body: some View {
        ZStack {
            Circle().fill(.white)
            if let image = JunoArt.avatar(for: name) {
                Image(uiImage: image).resizable().scaledToFill()
                    .clipShape(Circle()).padding(size * 0.06)
            } else {
                Text(flag.isEmpty ? "🙂" : flag).font(.system(size: size * 0.55))
            }
        }
        .frame(width: size, height: size)
        .overlay(alignment: .bottomTrailing) {
            if !flag.isEmpty {
                Text(flag).font(.system(size: size * 0.34))
                    .offset(x: size * 0.08, y: size * 0.06)
            }
        }
        .shadow(color: .black.opacity(0.25), radius: 4, y: 2)
        .accessibilityHidden(true)
    }
}

// MARK: - Flag confetti

/// A tiny burst of emoji flags from the centre that falls away. Plays once
/// per change of `trigger`.
struct FlagBurst: View {
    var flags: [String]
    var trigger: Int
    var count = 16

    @State private var start: Date?

    private struct Piece { let flag: String; let angle: Double; let speed: Double; let spin: Double; let size: CGFloat }

    private var pieces: [Piece] {
        guard !flags.isEmpty else { return [] }
        var rng = SeededRandom(seed: UInt64(trigger) &+ 7)
        return (0..<count).map { i in
            Piece(flag: flags[i % flags.count],
                  angle: -Double.pi / 2 + (rng.next() - 0.5) * 2.4,
                  speed: 150 + rng.next() * 170,
                  spin: (rng.next() - 0.5) * 720,
                  size: 14 + rng.next() * 10)
        }
    }

    var body: some View {
        TimelineView(.animation(paused: start == nil)) { timeline in
            Canvas { ctx, size in
                guard let start else { return }
                let t = timeline.date.timeIntervalSince(start)
                guard t < 1.6 else { return }
                let origin = CGPoint(x: size.width / 2, y: size.height * 0.55)
                for piece in pieces {
                    let x = origin.x + cos(piece.angle) * piece.speed * t
                    let y = origin.y + sin(piece.angle) * piece.speed * t + 330 * t * t
                    var c = ctx
                    c.opacity = max(0, 1 - max(0, t - 0.9) / 0.7)
                    c.translateBy(x: x, y: y)
                    c.rotate(by: .degrees(piece.spin * t))
                    c.draw(Text(piece.flag).font(.system(size: piece.size)), at: .zero)
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .onChange(of: trigger) { _, _ in
            start = .now
            Task { try? await Task.sleep(for: .seconds(1.7)); start = nil }
        }
    }
}

/// Deterministic randomness (SplitMix64), so particles never re-roll mid-flight.
struct SeededRandom {
    private var state: UInt64
    init(seed: UInt64) { state = seed &+ 0x9E3779B97F4A7C15 }
    mutating func next() -> Double {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        z ^= z >> 31
        return Double(z >> 11) / Double(1 << 53)
    }
}

// MARK: - Backgrounds

/// Luminous blue with soft white bokeh and two thin orbit rings.
struct LuminousBackdrop: View {
    var body: some View {
        ZStack {
            JM.Gradient.luminous
            Circle().fill(.white.opacity(0.35)).frame(width: 140).blur(radius: 40).offset(x: -90, y: -80)
            Circle().fill(JM.Palette.skyTop.opacity(0.7)).frame(width: 180).blur(radius: 50).offset(x: 110, y: 90)
            Ellipse().stroke(.white.opacity(0.22), lineWidth: 1).frame(width: 300, height: 150).rotationEffect(.degrees(-14))
            Ellipse().stroke(.white.opacity(0.14), lineWidth: 1).frame(width: 380, height: 210).rotationEffect(.degrees(-14))
        }
        .accessibilityHidden(true)
    }
}

/// Navy night sky with a few seeded stars (cheap: one Canvas, no animation).
struct NightBackdrop: View {
    var body: some View {
        ZStack {
            JM.Gradient.night
            Canvas { ctx, size in
                var rng = SeededRandom(seed: 42)
                for _ in 0..<60 {
                    let p = CGPoint(x: rng.next() * size.width, y: rng.next() * size.height)
                    let r = 0.4 + rng.next() * 1.1
                    ctx.opacity = 0.25 + rng.next() * 0.6
                    ctx.fill(Path(ellipseIn: CGRect(x: p.x - r, y: p.y - r, width: r * 2, height: r * 2)), with: .color(.white))
                }
            }
            RadialGradient(colors: [JM.Palette.cobalt.opacity(0.35), .clear], center: .init(x: 0.5, y: 0.32),
                           startRadius: 10, endRadius: 170)
        }
        .accessibilityHidden(true)
    }
}
