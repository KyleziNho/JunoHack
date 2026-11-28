import SwiftUI

/// Compact presentation: the one action, "Send a sealed bubble". A long
/// press on the envelope shows the hidden demo controls.
struct ComposeView: View {
    @ObservedObject var model: MessagesModel
    @State private var showsControls = false

    var body: some View {
        ZStack {
            LuminousBackdrop().ignoresSafeArea()
            VStack(spacing: 16) {
                HStack(spacing: 14) {
                    ZStack {
                        PeekingFace(name: "You", tilt: -12).scaleEffect(0.8).offset(x: -40, y: -26)
                        PeekingFace(name: DemoSettings.expectedFriendName ?? "Maya", tilt: 12)
                            .scaleEffect(0.8).offset(x: 40, y: -26)
                        EnvelopeArt().frame(width: 118).wobble(3)
                    }
                    .frame(width: 128, height: 104)
                    .onLongPressGesture(minimumDuration: 0.8) {
                        withAnimation(JM.Motion.snappy) { showsControls.toggle() }
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Where have we crossed paths?")
                            .font(JM.rounded(21, .bold))
                            .foregroundStyle(.white)
                            .fixedSize(horizontal: false, vertical: true)
                        Text("Only places you've both been show up. Each phone works out its own side.")
                            .font(.system(size: 13, weight: .medium, design: .rounded))
                            .foregroundStyle(.white.opacity(0.88))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                Button { model.sendSealed() } label: {
                    Label("Send a sealed bubble", systemImage: "lock.fill")
                }
                .buttonStyle(GlassCapsuleButtonStyle())
                .accessibilityHint("Puts a sealed bubble in the message field")
                if showsControls { controls.transition(.move(edge: .bottom).combined(with: .opacity)) }
                if let error = model.lastError {
                    Text(error).font(.footnote).foregroundStyle(.white.opacity(0.8))
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        }
    }

    private var controls: some View {
        VStack(spacing: 10) {
            Picker("Demo person", selection: $model.seedChoice) {
                ForEach(SeedChoice.allCases) { Text($0.label).tag($0) }
            }
            .pickerStyle(.segmented)
            HStack {
                Button("Bubble harness") { model.showsHarness = true; model.expand() }
                Spacer()
                Button("Reset bubbles") { model.resetLocalState() }
            }
            .font(.system(size: 14, weight: .semibold, design: .rounded))
            .foregroundStyle(.white)
        }
        .padding(12)
        .glassEffect(.regular.tint(.white.opacity(0.1)), in: RoundedRectangle(cornerRadius: 18))
    }
}
