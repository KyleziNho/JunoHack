import SwiftUI
import ClayGlobe

/// A small live ClayGlobe: the shared countries planted with flags and
/// glowing green, turned to the headline crossing, then drifting slowly.
/// Uses ClayGlobe's compact mode (quarter-res textures, 30 fps, no camera
/// control) so it is light enough for a transcript bubble.
struct MiniGlobe: View {
    @StateObject private var manager: GlobeManager
    private let focus: GlobeCoordinate
    private let still: Bool

    init(shared: Set<String>, latitude: Double, longitude: Double, still: Bool) {
        let config = GlobeConfiguration(holdsStill: still, showsUSStates: false, autoTour: false, compact: true)
        let manager = GlobeManager(visited: shared, style: .planted, configuration: config)
        manager.glowing = shared
        _manager = StateObject(wrappedValue: manager)
        focus = GlobeCoordinate(latitude: latitude, longitude: longitude)
        self.still = still
    }

    var body: some View {
        ClayGlobeView(manager: manager)
            .onAppear {
                manager.focus(on: focus, zoom: 1, duration: 0.01, lift: 0.12)
                guard !still else { return }
                Task {
                    try? await Task.sleep(for: .seconds(2.2))
                    manager.resumeSpin()
                }
            }
            .accessibilityHidden(true)
    }
}

/// Transcript bubble, revealed: the spinning globe between both faces (with
/// their flags), the big count and the green pill.
struct RevealedBubble: View {
    var content: RevealContent
    var globeSize: CGFloat = 206

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            NightBackdrop()
            VStack(spacing: 0) {
                ZStack {
                    MiniGlobe(shared: content.sharedAlpha3, latitude: content.heroLatitude,
                              longitude: content.heroLongitude, still: reduceMotion)
                        .frame(width: globeSize, height: globeSize)
                    HStack {
                        FaceBadge(name: content.myName, flag: content.myFlag, size: 40)
                            .rotationEffect(.degrees(-8))
                        Spacer()
                        FaceBadge(name: content.friendName, flag: content.friendFlag, size: 40)
                            .rotationEffect(.degrees(8))
                    }
                    .padding(.horizontal, 12)
                    .offset(y: 46)
                }
                .frame(height: globeSize - 10)
                HStack(alignment: .firstTextBaseline, spacing: 7) {
                    Text("\(content.count)")
                        .font(JM.rounded(58, .heavy))
                        .contentTransition(.numericText(value: Double(content.count)))
                    Text(content.crossingsWord)
                        .font(JM.rounded(23, .bold))
                        .opacity(0.92)
                }
                .foregroundStyle(.white)
                .shadow(color: JM.Palette.cobalt.opacity(0.6), radius: 12)
                .padding(.top, -8)
                CrossedPill(text: content.pill, height: 28)
                    .padding(.top, 2)
                Text("tap for the full story")
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.55))
                    .padding(.top, 9)
                Spacer(minLength: 0)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("You and \(content.friendName) have crossed paths \(content.count) times. \(content.pill). Countries in common: \(content.sharedFlags.count).")
        .accessibilityHint("Double tap for the full story")
        .accessibilityAddTraits(.isButton)
    }
}
