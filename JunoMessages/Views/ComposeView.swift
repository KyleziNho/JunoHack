import SwiftUI

/// Compact presentation: the envelope, one line, one button. A long press on
/// the envelope shows the hidden demo controls.
struct ComposeView: View {
    @ObservedObject var model: MessagesModel
    @State private var showsControls = false

    var body: some View {
        ZStack {
            NightBackdrop().ignoresSafeArea()
            VStack(spacing: 18) {
                HStack(spacing: 16) {
                    EnvelopeArt()
                        .frame(width: 120)
                        .shadow(color: .black.opacity(0.35), radius: 10, y: 8)
                        .wobble(3)
                        .onLongPressGesture(minimumDuration: 0.8) {
                            withAnimation(JM.Motion.snappy) { showsControls.toggle() }
                        }
                    Text("where have we crossed paths?")
                        .font(JM.rounded(22, .bold))
                        .foregroundStyle(.white)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Button { model.sendSealed() } label: {
                    Label("send a sealed bubble", systemImage: "lock.fill")
                        .font(JM.rounded(18, .semibold))
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.glassProminent)
                .controlSize(.extraLarge)
                .tint(JM.Palette.skyBottom)
                .accessibilityHint("Puts a sealed bubble in the message field")
                if showsControls { controls.transition(.opacity) }
                if let error = model.lastError {
                    Text(error).font(.footnote).foregroundStyle(.white.opacity(0.7))
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        }
    }

    /// Demo-only switches (hidden).
    private var controls: some View {
        VStack(spacing: 10) {
            Picker("Demo person", selection: $model.seedChoice) {
                ForEach(SeedChoice.allCases) { Text($0.label).tag($0) }
            }
            .pickerStyle(.segmented)
            Toggle("Private set intersection (3 turns)", isOn: Binding(
                get: { DemoSettings.usePSI }, set: { DemoSettings.usePSI = $0; model.objectWillChange.send() }))
            HStack {
                Button("Bubble harness") { model.showsHarness = true; model.expand() }
                Spacer()
                Button("Reset bubbles") { model.resetLocalState() }
            }
            .buttonStyle(.glass)
        }
        .font(.system(size: 14, weight: .semibold))
        .foregroundStyle(.white)
        .padding(12)
        .glassEffect(.regular, in: .rect(cornerRadius: 18))
    }
}
