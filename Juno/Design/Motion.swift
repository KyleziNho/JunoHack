import SwiftUI

/// A number that rolls digit by digit when it changes.
struct RollingNumber: View {
    var value: Int
    var font: Font = JN.Font.number(64)
    var color: Color = .white
    var grouping = true

    var body: some View {
        Text(grouping ? value.formatted(.number) : "\(value)")
            .font(font)
            .foregroundStyle(color)
            .contentTransition(.numericText(value: Double(value)))
            .monospacedDigit()
    }
}

/// Counts an Int up over time (for the "reading your photos" counters),
/// driving `RollingNumber` with eased steps.
struct CountUp: View {
    var target: Int
    var duration: Double
    var font: Font
    var color: Color = .white
    @State private var shown = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        RollingNumber(value: shown, font: font, color: color)
            .task(id: target) {
                if reduceMotion { shown = target; return }
                let steps = 14
                let start = shown
                for i in 1...steps {
                    let x = Double(i) / Double(steps)
                    let eased = 1 - pow(1 - x, 3)
                    withAnimation(.snappy(duration: 0.12)) { shown = start + Int(Double(target - start) * eased) }
                    try? await Task.sleep(for: .seconds(duration / Double(steps)))
                }
                shown = target
            }
    }
}

/// Thin tilted orbit rings, the onboarding's "things circle the stamps" motif.
struct OrbitRings: View {
    var color: Color = .white
    var rotating = true
    @State private var spin = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            ForEach(0..<3, id: \.self) { i in
                Ellipse()
                    .stroke(color.opacity(0.32 - Double(i) * 0.07),
                            style: StrokeStyle(lineWidth: 1, dash: i == 1 ? [2, 5] : []))
                    .frame(width: 300 + CGFloat(i) * 70, height: 120 + CGFloat(i) * 34)
                    .rotationEffect(.degrees(-14 + Double(i) * 9 + (spin ? 6 : 0)))
            }
        }
        .onAppear {
            guard rotating, !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 6).repeatCount(3, autoreverses: true)) { spin = true }
        }
        .allowsHitTesting(false)
    }
}

/// Soft white bokeh dots for the luminous background.
struct Bokeh: View {
    var body: some View {
        Canvas { ctx, size in
            var rng = SplitMix(seed: 7)
            for _ in 0..<18 {
                let r = CGFloat(rng.next() * 60 + 10)
                let x = CGFloat(rng.next()) * size.width
                let y = CGFloat(rng.next()) * size.height
                let a = rng.next() * 0.16 + 0.04
                ctx.fill(Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)),
                         with: .radialGradient(Gradient(colors: [.white.opacity(a), .white.opacity(0)]),
                                               center: CGPoint(x: x, y: y), startRadius: 0, endRadius: r))
            }
        }
        .allowsHitTesting(false)
    }
}

struct SplitMix {
    var state: UInt64
    init(seed: UInt64) { state = seed }
    mutating func next() -> Double {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        z ^= z >> 31
        return Double(z >> 11) / Double(1 << 53)
    }
}

/// The luminous blue page with bokeh.
struct LuminousBackground: View {
    var body: some View {
        ZStack {
            JN.Gradient.luminous
            RadialGradient(colors: [.white.opacity(0.35), .clear], center: .init(x: 0.5, y: 0.32),
                           startRadius: 0, endRadius: 320)
            Bokeh()
        }
        .ignoresSafeArea()
    }
}

/// Demo-mode touch indicator: a soft ring where a scripted tap lands, so the
/// screen recording shows what was pressed.
struct TapRipple: View {
    var point: CGPoint
    var serial: Int
    @State private var animate = false

    var body: some View {
        ZStack {
            Circle().fill(.white.opacity(animate ? 0 : 0.45))
                .frame(width: 44, height: 44)
                .scaleEffect(animate ? 1.6 : 0.7)
            Circle().strokeBorder(.white.opacity(animate ? 0 : 0.9), lineWidth: 2)
                .frame(width: 44, height: 44)
                .scaleEffect(animate ? 2.2 : 0.8)
        }
        .position(point)
        .allowsHitTesting(false)
        .id(serial)
        .onAppear { withAnimation(.easeOut(duration: 0.55)) { animate = true } }
    }
}
