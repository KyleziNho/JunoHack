import SwiftUI

/// The clay/foil scratch layer that sits over the revealed bubble. Rub it
/// away with a finger: a soft-edged mask built from the stroke points, haptic
/// grains tied to finger speed and fresh clay, crumbs that fly off. Past
/// `threshold` cleared it finishes itself with a success haptic and a tiny
/// burst of flags. Under Reduce Motion it is a single tap that fades.
struct ScratchOverlay: View {
    var friendName: String
    var flags: [String]
    var brush: CGFloat = 40
    var threshold: Double = 0.6
    /// Bigger type for the expanded stage.
    var large = false
    var onComplete: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var strokes: [[CGPoint]] = []
    @State private var strokeActive = false
    @State private var cleared = Set<Int>()
    @State private var lastSample: CGPoint = .zero
    @State private var lastTime: Date = .now
    @State private var crumbs: [Crumb] = []
    @State private var burst = 0
    @State private var done = false
    @State private var foilOpacity = 1.0
    @State private var haptics = ScratchHaptics()
    @State private var rng = SeededRandom(seed: 9)

    private let columns = 18

    var body: some View {
        GeometryReader { geo in
            let size = geo.size
            ZStack {
                ClayFoil(friendName: friendName, reduceMotion: reduceMotion, large: large,
                         touched: !strokes.isEmpty)
                    .mask { ScratchMask(strokes: strokes, brush: brush) }
                    .opacity(foilOpacity)
                    .scaleEffect(done && !reduceMotion ? 1.05 : 1)
                    .contentShape(Rectangle())
                    .gesture(scratch(in: size), isEnabled: !reduceMotion && !done)
                    .onTapGesture { if reduceMotion { complete() } }
                CrumbLayer(crumbs: crumbs)
                FlagBurst(flags: flags, trigger: burst, count: large ? 22 : 14)
            }
        }
        .onAppear { haptics.prepare() }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Scratch card covering your crossings with \(friendName)")
        .accessibilityHint(reduceMotion ? "Double tap to reveal" : "Rub to scratch, or double tap to reveal")
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { complete() }
    }

    // MARK: Gesture

    private func scratch(in size: CGSize) -> some Gesture {
        DragGesture(minimumDistance: 0, coordinateSpace: .local)
            .onChanged { value in
                let p = value.location
                if !strokeActive {
                    strokeActive = true
                    strokes.append([p])
                    lastSample = p
                    lastTime = value.time
                    _ = clear(from: p, to: p, in: size)
                    return
                }
                let distance = hypot(p.x - lastSample.x, p.y - lastSample.y)
                guard distance > 1.5 else { return }
                strokes[strokes.count - 1].append(p)
                let dt = max(1.0 / 240, value.time.timeIntervalSince(lastTime))
                let speed = distance / dt
                let fresh = clear(from: lastSample, to: p, in: size)
                haptics.scratch(distance: distance, speed: speed, freshCells: fresh)
                spawnCrumbs(at: p, heading: CGPoint(x: p.x - lastSample.x, y: p.y - lastSample.y),
                            count: fresh > 0 ? min(4, 1 + fresh / 2) : (speed > 500 ? 1 : 0))
                lastSample = p
                lastTime = value.time
                if fraction(in: size) >= threshold { complete() }
            }
            .onEnded { _ in strokeActive = false }
    }

