import SwiftUI
import ClayGlobe

/// The whole prototype's state. One flow, five beats:
/// onboarding → pick a friend → reading your photos → globe → passport (+ share).
@MainActor
@Observable
final class AppModel {
    enum Phase: Int, Comparable {
        case onboarding, picker, scanning, globe, passport
        static func < (a: Phase, b: Phase) -> Bool { a.rawValue < b.rawValue }
    }

    var phase: Phase = .onboarding
    var friend: Friend?
    let crossings = MockData.crossings
    let sync = PhotoSync()

    /// How many crossings have dropped onto the globe so far.
    var revealed = 0
    /// The newest one (gets the big stamp beside its pin).
    var spotlight: Crossing.ID?
    var tourFinished = false
    /// The stamp lifted into the framed card.
    var detail: Crossing?
    var showShare = false

    /// Demo-mode touch indicator.
    var tapPoint: CGPoint?
    var tapSerial = 0
    /// Frames of things the demo needs to "tap", in global coordinates.
    var anchors: [String: CGRect] = [:]

    let isDemo: Bool
    let reduceMotion: Bool

    /// The globe lives for the whole session (it renders its clay texture
    /// while the onboarding is up, so it is ready the moment it is needed).
    let globe: GlobeManager

    init(isDemo: Bool, reduceMotion: Bool) {
        self.isDemo = isDemo
        self.reduceMotion = reduceMotion
        let config = GlobeConfiguration(holdsStill: reduceMotion, showsUSStates: false, autoTour: false)
        globe = GlobeManager(visited: [], style: .planted, configuration: config)
    }

    // MARK: - Flow

    func start() {
        Haptics.press()
        withAnimation(JN.Motion.smooth) { phase = .picker }
    }

    func pick(_ friend: Friend) {
        Haptics.select()
        withAnimation(JN.Motion.pop) { self.friend = friend }
        Task {
            try? await Task.sleep(for: .seconds(isDemo ? 0.3 : 0.45))
            withAnimation(JN.Motion.smooth) { phase = .scanning }
            async let scan: Void = sync.run(demo: isDemo)
            // The moment is a beat, not a wait: hold it about a second.
            try? await Task.sleep(for: .seconds(isDemo ? 1.15 : 1.6))
            _ = await scan
            Haptics.success()
            withAnimation(.smooth(duration: 0.55)) { phase = .globe }
            if !isDemo { await runTour() }
        }
    }

    /// Camera tours to each crossing in turn: pin drops, stamp pops, arc draws,
    /// counter rolls. Fixed timings so the demo clip is repeatable.
    func runTour(step: Double = 0.74) async {
        revealed = 0
        tourFinished = false
        let quick = reduceMotion
        globe.markers = crossings.map { GlobeMarker(id: $0.id, coordinate: $0.coordinate, altitude: 0.02) }
        try? await Task.sleep(for: .seconds(0.35))
        for (i, c) in crossings.enumerated() {
            globe.focus(on: c.coordinate, zoom: 1.32, duration: quick ? 0.05 : 0.42, lift: 0.12)
            try? await Task.sleep(for: .seconds(quick ? 0.1 : 0.38))
            withAnimation(quick ? .easeOut(duration: 0.2) : JN.Motion.pop) {
                revealed = i + 1
                spotlight = c.id
            }
            if i > 0 {
                // Your path (white, low) and theirs (green, higher) between stops.
                globe.arcs.append(GlobeArc(id: "arc-you-\(i)", from: crossings[i - 1].coordinate,
                                           to: c.coordinate, height: 0.10))
                globe.arcs.append(GlobeArc(id: "arc-friend-\(i)", from: crossings[i - 1].coordinate,
                                           to: c.coordinate, height: 0.2))
            }
            HitchLogger.mark("stop \(i) \(c.place)")
            globe.plant(c.countryAlpha3)
            Haptics.drop()
            try? await Task.sleep(for: .seconds(step - (quick ? 0.1 : 0.38)))
        }
        // Pull back so Europe and the Atlantic face the viewer.
        withAnimation(JN.Motion.smooth) { spotlight = nil }
        globe.focus(on: .init(latitude: 40, longitude: -22), zoom: 1.0, duration: quick ? 0.05 : 0.7, lift: 0.0)
        try? await Task.sleep(for: .seconds(0.5))
        withAnimation(JN.Motion.smooth) { tourFinished = true }
        Haptics.success()
    }

    func open(_ crossing: Crossing) {
        Haptics.press()
        withAnimation(reduceMotion ? .easeInOut(duration: 0.25) : .spring(response: 0.48, dampingFraction: 0.8)) {
            detail = crossing
        }
    }

    func closeDetail() {
        Haptics.tap()
        withAnimation(reduceMotion ? .easeInOut(duration: 0.25) : .spring(response: 0.42, dampingFraction: 0.86)) {
            detail = nil
        }
    }

    func openPassport() {
        Haptics.tap()
        withAnimation(.smooth(duration: 0.5)) {
            detail = nil
            phase = .passport
        }
    }

    func backToGlobe() {
        Haptics.tap()
        withAnimation(.smooth(duration: 0.45)) { phase = .globe }
    }

    // MARK: - Demo touches

    func tap(at point: CGPoint) {
        tapPoint = point
        tapSerial += 1
    }

    func tap(anchor: String) {
        if let rect = anchors[anchor] { tap(at: CGPoint(x: rect.midX, y: rect.midY)) }
    }
}

extension View {
    /// Records this view's global frame under `id` so demo mode can tap it.
    func demoAnchor(_ id: String, in model: AppModel) -> some View {
        onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { model.anchors[id] = $0 }
    }
}
