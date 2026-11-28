import Foundation

/// Everything an app can tune without touching the scene.
public struct GlobeConfiguration: Sendable, Equatable {
    /// Freezes the idle spin and skips the flag-planting camera tour, so the
    /// globe sits perfectly still. Useful for marketing captures and for
    /// honoring Reduce Motion.
    public var holdsStill: Bool

    /// Show U.S. states as their own pieces when the USA is visited.
    public var showsUSStates: Bool

    /// Juno extension. When false, planting a flag never turns the globe:
    /// new flags still pop up in place, and the host drives the camera with
    /// `GlobeManager.focus(on:)`.
    public var autoTour: Bool

    /// Juno extension. A lightweight render for small embeds (an iMessage
    /// bubble, a widget-sized card): quarter-resolution textures, a coarser
    /// sphere, 30 fps, and no built-in camera control or squish, so touches
    /// fall through to the host. Off by default.
    public var compact: Bool

    public init(holdsStill: Bool = false, showsUSStates: Bool = true, autoTour: Bool = true,
                compact: Bool = false) {
        self.holdsStill = holdsStill
        self.showsUSStates = showsUSStates
        self.autoTour = autoTour
        self.compact = compact
    }
}
