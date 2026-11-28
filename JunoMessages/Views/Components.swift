import SwiftUI

// MARK: - Crossed pill

/// The "crossed" pill: native Liquid Glass tinted green, rounded bold
/// lowercase label.
struct CrossedPill: View {
    var text: String

    var body: some View {
        Text(text.lowercased())
            .font(.system(size: 15, weight: .bold, design: .rounded))
            .foregroundStyle(.white)
            .lineLimit(1)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .glassEffect(.regular.tint(JM.Palette.crossed), in: .capsule)
    }
}

// MARK: - Stamp

/// Postage-stamp outline: perforated bites or scalloped bumps. Used as a
/// mask, so the edge is the photo's own edge.
struct PostageStampShape: Shape {
    enum Edge: CaseIterable { case perforated, scalloped }
    var edge: Edge = .perforated
    var toothScale: CGFloat = 0.03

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

/// A full-bleed stamp: the photo fills it and the perforated edge is its
/// mask. One soft contact shadow.
struct StampPhoto: View {
    var image: UIImage?
    var place: String
    var edge: PostageStampShape.Edge = .perforated

    var body: some View {
        Group {
            if let image {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                JM.Palette.cobalt
            }
        }
        .clipShape(PostageStampShape(edge: edge))
        .shadow(color: .black.opacity(0.35), radius: 14, y: 10)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Photo stamp, \(place)")
    }
}

// MARK: - Flourish

/// The one flourish at the moment of reveal: a few shared-country flags pop
/// up and fall away. Plays once per change of `trigger`.
struct FlagBurst: View {
    var flags: [String]
    var trigger: Int
    var count = 8

    @State private var start: Date?

    private struct Piece { let flag: String; let angle: Double; let speed: Double }

    private var pieces: [Piece] {
        guard !flags.isEmpty else { return [] }
        var rng = SeededRandom(seed: UInt64(trigger) &+ 7)
        return (0..<count).map { i in
            Piece(flag: flags[i % flags.count],
                  angle: -Double.pi / 2 + (rng.next() - 0.5) * 1.8,
                  speed: 160 + rng.next() * 120)
        }
    }

    var body: some View {
        TimelineView(.animation(paused: start == nil)) { timeline in
            Canvas { ctx, size in
                guard let start else { return }
                let t = timeline.date.timeIntervalSince(start)
                guard t < 1.3 else { return }
                let origin = CGPoint(x: size.width / 2, y: size.height * 0.45)
                for piece in pieces {
                    let x = origin.x + cos(piece.angle) * piece.speed * t
                    let y = origin.y + sin(piece.angle) * piece.speed * t + 380 * t * t
                    var c = ctx
                    c.opacity = max(0, 1 - max(0, t - 0.7) / 0.6)
                    c.draw(Text(piece.flag).font(.system(size: 20)), at: CGPoint(x: x, y: y))
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .onChange(of: trigger) { _, _ in
            start = .now
            Task { try? await Task.sleep(for: .seconds(1.4)); start = nil }
        }
    }
}

/// Deterministic randomness (SplitMix64).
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

/// Night navy, nothing else: the globe brings the light.
struct NightBackdrop: View {
    var body: some View {
        JM.Gradient.night.accessibilityHidden(true)
    }
}