    /// Marks grid cells under the brush along a segment; returns how many
    /// were freshly cleared.
    private func clear(from a: CGPoint, to b: CGPoint, in size: CGSize) -> Int {
        guard size.width > 0, size.height > 0 else { return 0 }
        let cell = size.width / CGFloat(columns)
        let rows = max(1, Int((size.height / cell).rounded()))
        let radius = brush * 0.5
        let length = hypot(b.x - a.x, b.y - a.y)
        let steps = max(1, Int(length / (brush * 0.25)))
        var fresh = 0
        for s in 0...steps {
            let t = CGFloat(s) / CGFloat(steps)
            let p = CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t)
            let c0 = max(0, Int((p.x - radius) / cell)), c1 = min(columns - 1, Int((p.x + radius) / cell))
            let r0 = max(0, Int((p.y - radius) / cell)), r1 = min(rows - 1, Int((p.y + radius) / cell))
            guard c0 <= c1, r0 <= r1 else { continue }
            for r in r0...r1 {
                for c in c0...c1 {
                    let centre = CGPoint(x: (CGFloat(c) + 0.5) * cell, y: (CGFloat(r) + 0.5) * cell)
                    if hypot(centre.x - p.x, centre.y - p.y) <= radius {
                        if cleared.insert(r * columns + c).inserted { fresh += 1 }
                    }
                }
            }
        }
        return fresh
    }

    private func fraction(in size: CGSize) -> Double {
        let cell = size.width / CGFloat(columns)
        let rows = max(1, Int((size.height / cell).rounded()))
        return Double(cleared.count) / Double(columns * rows)
    }

    private func spawnCrumbs(at p: CGPoint, heading: CGPoint, count: Int) {
        guard count > 0 else { return }
        let now = Date.now
        crumbs.removeAll { now.timeIntervalSince($0.born) > 0.9 }
        guard crumbs.count < 60 else { return }
        let len = max(1, hypot(heading.x, heading.y))
        for _ in 0..<count {
            let spread = (rng.next() - 0.5) * 2.2
            let base = Double(atan2(heading.y / len, heading.x / len)) + .pi + spread * 0.6
            let speed = 60 + rng.next() * 140
            crumbs.append(Crumb(origin: p,
                                velocity: CGVector(dx: cos(base) * speed, dy: sin(base) * speed - 90),
                                born: now,
                                size: 2.5 + rng.next() * 4.5,
                                spin: (rng.next() - 0.5) * 8,
                                tone: rng.next()))
        }
    }

    private func complete() {
        guard !done else { return }
        done = true
        haptics.success()
        if !reduceMotion { burst += 1 }
        withAnimation(.easeOut(duration: reduceMotion ? 0.3 : 0.45)) { foilOpacity = 0 }
        Task {
            try? await Task.sleep(for: .seconds(reduceMotion ? 0.35 : 1.5))
            crumbs.removeAll()
            onComplete()
        }
    }
}

// MARK: - Mask

/// White everywhere, with every stroke punched out by a blurred round brush.
struct ScratchMask: View {
    var strokes: [[CGPoint]]
    var brush: CGFloat

    var body: some View {
        Canvas { ctx, size in
            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(.white))
            ctx.blendMode = .destinationOut
            ctx.addFilter(.blur(radius: brush * 0.14))
            for stroke in strokes {
                guard let first = stroke.first else { continue }
                if stroke.count == 1 {
                    ctx.fill(Path(ellipseIn: CGRect(x: first.x - brush / 2, y: first.y - brush / 2,
                                                    width: brush, height: brush)), with: .color(.white))
                } else {
                    var path = Path()
                    path.addLines(stroke)
                    ctx.stroke(path, with: .color(.white),
                               style: StrokeStyle(lineWidth: brush, lineCap: .round, lineJoin: .round))
                }
            }
        }
        .accessibilityHidden(true)
    }
}

// MARK: - Foil

/// Lilac plasticine with a pressed pattern of tiny planes, globes and locks,
/// a soft sheen and an embossed label.
struct ClayFoil: View {
    var friendName: String
    var reduceMotion: Bool
    var large = false
    var touched = false

