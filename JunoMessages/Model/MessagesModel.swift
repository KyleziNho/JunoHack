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
    /// PSI: I've answered; the sender's phone has to finish the maths.
    case unlocking(friend: String)
    /// PSI: they answered; my phone finishes the maths when I tap.
    case unlock(friend: String)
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

    var inviteID: String? {
        switch payload {
        case .invite(let invite): invite.id
        case .reveal(let result): result.inviteID
        case .psiInvite(let invite): invite.id
        case .psiResponse(let response): response.inviteID
        case .psiFinish(let finish): finish.inviteID
        default: nil
        }
    }

    private func recompute() {
        let oldPhase = phase
        switch payload {
        case .none:
            phase = .compose
            content = nil
        case .psiInvite(let invite):
            content = nil
            if isFromMe { phase = .waiting(friend: DemoSettings.expectedFriendName) }
            else if RevealStore.hasReplied(inviteID: invite.id) { phase = .unlocking(friend: invite.senderName) }
            else { phase = .sealed }
        case .psiResponse(let response):
            content = nil
            if isFromMe {
                let state = BucketCache.shared.loadPSIReceiverState(inviteID: response.inviteID)
                phase = .unlocking(friend: state?.senderName ?? "them")
            } else if let result = RevealStore.result(inviteID: response.inviteID) {
                showResult(result, inviteID: response.inviteID, viewerIsInviter: true)
            } else {
                phase = .unlock(friend: response.receiverName)
            }
        case .psiFinish(let finish):
            if isFromMe, let result = RevealStore.result(inviteID: finish.inviteID) {
                showResult(result, inviteID: finish.inviteID, viewerIsInviter: true)
            } else if !isFromMe, let state = BucketCache.shared.loadPSIReceiverState(inviteID: finish.inviteID) {
                let mine = DemoSettings.snapshot(for: .opener)
                let result = RevealStore.result(inviteID: finish.inviteID)
                    ?? PSI.reveal(finish: finish, state: state, myBuckets: mine.buckets)
                RevealStore.save(result)
                showResult(result, inviteID: finish.inviteID, viewerIsInviter: false)
            } else {
                phase = .unlocking(friend: finish.senderName)
                content = nil
            }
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

    private func showResult(_ result: RevealResult, inviteID: String, viewerIsInviter: Bool) {
        content = RevealContent(result: result, viewerIsInviter: viewerIsInviter, useDemoDetail: DemoSettings.isDemo)
        phase = RevealStore.isScratched(inviteID: inviteID, viewer: viewer) ? .revealed : .scratch
    }

    // MARK: Sending the sealed bubble

    func sendSealed() {
        guard let conversation else { lastError = "No conversation"; return }
        let snapshot = DemoSettings.snapshot(for: .composer)
        if DemoSettings.usePSI { sendPSIInvite(snapshot, conversation: conversation); return }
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

    // MARK: PSI (secondary path, three turns)

    private func sendPSIInvite(_ snapshot: BucketSnapshot, conversation: MSConversation) {
        do {
            let (invite, secret) = try PSI.makeInvite(buckets: snapshot.buckets,
                                                      senderName: DemoSettings.displayName(for: snapshot, role: .composer),
                                                      senderCountry: snapshot.homeCountry ?? "GB")
            try BucketCache.shared.savePSISecret(secret)
            let message = MSMessage(session: MSSession())
            message.url = JunoMessage.psiInvite(invite).url
            message.layout = BubbleImages.sealedLayout()
            message.summaryText = "Sent a sealed Juno bubble"
            conversation.insert(message) { [weak self] error in
                Task { @MainActor in if error == nil { self?.requestStyle(.compact) } }
            }
        } catch {
            lastError = "Couldn't seal it: \(error)"
        }
    }

    /// PSI turn 2 (receiver): blind my side and send it back.
    private func respondPSI(_ invite: PSI.Invite) {
        let mine = DemoSettings.snapshot(for: .opener)
        var name = DemoSettings.displayName(for: mine, role: .opener)
        if name == "Your friend" { name = "Maya" }
        do {
            let (response, state) = try PSI.respond(to: invite, myBuckets: mine.buckets, receiverName: name,
                                                    receiverCountry: mine.homeCountry ?? "PT")
            try BucketCache.shared.savePSIReceiverState(state)
            RevealStore.markReplied(inviteID: invite.id)
            send(JunoMessage.psiResponse(response).url, layout: BubbleImages.sealedLayout(),
                 summary: "Opened it. Sealing with maths")
        } catch { lastError = "\(error)" }
        withAnimation(JM.Motion.smooth) { recompute() }
    }

    /// PSI turn 3 (sender): finish, learn the intersection, tell them.
    func unlock() {
        guard case .psiResponse(let response)? = payload,
              let secret = BucketCache.shared.loadPSISecret(inviteID: response.inviteID) else { return }
        let mine = DemoSettings.snapshot(for: .composer)
        do {
            let (finish, result) = try PSI.finish(response: response, secret: secret, myBuckets: mine.buckets)
            RevealStore.save(result)
            send(JunoMessage.psiFinish(finish).url,
                 layout: BubbleImages.revealedLayout(count: result.count, flags: result.sharedFlags),
                 summary: "Unlocked: \(result.count) crossings")
        } catch { lastError = "\(error)" }
        withAnimation(JM.Motion.smooth) { recompute() }
    }

    private func send(_ url: URL, layout: MSMessageLayout, summary: String) {
        guard let conversation else { return }
        let reply = MSMessage(session: message?.session ?? MSSession())
        reply.url = url
        reply.layout = layout
        reply.summaryText = summary
        conversation.send(reply) { error in
            guard error != nil else { return }
            conversation.insert(reply) { _ in }
        }
    }

    // MARK: Opening (receiver)

    /// Tap on a sealed bubble: compute my side on device and put it under the foil.
    func open() {
        if isPreview { withAnimation(JM.Motion.smooth) { phase = .scratch; content = .sample }; return }
        if case .psiInvite(let invite)? = payload { respondPSI(invite); return }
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
