import SwiftUI

/// All bubble states side by side at transcript size, on a Messages-like
/// background, for screenshot checks without driving Messages. Reached from
/// the hidden controls (long-press the envelope in the compact view), and
/// used as the root of the scratchpad harness app.
struct DebugHarnessView: View {
    var onClose: (() -> Void)?
    @State private var generation = 0
    @State private var showsExpanded = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    Text("Bubble harness").font(.title2.bold())
                    Spacer()
                    Button("Reset") { generation += 1 }
                    if let onClose { Button("Done", action: onClose).bold() }
                }
                Grid(horizontalSpacing: 12, verticalSpacing: 14) {
                    GridRow {
                        cell("Sealed, receiver") { TranscriptBubble(model: .preview(.sealed)) }
                        cell("Sealed, sender") { TranscriptBubble(model: .preview(.waiting(friend: "Maya"))) }
                    }
                    GridRow {
                        cell("Scratch (try it)") { TranscriptBubble(model: .preview(.scratch)) }
                        cell("Revealed") { TranscriptBubble(model: .preview(.revealed)) }
                    }
                }
                .id(generation)
                Toggle("Show the full reveal", isOn: $showsExpanded)
                if showsExpanded {
                    FullReveal(content: .sample, onPrompt: { _ in })
                        .frame(height: 1500)
                        .clipShape(RoundedRectangle(cornerRadius: 24))
                }
            }
            .padding(16)
        }
        .background(Color(.systemBackground))
    }

    private func cell<C: View>(_ title: String, @ViewBuilder _ bubble: () -> C) -> some View {
        let scale: CGFloat = 0.68
        let isScratchOrReveal = title.hasPrefix("Scratch") || title.hasPrefix("Revealed")
        let size = BubbleMetrics.size(for: isScratchOrReveal ? .revealed : .sealed, maxWidth: 400)
        return VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.caption.weight(.semibold)).foregroundStyle(.secondary)
            bubble()
                .frame(width: size.width, height: size.height)
                .scaleEffect(scale, anchor: .topLeading)
                .frame(width: size.width * scale, height: size.height * scale, alignment: .topLeading)
        }
    }
}

#Preview("Harness") { DebugHarnessView() }
