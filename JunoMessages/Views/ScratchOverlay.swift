import SwiftUI

/// The clay scratch layer that sits over the revealed bubble. Rub it away
/// with a finger: a soft-edged mask built from the stroke points and haptic
/// grains tied to finger speed and fresh clay. Past `threshold` cleared it
/// finishes itself with a success haptic and one small burst of flags.
/// Under Reduce Motion it is a single tap that fades.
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
    @State private var burst = 0
    @State private var done = false
    @State private var foilOpacity = 1.0
    @State private var haptics = ScratchHaptics()

    private let columns = 18

    var body: some View {
        GeometryReader { geo in
            let size = geo.size
            ZStack {
                ClayFoil(reduceMotion: reduceMotion, large: large)
                    .mask { ScratchMask(strokes: strokes, brush: brush) }
                    .opacity(foilOpacity)
                    .scaleEffect(done && !reduceMotion ? 1.05 : 1)
                    .contentShape(Rectangle())
                    .gesture(scratch(in: size), isEnabled: !reduceMotion && !done)
                    .onTapGesture { if reduceMotion { complete() } }
                FlagBurst(flags: flags, trigger: burst)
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

    private func complete() {
        guard !done else { return }
        done = true
        haptics.success()
        if !reduceMotion { burst += 1 }
        withAnimation(.easeOut(duration: reduceMotion ? 0.3 : 0.45)) { foilOpacity = 0 }
        Task {
            try? await Task.sleep(for: .seconds(reduceMotion ? 0.35 : 1.3))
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

/// Lilac plasticine and one quiet embossed word.
struct ClayFoil: View {
    var reduceMotion: Bool
    var large = false

    var body: some View {
        ZStack {
            ArtImage(art: .scratchClay, contentMode: .fill) { JM.Palette.lilac }
            Text(reduceMotion ? "tap to reveal" : "scratch")
                .font(JM.rounded(large ? 30 : 22, .heavy))
                .foregroundStyle(JM.Palette.lilacDeep)
                .shadow(color: .white.opacity(0.6), radius: 0, x: -0.8, y: -0.8)
        }
    }
}
