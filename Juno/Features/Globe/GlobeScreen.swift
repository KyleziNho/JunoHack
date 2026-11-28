import SwiftUI
import ClayGlobe

/// Beat 3 (4 to 10s). The clay globe in the night sky. The camera tours each
/// crossing: a pin drops, a stamp pops beside it, dotted arcs join your path
/// and theirs, and the big counter rolls up. Tap a stamp to lift it.
struct GlobeScreen: View {
    var model: AppModel
    @Namespace private var stamps
    @State private var entered = false

    var body: some View {
        ZStack {
            GlobeNightSky()

            ClayGlobeView(manager: model.globe)
                .overlay {
                    CrossingOverlay(model: model, projection: model.globe.projection, namespace: stamps)
                }
                .ignoresSafeArea()
                .scaleEffect(entered ? 1 : 0.82)
                .offset(y: 24)

            VStack(spacing: 0) {
                header
                Spacer()
                footer
            }
            .padding(.horizontal, JN.Spacing.gutter)
            .opacity(entered ? 1 : 0)

            if let c = model.detail {
                CrossingDetailView(model: model, crossing: c, namespace: stamps)
                    .zIndex(5)
            }
        }
        .onChange(of: model.phase) { _, phase in
            guard phase == .globe, !entered else { return }
            withAnimation(model.reduceMotion ? .easeOut(duration: 0.3) : .spring(response: 0.8, dampingFraction: 0.7)) {
                entered = true
            }
        }
    }

    // MARK: Header: faces + big rolling counter

    private var header: some View {
        let friend = model.friend ?? MockData.maya
        return VStack(spacing: 6) {
            HStack(spacing: 8) {
                FacePair(you: MockData.you, friend: friend, size: 28)
                Text("you and \(friend.name.lowercased())")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
            }
            .padding(.leading, 5)
            .padding(.trailing, 14)
            .frame(height: 38)
            .glassCapsule(tint: .white.opacity(0.06), interactive: false)

            Text("You've crossed paths")
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundStyle(.white.opacity(0.88))
                .padding(.top, 10)
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                RollingNumber(value: model.revealed, font: JN.Font.number(76))
                    .shadow(color: JN.Palette.crossed.opacity(0.55), radius: 18)
                Text(model.revealed == 1 ? "time" : "times")
                    .font(.system(size: 34, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
            }
            .frame(height: 78)
            .animation(.snappy(duration: 0.35), value: model.revealed)
        }
        .padding(.top, 6)
        .accessibilityElement(children: .combine)
    }

    // MARK: Footer: current stop during the tour, actions after it

    @ViewBuilder
    private var footer: some View {
        if model.tourFinished {
            HStack(spacing: 12) {
                Button {
                    model.openPassport()
                } label: {
                    Label("See all crossings", systemImage: "book.closed.fill")
                }
                .buttonStyle(.junoGlass)
                .demoAnchor("allCrossings", in: model)
                Button {
                    Haptics.tap(); model.showShare = true
                } label: {
                    Image(systemName: "square.and.arrow.up")
                }
                .buttonStyle(GlassIconStyle(size: 54))
                .accessibilityLabel("Share")
            }
            .padding(.bottom, 8)
            .transition(.move(edge: .bottom).combined(with: .opacity))
        } else if let id = model.spotlight, let c = model.crossings.first(where: { $0.id == id }) {
            HStack(spacing: 12) {
                Text(c.flag.isEmpty ? "📍" : c.flag).font(.system(size: 26))
                VStack(alignment: .leading, spacing: 0) {
                    Text(c.place)
                        .font(.system(size: 18, weight: .heavy, design: .rounded))
                    Text(c.monthLabel)
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .opacity(0.7)
                }
                .foregroundStyle(.white)
                Spacer(minLength: 8)
                GreenGlassPill(text: c.distancePill, symbol: "arrow.left.and.right")
            }
            .padding(.leading, 16)
            .padding(.trailing, 10)
            .frame(height: 64)
            .glassSurface(in: Capsule(), tint: .white.opacity(0.05))
            .padding(.bottom, 8)
            .id(c.id)
            .transition(.asymmetric(insertion: .scale(scale: 0.9).combined(with: .opacity), removal: .opacity))
        }
    }
}

// MARK: - Overlay drawn over the SceneKit globe

struct CrossingOverlay: View {
    var model: AppModel
    @ObservedObject var projection: GlobeProjection
    var namespace: Namespace.ID

