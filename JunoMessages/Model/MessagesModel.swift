import SwiftUI
import Messages
import JunoCore
import os

let jmLog = Logger(subsystem: "app.juno.prototype.messages", category: "messages")

/// What a bubble (or the expanded view) is showing.
enum BubblePhase: Equatable {
    /// No Juno message selected: the compose screen.
    case compose
    /// The sender's own sealed bubble.
    case waiting(friend: String?)
    /// A sealed bubble someone sent me.
    case sealed
    /// My overlap is computed and under the foil.
    case scratch
    /// Uncovered.
    case revealed
}

/// The extension's state. One per view controller (the transcript bubble and
/// the compact/expanded app are separate controllers).
@MainActor
final class MessagesModel: ObservableObject {
    @Published var style: MSMessagesAppPresentationStyle = .compact
    @Published private(set) var phase: BubblePhase = .compose
    @Published private(set) var content: RevealContent?
    @Published var seedChoice: SeedChoice = DemoSettings.choice {
        didSet { DemoSettings.choice = seedChoice }
    }
    @Published var showsHarness = false
    @Published private(set) var lastError: String?

    /// Hooks into the hosting controller.
    var requestStyle: (MSMessagesAppPresentationStyle) -> Void = { _ in }
    var requestResize: () -> Void = {}
    var dismiss: () -> Void = {}

    private(set) var conversation: MSConversation?
    private(set) var message: MSMessage?
    private var payload: JunoMessage?
    private var isFromMe = false
    private var pendingResult: RevealResult?
    /// Previews and the debug harness: no conversation, transitions are local.
    private(set) var isPreview = false

    private var viewer: String { conversation?.localParticipantIdentifier.uuidString ?? "local" }

    // MARK: Loading

    func load(conversation: MSConversation?, style: MSMessagesAppPresentationStyle) {
        self.conversation = conversation
        self.style = style
        let selected = conversation?.selectedMessage
        message = selected
        payload = JunoMessage(url: selected?.url)
        if let selected, let conversation {
            isFromMe = selected.senderParticipantIdentifier == conversation.localParticipantIdentifier
        } else {
            isFromMe = false
        }
        // The expanded app opened without tapping a bubble is always compose.
        if style != .transcript && selected == nil { payload = nil }
        recompute()
        jmLog.info("load style=\(style.rawValue) kind=\(self.payload?.kind ?? "none") fromMe=\(self.isFromMe) phase=\(String(describing: self.phase))")
    }

    /// Faces either side of the sealed envelope: sender on the left.
    var sealedFaces: (left: String, right: String) {
        switch payload {
        case .invite(let invite) where !isFromMe:
            let me = DemoSettings.snapshot(for: .opener)
            let mine = DemoSettings.displayName(for: me, role: .opener)
            return (invite.senderName, mine == "Your friend" ? "Maya" : mine)
        default:
            return ("You", DemoSettings.expectedFriendName ?? "friend")
        }
    }

    var inviteID: String? {
        switch payload {
        case .invite(let invite): invite.id
        case .reveal(let result): result.inviteID
        default: nil
        }
    }

    private func recompute() {
        let oldPhase = phase
        switch payload {
        case .none, .psiInvite, .psiResponse, .psiFinish:
            phase = .compose
            content = nil
        case .invite(let invite):
            if isFromMe {
                phase = .waiting(friend: DemoSettings.expectedFriendName)
                content = nil
            } else if let result = RevealStore.result(inviteID: invite.id) {
                content = RevealContent(result: result, viewerIsInviter: false, useDemoDetail: DemoSettings.isDemo)
                phase = RevealStore.isScratched(inviteID: invite.id, viewer: viewer) ? .revealed : .scratch
            } else {
                phase = .sealed
                content = nil
            }
        case .reveal(let result):
            // The reply comes from the opener; the inviter sees it as not from them.
            let viewerIsInviter = !isFromMe
            var shown = result
            if viewerIsInviter {
                let mine = DemoSettings.snapshot(for: .composer)
                let local = result.localised(to: mine.buckets)
                if !local.matches.isEmpty { shown = local }
            }
            content = RevealContent(result: shown, viewerIsInviter: viewerIsInviter, useDemoDetail: DemoSettings.isDemo)
            phase = RevealStore.isScratched(inviteID: result.inviteID, viewer: viewer) ? .revealed : .scratch
        }
        if oldPhase != phase { requestResize() }
    }