    var body: some View {
        ZStack {
            ArtImage(art: .scratchClay, contentMode: .fill) { JM.Palette.lilac }
            pattern
            LinearGradient(colors: [.white.opacity(0.32), .clear, JM.Palette.lilacDeep.opacity(0.3)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
            VStack(spacing: large ? 10 : 6) {
                Image(systemName: reduceMotion ? "hand.tap.fill" : "hand.draw.fill")
                    .font(.system(size: large ? 40 : 28, weight: .bold))
                    .modifier(Nudge(active: !reduceMotion && !touched))
                Text(reduceMotion ? "Tap to reveal" : "Scratch to reveal")
                    .font(JM.rounded(large ? 30 : 22, .heavy))
                Text("where you and \(friendName) crossed paths")
                    .font(.system(size: large ? 16 : 12.5, weight: .semibold, design: .rounded))
                    .opacity(0.8)
                    .multilineTextAlignment(.center)
            }
            .foregroundStyle(JM.Palette.lilacDeep.mix(with: .black, by: 0.15))
            .shadow(color: .white.opacity(0.7), radius: 0, x: -0.8, y: -0.8)
            .shadow(color: JM.Palette.lilacDeep.opacity(0.5), radius: 0.5, x: 0.8, y: 1)
            .padding(.horizontal, 20)
            .opacity(touched ? 0.85 : 1)
        }
        .overlay {
            Rectangle().strokeBorder(.white.opacity(0.35), lineWidth: 2).blur(radius: 1)
        }
    }

    private var pattern: some View {
        Canvas { ctx, size in
            let symbols = ["airplane", "globe.europe.africa.fill", "lock.fill", "sparkle"]
            let step: CGFloat = large ? 54 : 40
            var row = 0
            var y: CGFloat = step * 0.4
            while y < size.height {
                var x: CGFloat = (row % 2 == 0 ? 0.3 : 0.8) * step
                var i = row
                while x < size.width {
                    let symbol = ctx.resolve(Image(systemName: symbols[i % symbols.count]))
                    var c = ctx
                    c.opacity = 0.13
                    c.translateBy(x: x, y: y)
                    c.rotate(by: .degrees(Double((i * 37) % 50) - 25))
                    c.draw(symbol, in: CGRect(x: -7, y: -7, width: 14, height: 14))
                    x += step
                    i += 1
                }
                y += step * 0.8
                row += 1
            }
        }
        .foregroundStyle(JM.Palette.lilacDeep)
        .accessibilityHidden(true)
    }
}

/// A small side-to-side hint on the scratch hand, until the first touch.
private struct Nudge: ViewModifier {
    var active: Bool
    func body(content: Content) -> some View {
        if active {
            content.phaseAnimator([0.0, -10, 10, 0]) { view, x in
                view.offset(x: x).rotationEffect(.degrees(x * 0.8))
            } animation: { x in
                x == 0 ? .easeInOut(duration: 0.5).delay(0.8) : .easeInOut(duration: 0.28)
            }
        } else {
            content
        }
    }
}

// MARK: - Crumbs

struct Crumb {
    var origin: CGPoint
    var velocity: CGVector
    var born: Date
    var size: CGFloat
    var spin: Double
    var tone: Double
}

/// Little clay crumbs that fly off the finger and fall.
struct CrumbLayer: View {
    var crumbs: [Crumb]

    var body: some View {
        TimelineView(.animation(paused: crumbs.isEmpty)) { timeline in
            Canvas { ctx, _ in
                let now = timeline.date
                for crumb in crumbs {
                    let t = now.timeIntervalSince(crumb.born)
                    guard t < 0.9 else { continue }
                    let x = crumb.origin.x + crumb.velocity.dx * t
                    let y = crumb.origin.y + crumb.velocity.dy * t + 0.5 * 900 * t * t
                    var c = ctx
                    c.opacity = max(0, 1 - t / 0.9)
                    c.translateBy(x: x, y: y)
                    c.rotate(by: .radians(crumb.spin * t))
                    let s = crumb.size
                    let rect = CGRect(x: -s / 2, y: -s * 0.4, width: s, height: s * 0.8)
                    let colour = crumb.tone < 0.7 ? JM.Palette.lilac : JM.Palette.lilacDeep
                    c.fill(Path(roundedRect: rect, cornerRadius: s * 0.35), with: .color(colour))
                    c.fill(Path(ellipseIn: rect.insetBy(dx: s * 0.2, dy: s * 0.2).offsetBy(dx: -s * 0.1, dy: -s * 0.1)),
                           with: .color(.white.opacity(0.35)))
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
