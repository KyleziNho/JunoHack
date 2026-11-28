import SwiftUI
import JunoCore

/// Expanded presentation: the stage for whatever the tapped bubble is.
struct ExpandedView: View {
    @ObservedObject var model: MessagesModel

    var body: some View {
        Group {
            if model.showsHarness {
                DebugHarnessView(onClose: { model.showsHarness = false })
            } else {
                switch model.phase {
                case .compose:
                    ComposeView(model: model)
                case .waiting(let friend):
                    stage(caption: "Nothing is shown until they open it, and then only the places you share.") {
                        SealedBubble(side: .sender(friend: friend), faces: model.sealedFaces)
                            .frame(width: 330, height: 290)
                            .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
                    }
                case .sealed:
                    stage(caption: "Opening works out your side on this phone.") {
                        SealedBubble(side: .receiver, faces: model.sealedFaces) { model.open() }
                            .frame(width: 330, height: 290)
                            .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
                    }
                case .scratch:
                    if let content = model.content {
                        stage(caption: "Only the places you share are uncovered.") {
                            ScratchableReveal(content: content, scratching: true, globeSize: 270, large: true) {
                                model.finishScratch()
                            }
                            .frame(width: 330, height: 430)
                            .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
                        }
                    }
                case .revealed:
                    if let content = model.content {
                        FullReveal(content: content, onPrompt: model.insertPrompt)
                            .transition(.opacity)
                    }
                }
            }
        }
        .animation(JM.Motion.smooth, value: model.phase)
    }

    private func stage<C: View>(caption: String, @ViewBuilder _ card: () -> C) -> some View {
        ZStack {
            NightBackdrop().ignoresSafeArea()
            VStack(spacing: 18) {
                Text("Where have we crossed paths?")
                    .font(JM.rounded(24, .bold)).foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                card()
                    .shadow(color: .black.opacity(0.35), radius: 20, y: 12)
                Text(caption)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
        }
    }
}

/// The full reveal: hero count, globe, the near-miss timeline with stamp
/// photos and handwritten captions, and swipeable conversation cards.
struct FullReveal: View {
    var content: RevealContent
    var onPrompt: (String) -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            NightBackdrop().ignoresSafeArea()
            ScrollView {
                VStack(spacing: 0) {
                    header
                    MiniGlobe(shared: content.sharedAlpha3, latitude: content.heroLatitude,
                              longitude: content.heroLongitude, still: reduceMotion)
                        .frame(width: 250, height: 250)
                        .padding(.vertical, 4)
                    if !content.sharedFlags.isEmpty {
                        Text(content.sharedFlags.joined(separator: " "))
                            .font(.system(size: 22))
                            .accessibilityLabel("\(content.sharedFlags.count) countries you've both been to")
                    }
                    sectionTitle("Near misses").padding(.top, 28)
                    VStack(spacing: 0) {
                        ForEach(Array(content.nearMisses.enumerated()), id: \.element.id) { index, miss in
                            TimelineRow(miss: miss, index: index, isLast: index == content.nearMisses.count - 1)
                        }
                    }
                    .padding(.horizontal, 20)
                    sectionTitle("Talk about it").padding(.top, 16)
                    cards
                        .padding(.bottom, 40)
                }
            }
            .scrollIndicators(.hidden)
        }
    }

    private var header: some View {
        VStack(spacing: 6) {
            HStack(spacing: -12) {
                FaceBadge(name: content.myName, flag: content.myFlag, size: 58)
                FaceBadge(name: content.friendName, flag: content.friendFlag, size: 58)
            }
            Text("You and \(content.friendName)")
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(0.8))
                .padding(.top, 4)
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text("\(content.count)").font(JM.rounded(76, .heavy))
                Text(content.crossingsWord).font(JM.rounded(30, .bold)).opacity(0.92)
            }
            .foregroundStyle(.white)
            .accessibilityElement(children: .combine)
            CrossedPill(text: content.pill, height: 34)
        }
        .padding(.top, 24)
    }

    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(JM.rounded(22, .bold))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.bottom, 14)
            .accessibilityAddTraits(.isHeader)
    }

    private var cards: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 12) {
                ForEach(Array(content.cards.enumerated()), id: \.element.id) { index, card in
                    Button { onPrompt(card.prompt) } label: {
                        ConversationCardView(card: card, friendName: content.friendName, index: index)
                    }
                    .buttonStyle(.plain)
                    .containerRelativeFrame(.horizontal) { width, _ in width * 0.78 }
                    .accessibilityLabel(card.prompt)
                    .accessibilityHint("Puts this in the message field")
                }
            }
            .scrollTargetLayout()
        }
        .scrollTargetBehavior(.viewAligned)
        .contentMargins(.horizontal, 20)
        .scrollIndicators(.hidden)
    }
}

