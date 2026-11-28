import SwiftUI

/// Beat 2 (2 to 3s). Glass contact chips with faces. Tap one to check.
struct FriendPickerView: View {
    var model: AppModel
    @State private var shown = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 10) {
                Eyebrow(text: "From your contacts")
                Text("Who do you want\nto check?")
                    .font(.system(size: 34, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
                Text("Juno compares your photos with theirs. Only rough places and months, never the photos.")
                    .font(.system(size: 15, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.82))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.top, 36)
            .opacity(shown ? 1 : 0)
            .offset(y: shown ? 0 : 12)

            GlassGroup(spacing: 14) {
                FlowLayout(spacing: 12, lineSpacing: 14) {
                    ForEach(Array(MockData.friends.enumerated()), id: \.element.id) { i, f in
                        chip(f)
                            .scaleEffect(shown ? 1 : 0.6)
                            .opacity(shown ? 1 : 0)
                            .animation(reduceMotion ? .easeOut(duration: 0.25) : JN.Motion.stagger(i, base: 0.05).delay(0.1),
                                       value: shown)
                    }
                }
            }
            .padding(.top, 36)

            Spacer()

            HStack(spacing: 10) {
                Image(systemName: "lock.fill")
                    .font(.system(size: 13, weight: .bold))
                Text("Checked on your phone. Nothing is uploaded.")
                    .font(.system(size: 13, weight: .medium, design: .rounded))
            }
            .foregroundStyle(.white.opacity(0.78))
            .frame(maxWidth: .infinity)
            .padding(.bottom, 16)
            .opacity(shown ? 1 : 0)
        }
        .padding(.horizontal, JN.Spacing.gutter + 4)
        .onAppear { withAnimation(JN.Motion.smooth) { shown = true } }
    }

    private func chip(_ f: Friend) -> some View {
        let selected = model.friend?.id == f.id
        return Button { model.pick(f) } label: {
            HStack(spacing: 10) {
                FaceView(assetName: f.faceAsset, style: f.face, size: 40, ring: selected ? JN.Palette.crossed : .white.opacity(0.9))
                VStack(alignment: .leading, spacing: 1) {
                    Text(f.name)
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                    Text(f.crossings == 1 ? "1 trip in common" : "\(f.crossings) trips in common")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .opacity(0.7)
                }
                .foregroundStyle(selected ? JN.Palette.ink : .white)
                if selected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(.white, JN.Palette.crossed)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .padding(.leading, 6)
            .padding(.trailing, 16)
            .frame(height: 54)
            .background {
                if selected { Capsule().fill(.white) }
            }
            .glassSurface(in: Capsule(), tint: selected ? .white.opacity(0.6) : .white.opacity(0.08), interactive: true)
            .scaleEffect(selected ? 1.06 : 1)
        }
        .buttonStyle(.junoPressable)
        .demoAnchor("chip-\(f.id)", in: model)
        .accessibilityLabel("Check \(f.name)")
    }
}

/// Wraps children onto new lines, left aligned.
struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    var lineSpacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? 360
        var x: CGFloat = 0, y: CGFloat = 0, lineHeight: CGFloat = 0, maxX: CGFloat = 0
        for s in subviews {
            let size = s.sizeThatFits(.unspecified)
            if x > 0, x + size.width > width { x = 0; y += lineHeight + lineSpacing; lineHeight = 0 }
            x += size.width + spacing
            maxX = max(maxX, x - spacing)
            lineHeight = max(lineHeight, size.height)
        }
        return CGSize(width: min(width, maxX), height: y + lineHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX, y = bounds.minY, lineHeight: CGFloat = 0
        for s in subviews {
            let size = s.sizeThatFits(.unspecified)
            if x > bounds.minX, x + size.width > bounds.maxX { x = bounds.minX; y += lineHeight + lineSpacing; lineHeight = 0 }
            s.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            lineHeight = max(lineHeight, size.height)
        }
    }
}
