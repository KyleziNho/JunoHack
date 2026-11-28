import SwiftUI
import Messages

/// Static images for the alternate (non-live) layouts: what older devices,
/// notifications and the conversation list show instead of the live bubble.
@MainActor
enum BubbleImages {
    static let sealedCaption = "Where have we crossed paths? 🔒"

    static func sealedLayout() -> MSMessageLiveLayout {
        let template = MSMessageTemplateLayout()
        template.caption = sealedCaption
        template.image = render(SealedPoster(), size: CGSize(width: 300, height: 220))
        return MSMessageLiveLayout(alternateLayout: template)
    }

    static func revealedLayout(count: Int, flags: [String]) -> MSMessageLiveLayout {
        let template = MSMessageTemplateLayout()
        template.caption = "We've crossed paths \(count) \(count == 1 ? "time" : "times")"
        template.subcaption = flags.prefix(8).joined()
        template.image = render(RevealedPoster(count: count), size: CGSize(width: 300, height: 220))
        return MSMessageLiveLayout(alternateLayout: template)
    }

    static func render<V: View>(_ view: V, size: CGSize) -> UIImage? {
        let renderer = ImageRenderer(content: view.frame(width: size.width, height: size.height))
        renderer.scale = 3
        return renderer.uiImage
    }
}

/// The sealed envelope on luminous blue, no motion.
struct SealedPoster: View {
    var body: some View {
        ZStack {
            NightBackdrop()
            EnvelopeArt()
                .frame(width: 220)
                .shadow(color: .black.opacity(0.22), radius: 14, y: 10)
        }
        .clipped()
    }
}

/// The opened envelope with its count, for the reveal's alternate layout.
struct RevealedPoster: View {
    var count: Int
    var body: some View {
        ZStack {
            NightBackdrop()
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text("\(count)").font(JM.rounded(72, .heavy))
                Text(count == 1 ? "crossing" : "crossings").font(JM.rounded(26, .bold)).opacity(0.85)
            }
            .foregroundStyle(.white)
        }
        .clipped()
    }
}
