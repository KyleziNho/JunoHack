import SwiftUI

/// The shareable story card (9:16). Pure SwiftUI so ImageRenderer can draw it.
struct ShareCardView: View {
    var friend: Friend
    var crossings: [Crossing]

    static let size = CGSize(width: 360, height: 640)

    var body: some View {
        ZStack {
            JN.Gradient.luminous
            RadialGradient(colors: [.white.opacity(0.35), .clear], center: .init(x: 0.5, y: 0.45),
                           startRadius: 0, endRadius: 260)
            Bokeh()

            VStack(spacing: 0) {
                HStack {
                    Eyebrow(text: "Juno")
                    Spacer()
                    FacePair(you: MockData.you, friend: friend, size: 30)
                }
                .padding(.top, 28)

                Spacer(minLength: 10)

                ZStack {
                    OrbitRings(rotating: false).scaleEffect(0.82)
                    let fan = Array(crossings.suffix(4).enumerated())
                    ForEach(fan, id: \.element.id) { i, c in
                        let spread = Double(i) - Double(fan.count - 1) / 2
                        StampView(asset: c.stampAsset, edge: c.edge, width: 112, aspect: 1.22)
                            .rotationEffect(.degrees(spread * 11), anchor: .bottom)
                            .offset(x: spread * 52, y: abs(spread) * 12)
                    }
                    GreenGlassPill(text: "crossed", symbol: "sparkles", size: .regular)
                        .offset(x: 78, y: -96)
                        .rotationEffect(.degrees(6))
                }
                .frame(height: 230)

                Spacer(minLength: 10)

                HandwrittenText(text: "\(friend.name.lowercased()) and me", size: 34, color: .white)
                Text("crossed paths\n\(crossings.count) times")
                    .font(.system(size: 44, weight: .heavy, design: .rounded))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.white)
                    .lineSpacing(-4)
                    .padding(.top, 2)
                Text("before we even met")
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.85))
                    .padding(.top, 6)

                Spacer(minLength: 10)

                HStack(spacing: 6) {
                    ForEach(crossings) { c in
                        Text(c.flag.isEmpty ? "📍" : c.flag).font(.system(size: 22))
                    }
                }
                .padding(.horizontal, 14)
                .frame(height: 44)
                .background(Capsule().fill(.white.opacity(0.22)))
                .overlay(Capsule().strokeBorder(.white.opacity(0.5), lineWidth: 1))

                Text("find yours on juno")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .tracking(1)
                    .foregroundStyle(.white.opacity(0.75))
                    .padding(.top, 14)
                    .padding(.bottom, 26)
            }
            .padding(.horizontal, 24)
        }
        .frame(width: Self.size.width, height: Self.size.height)
        .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
    }
}

/// The share sheet: a preview of the card and one share action. The image is
/// rendered with ImageRenderer at 3x for crisp 1080x1920 output.
struct ShareSheetView: View {
    var model: AppModel
    @State private var image: Image?
    @State private var appear = false
    @Environment(\.dismiss) private var dismiss

    private var friend: Friend { model.friend ?? MockData.maya }

    var body: some View {
        VStack(spacing: 18) {
            HStack {
                Text("Share card")
                    .font(.system(size: 20, weight: .heavy, design: .rounded))
                Spacer()
                Button { dismiss() } label: { Image(systemName: "xmark") }
                    .buttonStyle(GlassIconStyle(size: 40))
                    .accessibilityLabel("Close")
            }
            .padding(.top, 20)

            GeometryReader { geo in
                let scale = min(geo.size.width / ShareCardView.size.width, geo.size.height / ShareCardView.size.height)
                ShareCardView(friend: friend, crossings: model.crossings)
                    .scaleEffect(scale * (appear ? 1 : 0.9))
                    .rotationEffect(.degrees(appear ? 0 : -3))
                    .frame(width: geo.size.width, height: geo.size.height)
                    .shadow(color: .black.opacity(0.35), radius: 24, y: 14)
            }

            if let image {
                ShareLink(item: image,
                          subject: Text("\(friend.name) and me"),
                          message: Text("We've crossed paths \(model.crossings.count) times"),
                          preview: SharePreview("Crossed paths \(model.crossings.count) times", image: image)) {
                    Label("Share", systemImage: "square.and.arrow.up")
                }
                .buttonStyle(PrimaryCapsuleStyle(tint: JN.Palette.cobalt, label: .white))
            } else {
                ProgressView().frame(height: 58)
            }
        }
        .padding(.horizontal, JN.Spacing.gutter + 4)
        .padding(.bottom, 8)
        .foregroundStyle(.white)
        .onAppear {
            withAnimation(JN.Motion.pop.delay(0.1)) { appear = true }
            render()
        }
    }

    private func render() {
        let renderer = ImageRenderer(content: ShareCardView(friend: friend, crossings: model.crossings))
        renderer.scale = 3
        if let ui = renderer.uiImage {
            image = Image(uiImage: ui)
        }
    }
}
