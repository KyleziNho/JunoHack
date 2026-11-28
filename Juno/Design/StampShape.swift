import SwiftUI

/// Postage-stamp outlines for the photo stamps.
///  • perforated: a stamp torn from a sheet, half-round bites along every edge
///  • scalloped: soft round bumps all the way round, like pinked paper
///  • starburst: a squircle with many small points, a sticker burst
struct StampShape: Shape {
    enum Edge: String, CaseIterable, Codable, Sendable {
        case perforated, scalloped, starburst
    }

    var edge: Edge
    /// Size of a bite or bump relative to the short side (0.03 to 0.07 reads well).
    var toothScale: CGFloat = 0.045

    func path(in rect: CGRect) -> Path {
        switch edge {
        case .perforated: return edgeWalk(in: rect, outward: false, gap: 1.05)
        case .scalloped: return edgeWalk(in: rect, outward: true, gap: 0)
        case .starburst: return starburst(in: rect)
        }
    }

    /// The tooth radius for a rect, clamped so tiny stamps still read.
    func toothRadius(for rect: CGRect) -> CGFloat {
        max(2.2, min(10, min(rect.width, rect.height) * toothScale))
    }

    /// Walks the rectangle clockwise; on every edge places evenly spaced
    /// semicircles (inward bites or outward bumps) joined by straight runs.
    private func edgeWalk(in rect: CGRect, outward: Bool, gap: CGFloat) -> Path {
        let r = toothRadius(for: rect)
        // Bumps grow outward, so pull the base rect in to stay inside `rect`.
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
            let pitch = 2 * r + gap * r * 2
            let count = max(2, Int((length / pitch).rounded()))
            let step = length / CGFloat(count)
            for k in 0..<count {
                let c = CGPoint(x: a.x + u.x * step * (CGFloat(k) + 0.5), y: a.y + u.y * step * (CGFloat(k) + 0.5))
                let rr = outward ? step / 2 : r
                path.addLine(to: CGPoint(x: c.x - u.x * rr, y: c.y - u.y * rr))
                let segments = 14
                for s in 1...segments {
                    let phi = CGFloat.pi * CGFloat(s) / CGFloat(segments)
                    path.addLine(to: CGPoint(x: c.x + rr * (-cos(phi) * u.x + sin(phi) * n.x),
                                             y: c.y + rr * (-cos(phi) * u.y + sin(phi) * n.y)))
                }
            }
            path.addLine(to: b)
        }
        path.closeSubpath()
        return path
    }

    /// A squircle with alternating radii: lots of small soft points.
    private func starburst(in rect: CGRect) -> Path {
        let r = toothRadius(for: rect) * 0.9
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let a = rect.width / 2, b = rect.height / 2
        let perimeter = 2 * (rect.width + rect.height)
        let points = max(24, Int(perimeter / (r * 3.2)) / 2 * 2)
        let exponent: CGFloat = 5          // squircle-ish
        var path = Path()
        let samples = points * 4
        for i in 0...samples {
            let t = CGFloat(i) / CGFloat(samples) * 2 * .pi
            let ct = cos(t), st = sin(t)
            // Superellipse radius at angle t.
            let denom = pow(pow(abs(ct) / a, exponent) + pow(abs(st) / b, exponent), 1 / exponent)
            let base = 1 / max(denom, 0.0001)
            // Rounded zigzag: |sin| makes soft tips rather than needle points.
            let wave = abs(sin(t * CGFloat(points) / 2))
            let radius = base - r * 1.25 * (1 - pow(wave, 0.6))
            let p = CGPoint(x: center.x + ct * radius, y: center.y + st * radius)
            if i == 0 { path.move(to: p) } else { path.addLine(to: p) }
        }
        path.closeSubpath()
        return path
    }
}

#Preview {
    HStack(spacing: 24) {
        ForEach(StampShape.Edge.allCases, id: \.self) { edge in
            StampShape(edge: edge).fill(JN.Palette.paper).frame(width: 90, height: 112)
        }
    }
    .padding(40)
    .background(JN.Palette.cobalt)
}
