import SwiftUI

/// Beat 5 (13 to 14s). "Your crossings": a passport page of stamps in date
/// order, each with a tiny handwritten caption, and an inky postmark.
struct PassportView: View {
    var model: AppModel
    @State private var shown = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var friend: Friend { model.friend ?? MockData.maya }
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 3)

    var body: some View {
        ZStack {
            PaperBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    header
                    LazyVGrid(columns: columns, spacing: 18) {
                        ForEach(Array(model.crossings.enumerated()), id: \.element.id) { i, c in
                            cell(c, index: i)
                        }
                        nextSlot
                            .opacity(shown ? 1 : 0)
                            .animation(.smooth.delay(0.5), value: shown)
                    }
                    .padding(.top, 22)
                }
                .padding(.horizontal, JN.Spacing.gutter)
                .padding(.bottom, 120)
            }
            .scrollIndicators(.hidden)
            .safeAreaInset(edge: .top) { topBar }
            .safeAreaInset(edge: .bottom) {
                Button {
                    Haptics.tap(); model.showShare = true
                } label: {
                    Label("Share your map", systemImage: "square.and.arrow.up")
                }
                .buttonStyle(PrimaryCapsuleStyle(tint: JN.Palette.cobalt, label: .white))
                .padding(.horizontal, JN.Spacing.gutter + 4)
                .padding(.bottom, 6)
                .demoAnchor("share", in: model)
            }
        }
        .environment(\.colorScheme, .light)
        .onAppear { withAnimation(.smooth) { shown = true } }
    }

    private var topBar: some View {
        HStack {
            Button { model.backToGlobe() } label: { Image(systemName: "chevron.left") }
                .buttonStyle(GlassIconStyle(foreground: JN.Palette.ink))
                .accessibilityLabel("Back to globe")
            Spacer()
            Eyebrow(text: "Passport", color: JN.Palette.inkSoft)
            Spacer()
            Color.clear.frame(width: 44, height: 44)
        }
        .padding(.horizontal, JN.Spacing.gutter)
    }

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Your crossings\nwith \(friend.name)")
                    .font(.system(size: 32, weight: .heavy, design: .rounded))
                    .foregroundStyle(JN.Palette.ink)
                HStack(spacing: 8) {
                    FacePair(you: MockData.you, friend: friend, size: 30)
                    GreenGlassPill(text: "\(model.crossings.count) times", symbol: "sparkles", size: .small)
                    Text("since \(model.crossings.first?.year ?? "2018")")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundStyle(JN.Palette.inkSoft)
                }
            }
            Spacer(minLength: 0)
            Postmark(top: "Juno", bottom: "Crossed", color: JN.Palette.cobalt, size: 84)
                .rotationEffect(.degrees(-14))
                .offset(x: 6, y: -4)
        }
        .padding(.top, 8)
    }

    private func cell(_ c: Crossing, index: Int) -> some View {
        Button { model.open(c); model.backToGlobe() } label: {
            VStack(spacing: 2) {
                StampView(asset: c.stampAsset, edge: c.edge, width: 92, aspect: 1.2,
                          caption: c.shortCaption, captionColor: JN.Palette.ink)
                    .rotationEffect(.degrees(c.tilt))
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.junoPressable)
        .scaleEffect(shown ? 1 : 0.6)
        .opacity(shown ? 1 : 0)
        .rotationEffect(.degrees(shown || reduceMotion ? 0 : -12))
        .animation(reduceMotion ? .easeOut(duration: 0.25) : JN.Motion.stagger(index, base: 0.05).delay(0.1), value: shown)
        .accessibilityLabel("\(c.place), \(c.monthLabel), \(c.distancePill)")
    }

    private var nextSlot: some View {
        VStack(spacing: 6) {
            RoundedRectangle(cornerRadius: 6)
                .strokeBorder(JN.Palette.inkSoft.opacity(0.5), style: StrokeStyle(lineWidth: 1.5, dash: [5, 5]))
                .frame(width: 84, height: 104)
                .overlay(Image(systemName: "plus").font(.system(size: 20, weight: .bold)).foregroundStyle(JN.Palette.inkSoft))
            HandwrittenText(text: "the next one?", size: 15, color: JN.Palette.inkSoft)
        }
        .frame(maxWidth: .infinity)
    }
}

/// Warm cream paper: imported texture if present, else a drawn one.
struct PaperBackground: View {
    var body: some View {
        ZStack {
            JN.Palette.paper
            if let texture = ArtLibrary.image(named: "paper") {
                Image(uiImage: texture).resizable().scaledToFill().opacity(0.9)
            } else {
                // Faint guilloche lines, like a passport page.
                Canvas { ctx, size in
                    for i in 0..<26 {
                        var p = Path()
                        let y0 = CGFloat(i) * 38
                        p.move(to: CGPoint(x: 0, y: y0))
                        stride(from: 0, through: size.width, by: 8).forEach { x in
                            p.addLine(to: CGPoint(x: x, y: y0 + sin(x / 34 + CGFloat(i)) * 9))
                        }
                        ctx.stroke(p, with: .color(JN.Palette.cobalt.opacity(0.06)), lineWidth: 1)
                    }
                }
            }
        }
        .ignoresSafeArea()
    }
}