    // MARK: Sending the sealed bubble

    func sendSealed() {
        guard let conversation else { lastError = "No conversation"; return }
        let snapshot = DemoSettings.snapshot(for: .composer)
        let invite = SealedInvite.make(buckets: snapshot.buckets,
                                       senderName: DemoSettings.displayName(for: snapshot, role: .composer),
                                       senderCountry: snapshot.homeCountry ?? "GB")
        let message = MSMessage(session: MSSession())
        message.url = JunoMessage.invite(invite).url
        message.layout = BubbleImages.sealedLayout()
        message.summaryText = "Sent a sealed Juno bubble"
        message.accessibilityLabel = "Sealed Juno bubble. Where have we crossed paths?"
        jmLog.info("send sealed invite \(invite.id) digests=\(invite.bucketDigests.count) url=\(message.url?.absoluteString.count ?? 0)")
        conversation.insert(message) { [weak self] error in
            Task { @MainActor in
                if let error { self?.lastError = error.localizedDescription; jmLog.error("insert failed \(error)") }
                else { self?.requestStyle(.compact) }
            }
        }
    }

    // MARK: Opening (receiver)

    /// Tap on a sealed bubble: compute my side on device and put it under the foil.
    func open() {
        if isPreview { withAnimation(JM.Motion.smooth) { phase = .scratch; content = .sample }; return }
        guard case .invite(let invite)? = payload else { return }
        let mine = DemoSettings.snapshot(for: .opener)
        var result = Overlap.compute(myBuckets: mine.buckets, invite: invite,
                                     receiverName: DemoSettings.displayName(for: mine, role: .opener),
                                     receiverCountry: mine.homeCountry ?? "PT")
        if result.receiverName == "Your friend" { result.receiverName = "Maya" }
        RevealStore.save(result)
        pendingResult = result
        jmLog.info("opened invite \(invite.id): \(result.count) matches, \(result.sharedCountries.count) countries")
        // Update the session's bubble in place straight away: the new bubble
        // is taller and arrives under the foil on both sides, so the scratch
        // happens in the updated bubble.
        if !RevealStore.hasReplied(inviteID: invite.id) { sendReveal(result) }
        withAnimation(JM.Motion.smooth) { recompute() }
    }

    /// The foil is gone: remember it, and if I'm the opener, update the
    /// session's bubble in place with the result.
    func finishScratch() {
        if isPreview { withAnimation(JM.Motion.smooth) { phase = .revealed }; return }
        guard let inviteID else { return }
        RevealStore.markScratched(inviteID: inviteID, viewer: viewer)
        withAnimation(JM.Motion.smooth) { recompute() }
    }

    private func sendReveal(_ result: RevealResult) {
        guard let conversation else { return }
        let session = message?.session ?? MSSession()
        let reply = MSMessage(session: session)
        reply.url = JunoMessage.reveal(result).url
        let word = result.count == 1 ? "crossing" : "crossings"
        reply.layout = BubbleImages.revealedLayout(count: result.count, flags: result.sharedFlags)
        reply.summaryText = "Opened: \(result.count) \(word)"
        reply.accessibilityLabel = "Juno reveal. \(result.count) \(word)."
        RevealStore.markReplied(inviteID: result.inviteID)
        conversation.send(reply) { error in
            guard let error else { jmLog.info("reveal sent in place"); return }
            jmLog.error("send failed (\(error.localizedDescription)), inserting instead")
            conversation.insert(reply) { error in
                if let error { jmLog.error("insert failed \(error.localizedDescription)") }
            }
        }
    }

    // MARK: Expanded

    func expand() { requestStyle(.expanded) }

    /// A conversation card drops its prompt into the message field.
    func insertPrompt(_ text: String) {
        conversation?.insertText(text) { error in
            if let error { jmLog.error("insertText failed \(error.localizedDescription)") }
        }
        requestStyle(.compact)
    }

    func resetLocalState() {
        RevealStore.reset()
        recompute()
    }

    // MARK: Harness

    /// Puts the model into a fixed phase for previews and the debug harness.
    static func preview(_ phase: BubblePhase, content: RevealContent? = .sample) -> MessagesModel {
        let model = MessagesModel()
        model.isPreview = true
        model.phase = phase
        model.content = (phase == .scratch || phase == .revealed) ? content : nil
        model.style = .transcript
        return model
    }
}
