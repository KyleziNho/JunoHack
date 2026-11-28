import SwiftUI

/// Transcript sizes for the live layout.
enum BubbleMetrics {
    static let width: CGFloat = 264
    static let corner: CGFloat = 22

    static func size(for phase: BubblePhase, maxWidth: CGFloat) -> CGSize {
        let w = min(maxWidth > 0 ? maxWidth : width, width)
        switch phase {
        case .compose: return CGSize(width: w, height: 200)
        case .waiting, .sealed, .unlocking, .unlock: return CGSize(width: w, height: 236)
        case .scratch, .revealed: return CGSize(width: w, height: 310)
        }
    }
}

/// The live bubble in the conversation: sealed, scratch or revealed.
struct TranscriptBubble: View {
    @ObservedObject var model: MessagesModel

    var body: some View {
        Group {
            switch model.phase {
            case .compose:
                SealedPoster()
            case .waiting(let friend):
                SealedBubble(side: .sender(friend: friend))
            case .sealed:
                SealedBubble(side: .receiver) { model.open() }
                    .transition(.opacity)
            case .unlocking(let friend):
                SealedBubble(side: .unlocking(friend: friend))
            case .unlock(let friend):
                SealedBubble(side: .unlock(friend: friend)) { model.unlock() }
            case .scratch, .revealed:
                if let content = model.content {
                    ScratchableReveal(content: content, scratching: model.phase == .scratch) {
                        model.finishScratch()
                    }
                }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: BubbleMetrics.corner, style: .continuous))
    }
}

/// The revealed bubble with the foil over it while scratching. The globe is
/// live underneath from the start, so it can be glimpsed spinning through
/// the first scratches, and it is never rebuilt when the foil goes.
struct ScratchableReveal: View {
    var content: RevealContent
    var scratching: Bool
    var globeSize: CGFloat = 236
    var large = false
    var onComplete: () -> Void

    var body: some View {
        ZStack {
            RevealedBubble(content: content, globeSize: globeSize)
            if scratching {
                ScratchOverlay(friendName: content.friendName, flags: content.sharedFlags,
                               brush: large ? 52 : 42, large: large, onComplete: onComplete)
                    .transition(.opacity)
            }
        }
    }
}
