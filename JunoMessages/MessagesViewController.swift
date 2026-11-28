import UIKit
import SwiftUI
import Messages

/// Hosts the SwiftUI extension in all three presentations:
///  - transcript: the live bubble (`MSMessageLiveLayout`), sized by
///    `contentSizeThatFits`
///  - compact: "Send a sealed bubble"
///  - expanded: the scratch stage and the full reveal
final class MessagesViewController: MSMessagesAppViewController {
    private let model = MessagesModel()
    private var host: UIHostingController<RootView>?

    override func viewDidLoad() {
        super.viewDidLoad()
        Fonts.register()
        view.backgroundColor = .clear
        let host = UIHostingController(rootView: RootView(model: model))
        host.view.backgroundColor = .clear
        addChild(host)
        host.view.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(host.view)
        NSLayoutConstraint.activate([
            host.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            host.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            host.view.topAnchor.constraint(equalTo: view.topAnchor),
            host.view.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])
        host.didMove(toParent: self)
        self.host = host

        model.requestStyle = { [weak self] style in
            guard let self, self.presentationStyle != .transcript, self.presentationStyle != style else { return }
            self.requestPresentationStyle(style)
        }
        model.requestResize = { [weak self] in
            guard let self, self.presentationStyle == .transcript else { return }
            // No resize API for live layouts on this SDK; the phase that
            // changes size (sealed to scratch) arrives as a new message, so
            // this only nudges the preferred size.
            self.preferredContentSize = BubbleMetrics.size(for: self.model.phase, maxWidth: self.view.bounds.width)
        }
        model.dismiss = { [weak self] in self?.dismiss() }
    }

    // MARK: Conversation

    override func willBecomeActive(with conversation: MSConversation) {
        super.willBecomeActive(with: conversation)
        model.load(conversation: conversation, style: presentationStyle)
    }

    override func didSelect(_ message: MSMessage, conversation: MSConversation) {
        super.didSelect(message, conversation: conversation)
        model.load(conversation: conversation, style: presentationStyle)
    }

    override func didReceive(_ message: MSMessage, conversation: MSConversation) {
        super.didReceive(message, conversation: conversation)
        if presentationStyle == .transcript { model.load(conversation: conversation, style: .transcript) }
    }

    override func willTransition(to presentationStyle: MSMessagesAppPresentationStyle) {
        super.willTransition(to: presentationStyle)
        if presentationStyle == .compact { model.showsHarness = false }
    }

    override func didTransition(to presentationStyle: MSMessagesAppPresentationStyle) {
        super.didTransition(to: presentationStyle)
        model.load(conversation: activeConversation, style: presentationStyle)
    }

    // MARK: Live layout

    override func contentSizeThatFits(_ size: CGSize) -> CGSize {
        if presentationStyle == .transcript, model.phase == .compose {
            // Called before willBecomeActive on some paths.
            model.load(conversation: activeConversation, style: .transcript)
        }
        return BubbleMetrics.size(for: model.phase, maxWidth: size.width)
    }
}

/// Switches on the presentation style.
struct RootView: View {
    @ObservedObject var model: MessagesModel

    var body: some View {
        switch model.style {
        case .transcript: TranscriptBubble(model: model)
        case .expanded: ExpandedView(model: model)
        default:
            if model.showsHarness { DebugHarnessView(onClose: { model.showsHarness = false }) }
            else { ComposeView(model: model) }
        }
    }
}
