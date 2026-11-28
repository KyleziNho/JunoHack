import SwiftUI

/// Beat 4 (10 to 13s). The tapped stamp lifts into a big polaroid-like card
/// with a bold coloured frame, a fat handwritten caption and the green pill.
/// Everything behind it blurs.
struct CrossingDetailView: View {
    var model: AppModel
    var crossing: Crossing
    var namespace: Namespace.ID
    @State private var shown = false

    private var friend: Friend { model.friend ?? MockData.maya }
    private var hasFriendPhoto: Bool { ArtLibrary.image(named: crossing.friendStampAsset) != nil }

    var body: some View {
        ZStack {
            Rectangle()
                .fill(.ultraThinMaterial)
                .overlay(JN.Palette.nightDeep.opacity(0.35))
                .ignoresSafeArea()
                .opacity(shown ? 1 : 0)
                .onTapGesture { model.closeDetail() }

            VStack(spacing: 22) {
                card
                    .matchedGeometryEffect(id: crossing.id, in: namespace)
                    .rotationEffect(.degrees(shown ? -2 : crossing.tilt))

                HStack(spacing: 10) {
                    person(MockData.you, time: crossing.youTime)
                    Image(systemName: "arrow.left.and.right")
                        .font(.system(size: 13, weight: .heavy))
                        .foregroundStyle(.white.opacity(0.7))
                    person(friend, time: crossing.friendTime)
                }
                .opacity(shown ? 1 : 0)
                .offset(y: shown ? 0 : 16)
            }
            .padding(.horizontal, 28)

            VStack {
                HStack {
                    Spacer()
                    Button { model.closeDetail() } label: { Image(systemName: "xmark") }
                        .buttonStyle(.junoIcon)
                        .accessibilityLabel("Close")
                }
                Spacer()
            }
            .padding(.horizontal, JN.Spacing.gutter)
            .opacity(shown ? 1 : 0)
        }
        .onAppear {
            withAnimation(.smooth(duration: 0.35).delay(0.05)) { shown = true }
            Haptics.soft()
        }
    }

    private var card: some View {
        VStack(alignment: .leading, spacing: 14) {
            ArtImage(name: crossing.stampAsset)
                .frame(maxWidth: .infinity)
                .aspectRatio(1, contentMode: .fit)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay(alignment: .bottomTrailing) {
                    if hasFriendPhoto {
                        StampView(asset: crossing.friendStampAsset, edge: .perforated, width: 92, aspect: 1.15)
                            .rotationEffect(.degrees(7))
                            .offset(x: 16, y: 26)
                            .overlay(alignment: .top) {
                                Text("\(friend.name.lowercased())'s")
                                    .font(Handwriting.font(16))
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 8)
                                    .background(Capsule().fill(crossing.frame))
                                    .rotationEffect(.degrees(7))
                                    .offset(x: 16, y: 8)
                            }
                    }
                }
                .overlay(alignment: .topLeading) {
                    GreenGlassPill(text: crossing.distancePill, symbol: "arrow.left.and.right", size: .regular)
                        .padding(12)
                        .scaleEffect(shown ? 1 : 0.4, anchor: .topLeading)
                        .opacity(shown ? 1 : 0)
                        .animation(JN.Motion.pop.delay(0.25), value: shown)
                }

            VStack(alignment: .leading, spacing: 0) {
                Text("\(crossing.place.lowercased()), \(crossing.monthLabel).")
                    .font(Handwriting.font(40))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text(crossing.detail)
                    .font(Handwriting.font(27))
                    .foregroundStyle(.white.opacity(0.92))
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.top, hasFriendPhoto ? 10 : 0)
            .padding(.trailing, hasFriendPhoto ? 70 : 0)

            HStack(spacing: 8) {
                Image(systemName: "mappin.circle.fill")
                Text(crossing.spot)
                    .lineLimit(1)
                Spacer(minLength: 4)
                Text(crossing.timePill)
                    .font(.system(size: 12, weight: .heavy, design: .rounded))
                    .padding(.horizontal, 9)
                    .frame(height: 22)
                    .background(Capsule().fill(.white.opacity(0.22)))
            }
            .font(.system(size: 13, weight: .semibold, design: .rounded))
            .foregroundStyle(.white.opacity(0.9))
        }
        .padding(16)
        .padding(.bottom, 4)
        .background {
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(crossing.frame.gradient)
                .overlay(
                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                        .strokeBorder(.white.opacity(0.25), lineWidth: 1)
                )
        }
        .shadow(color: .black.opacity(0.45), radius: 30, y: 18)
        .shadow(color: crossing.frame.opacity(0.4), radius: 40)
    }

    private func person(_ f: Friend, time: String) -> some View {
        HStack(spacing: 8) {
            FaceView(assetName: f.faceAsset, style: f.face, size: 30)
            VStack(alignment: .leading, spacing: -1) {
                Text(f.isYou ? "you" : f.name.lowercased())
                    .font(.system(size: 13, weight: .heavy, design: .rounded))
                Text(time)
                    .font(.system(size: 13, weight: .semibold, design: .rounded).monospacedDigit())
                    .opacity(0.75)
            }
            .foregroundStyle(.white)
        }
        .padding(.leading, 5)
        .padding(.trailing, 14)
        .frame(height: 42)
        .glassCapsule(tint: .white.opacity(0.06), interactive: false)
    }
}