    var body: some View {
        ZStack(alignment: .topLeading) {
            // Arcs first, under the pins.
            ForEach(model.globe.arcs) { arc in
                if let points = projection.arcs[arc.id] {
                    DottedArc(points: points, isFriend: arc.id.hasPrefix("arc-friend"))
                }
            }
            ForEach(Array(model.crossings.prefix(model.revealed).enumerated()), id: \.element.id) { _, c in
                if let p = projection.markers[c.id] {
                    marker(c, at: p)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    @ViewBuilder
    private func marker(_ c: Crossing, at p: ProjectedPoint) -> some View {
        let isSpot = model.spotlight == c.id
        // Fade out as it rolls over the horizon.
        let fade = max(0, min(1, (p.facing + 0.05) / 0.3))
        let rightSide = p.position.x < projection.globeCenter.x + 10
        ZStack {
            PinView(tint: c.frame)
                .position(p.position)
            Group {
                if model.detail?.id != c.id {
                    Button { model.open(c) } label: {
                        StampView(asset: c.stampAsset, edge: c.edge, width: isSpot ? 96 : 40, aspect: 1.2,
                                  caption: isSpot ? c.shortCaption : nil,
                                  captionColor: .white)
                            .matchedGeometryEffect(id: c.id, in: namespace)
                            .rotationEffect(.degrees(c.tilt * (isSpot ? 1.4 : 1)))
                    }
                    .buttonStyle(.junoPressable)
                    .accessibilityLabel("\(c.place), \(c.monthLabel)")
                    .transition(.scale(scale: 0.2, anchor: .bottom).combined(with: .opacity))
                } else {
                    Color.clear.frame(width: 40, height: 48)
                }
            }
            .demoAnchorIf(c.cityKey == "lisbon", id: "stamp-lisbon", model: model)
            .position(x: p.position.x + (isSpot ? (rightSide ? 66 : -66) : 0),
                      y: p.position.y - (isSpot ? 72 : 36))
        }
        .opacity(p.isVisible ? fade : 0)
        .animation(JN.Motion.pop, value: isSpot)
        .allowsHitTesting(p.isVisible && fade > 0.5)
    }
}

extension View {
    @ViewBuilder
    func demoAnchorIf(_ condition: Bool, id: String, model: AppModel) -> some View {
        if condition { demoAnchor(id, in: model) } else { self }
    }
}

/// A glossy little map pin that drops in with a bounce and a ripple.
struct PinView: View {
    var tint: Color
    @State private var landed = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            // Landing ripple.
            Circle()
                .strokeBorder(JN.Palette.crossedGlow, lineWidth: 2)
                .frame(width: 30, height: 30)
                .scaleEffect(landed ? 1.6 : 0.2)
                .opacity(landed ? 0 : 0.9)
            Ellipse()
                .fill(.black.opacity(0.35))
                .frame(width: 10, height: 4)
                .offset(y: 1)
            VStack(spacing: -1) {
                Circle()
                    .fill(RadialGradient(colors: [JN.Palette.crossedGlow, JN.Palette.crossed, JN.Palette.crossedDeep],
                                         center: .init(x: 0.35, y: 0.3), startRadius: 0, endRadius: 9))
                    .frame(width: 15, height: 15)
                    .overlay(Circle().strokeBorder(.white, lineWidth: 2))
                    .shadow(color: JN.Palette.crossed.opacity(0.9), radius: 6)
                Capsule().fill(.white).frame(width: 2.5, height: 9)
            }
            .offset(y: -11 - (landed ? 0 : 60))
            .opacity(landed ? 1 : 0)
        }
        .onAppear {
            withAnimation(reduceMotion ? .easeOut(duration: 0.2) : .spring(response: 0.38, dampingFraction: 0.55)) {
                landed = true
            }
        }
        .allowsHitTesting(false)
    }
}

/// A dotted arc through projected points; hidden where it passes behind the
/// ball. Draws itself on when it first appears.
struct DottedArc: View {
    var points: [ProjectedPoint]
    var isFriend: Bool
    @State private var progress: CGFloat = 0

    var body: some View {
        let color = isFriend ? JN.Palette.crossedGlow : Color.white
        ArcShape(points: points, progress: progress)
            .stroke(color.opacity(0.95), style: StrokeStyle(lineWidth: 3.2, lineCap: .round, dash: [0.1, 7.5]))
            .shadow(color: color.opacity(0.7), radius: 4)
            .allowsHitTesting(false)
            .onAppear { withAnimation(.easeOut(duration: 0.55)) { progress = 1 } }
    }
}

private struct ArcShape: Shape {
    var points: [ProjectedPoint]
    var progress: CGFloat
    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    func path(in rect: CGRect) -> Path {
        // Only the first `progress` of the samples, then only the visible runs.
        let count = Int((CGFloat(points.count) * progress).rounded(.up))
        var p = Path()
        var drawing = false
        for pt in points.prefix(count) {
            if pt.isVisible {
                if drawing { p.addLine(to: pt.position) } else { p.move(to: pt.position); drawing = true }
            } else {
                drawing = false
            }
        }
        return p
    }
}
