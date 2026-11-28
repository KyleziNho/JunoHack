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
                manager.focus(on: focus, zoom: 1, duration: 0.01, lift: 0.1)
                guard !still else { return }
                Task {
                    try? await Task.sleep(for: .seconds(2.2))
                    manager.resumeSpin()
                }
            }
            .accessibilityHidden(true)
    }
}

/// Transcript bubble, revealed: the tiny globe and the count. Nothing else.
struct RevealedBubble: View {
    var content: RevealContent
    var globeSize: CGFloat = 236

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            NightBackdrop()
            VStack(spacing: 0) {
                MiniGlobe(shared: content.sharedAlpha3, latitude: content.heroLatitude,
                          longitude: content.heroLongitude, still: reduceMotion)
                    .frame(width: globeSize, height: globeSize)
                HStack(alignment: .firstTextBaseline, spacing: 7) {
                    Text("\(content.count)")
                        .font(JM.rounded(globeSize > 250 ? 64 : 52, .heavy))
                    Text(content.crossingsWord)
                        .font(JM.rounded(globeSize > 250 ? 26 : 22, .bold))
                        .opacity(0.85)
                }
                .foregroundStyle(.white)
                .padding(.top, -14)
                Spacer(minLength: 0)
            }
            .padding(.top, 4)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("You and \(content.friendName) have crossed paths \(content.count) times.")
        .accessibilityHint("Double tap for the full story")
        .accessibilityAddTraits(.isButton)
    }
}
