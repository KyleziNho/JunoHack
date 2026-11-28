import SwiftUI

/// Beat 2b (3 to 4s). "Reading your photos": your face and theirs joined by a
/// dotted line, little stamps circling, two counters rolling up. The sky
/// darkens from luminous blue to night on the way to the globe.
struct ScanningView: View {
    var model: AppModel
    @State private var appear = false
    @State private var orbit = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            LinearGradient(colors: [JN.Palette.skyBottom, Color(hex: 0x17205A), JN.Palette.night],
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            VStack(spacing: 34) {
                Spacer()
                ZStack {
                    // Stamps circling the pair.
                    ForEach(Array(model.crossings.prefix(6).enumerated()), id: \.element.id) { i, c in
                        let angle = Double(i) / 6 * 360 + (orbit ? 70 : 0)
                        StampView(asset: c.stampAsset, edge: c.edge, width: 46, aspect: 1.2, shadow: false)
                            .rotationEffect(.degrees(c.tilt * 2))
                            .offset(x: cos(angle * .pi / 180) * 128, y: sin(angle * .pi / 180) * 92)
                            .opacity(appear ? 0.95 : 0)
                            .scaleEffect(appear ? 1 : 0.3)
                            .animation(JN.Motion.stagger(i, base: 0.06), value: appear)
                    }
                    HStack(spacing: 0) {
                        FaceView(assetName: MockData.you.faceAsset, style: MockData.you.face, size: 76)
                        Line()
                            .stroke(.white.opacity(0.8), style: StrokeStyle(lineWidth: 2.5, lineCap: .round, dash: [0.5, 8],
                                                                         dashPhase: orbit ? -40 : 0))
                            .frame(width: 54, height: 2)
                        FaceView(assetName: (model.friend ?? MockData.maya).faceAsset,
                                 style: (model.friend ?? MockData.maya).face, size: 76)
                    }
                    .scaleEffect(appear ? 1 : 0.8)
                }
                .frame(height: 240)

                VStack(spacing: 8) {
                    Text("Reading your photos")
                        .font(.system(size: 26, weight: .heavy, design: .rounded))
                        .foregroundStyle(.white)
                    Text("Only where and when. Never what's in them.")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.7))
                }

                HStack(spacing: 14) {
                    counter(value: model.sync.photos, label: "photos")
                    counter(value: model.sync.places, label: "places")
                }
                .padding(.horizontal, JN.Spacing.gutter + 8)
                Spacer()
                Spacer()
            }
        }
        .onAppear {
            withAnimation(JN.Motion.pop) { appear = true }
            if !reduceMotion {
                withAnimation(.linear(duration: 2.4)) { orbit = true }
            }
        }
    }

    private func counter(value: Int, label: String) -> some View {
        VStack(spacing: 2) {
            CountUp(target: value, duration: 0.85, font: JN.Font.number(34))
            Text(label)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(0.7))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .glassSurface(in: RoundedRectangle(cornerRadius: 24, style: .continuous), tint: .white.opacity(0.05))
    }
}

private struct Line: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.midY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        return p
    }
}