struct TimelineRow: View {
    var miss: NearMissView
    var index: Int
    var isLast: Bool

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            StampPhoto(image: JunoArt.crossingPhoto(for: miss.bucket.name, friend: index % 2 == 1),
                       place: miss.bucket.name,
                       edge: index % 2 == 0 ? .perforated : .scalloped,
                       rotation: index % 2 == 0 ? -4 : 3.5)
                .frame(width: 98, height: 116)
            VStack(alignment: .leading, spacing: 6) {
                Text(miss.caption)
                    .font(JM.hand(25))
                    .foregroundStyle(JM.Palette.paper)
                    .lineSpacing(-4)
                    .fixedSize(horizontal: false, vertical: true)
                Text(miss.sentence)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.7))
                    .fixedSize(horizontal: false, vertical: true)
                CrossedPill(text: miss.pill, symbol: "location.fill", height: 24)
                    .padding(.top, 2)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 4)
        }
        .padding(.leading, 14)
        .padding(.vertical, 12)
        .background(alignment: .leading) {
            // The rail: a dotted path joining the crossings.
            VStack(spacing: 0) {
                Circle().fill(JM.Palette.crossed).frame(width: 9, height: 9)
                    .shadow(color: JM.Palette.crossedGlow, radius: 5)
                    .padding(.top, 54)
                if !isLast {
                    Line().stroke(.white.opacity(0.28), style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [1, 6]))
                        .frame(width: 2)
                }
            }
            .frame(width: 9)
            .frame(maxHeight: .infinity, alignment: .top)
            .offset(x: -4)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(miss.sentence). \(miss.pill).")
    }

    private struct Line: Shape {
        func path(in rect: CGRect) -> Path {
            Path { p in p.move(to: CGPoint(x: rect.midX, y: rect.minY)); p.addLine(to: CGPoint(x: rect.midX, y: rect.maxY)) }
        }
    }
}

struct ConversationCardView: View {
    var card: ConversationCardModel
    var friendName: String
    var index: Int

    private var colours: (bg: Color, ink: Color, accent: Color) {
        switch index % 3 {
        case 0: (JM.Palette.paper, JM.Palette.ink, JM.Palette.tangerine)
        case 1: (JM.Palette.cobalt, .white, JM.Palette.paper)
        default: (JM.Palette.tangerine, .white, JM.Palette.paper)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(card.emoji).font(.system(size: 34))
            Text(card.prompt)
                .font(JM.rounded(19, .bold))
                .foregroundStyle(colours.ink)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            HStack(spacing: 6) {
                Image(systemName: "arrow.up.circle.fill")
                Text("Ask \(friendName)")
            }
            .font(.system(size: 14, weight: .bold, design: .rounded))
            .foregroundStyle(colours.accent)
        }
        .padding(18)
        .frame(maxWidth: .infinity, minHeight: 190, alignment: .topLeading)
        .background(RoundedRectangle(cornerRadius: 26, style: .continuous).fill(colours.bg))
        .shadow(color: .black.opacity(0.3), radius: 12, y: 8)
    }
}
