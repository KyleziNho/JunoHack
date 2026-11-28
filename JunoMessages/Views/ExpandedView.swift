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
                        SealedBubble(side: .sender(friend: friend))
                            .frame(width: 330, height: 290)
                            .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
                    }
                case .unlocking(let friend):
                    stage(caption: "Sealing with maths. Neither phone can see the other's places.") {
                        SealedBubble(side: .unlocking(friend: friend))
                            .frame(width: 330, height: 290)
                            .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
                    }
                case .unlock(let friend):
                    stage(caption: "Your phone finishes the maths, then you both scratch.") {
                        SealedBubble(side: .unlock(friend: friend)) { model.unlock() }
                            .frame(width: 330, height: 290)
                            .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
                    }
                case .sealed:
                    stage(caption: "Opening works out your side on this phone.") {
                        SealedBubble(side: .receiver) { model.open() }
                            .frame(width: 330, height: 290)
                            .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
                    }
                case .scratch:
                    if let content = model.content {
                        stage(caption: "Only the places you share are uncovered.") {
                            ScratchableReveal(content: content, scratching: true, globeSize: 300, large: true) {
                                model.finishScratch()
                            }
                            .frame(width: 330, height: 390)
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

/// The full reveal: big full-bleed stamps you swipe through, each with its
/// handwritten caption, one green glass pill and one quiet line to ask about it.
struct FullReveal: View {
    var content: RevealContent
    var onPrompt: (String) -> Void

    var body: some View {
        ZStack {
            NightBackdrop().ignoresSafeArea()
            VStack(spacing: 8) {
                Text("\(content.count) \(content.crossingsWord) with \(content.friendName.lowercased())")
                    .font(JM.rounded(22, .bold))
                    .foregroundStyle(.white)
                    .padding(.top, 20)
                    .accessibilityAddTraits(.isHeader)
                TabView {
                    ForEach(Array(content.nearMisses.enumerated()), id: \.element.id) { index, miss in
                        page(miss, index: index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .automatic))
            }
        }
    }

    private func page(_ miss: NearMiss, index: Int) -> some View {
        let prompt = content.cards.first { $0.nearMissID == miss.id }?.prompt
            ?? (content.cards.indices.contains(index) ? content.cards[index].prompt : nil)
        return VStack(spacing: 14) {
            StampPhoto(image: JunoArt.crossingPhoto(for: miss.bucket.name),
                       place: miss.bucket.name,
                       edge: index % 2 == 0 ? .perforated : .scalloped)
                .frame(width: 290, height: 340)
            Text(miss.caption)
                .font(JM.hand(30))
                .foregroundStyle(JM.Palette.paper)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 28)
            CrossedPill(text: miss.pill)
            if let prompt {
                Button { onPrompt(prompt) } label: {
                    Label(prompt, systemImage: "arrow.up.message")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(.white.opacity(0.65))
                        .multilineTextAlignment(.center)
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 28)
                .accessibilityHint("Puts this in the message field")
            }
            Spacer(minLength: 40)
        }
        .padding(.top, 12)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(miss.sentence)
    }
}
