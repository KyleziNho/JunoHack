import SwiftUI
import simd

// MARK: - Juno extension: coordinates, markers, arcs and screen projection
//
// Upstream ClayGlobe (v1.0.0) only knows about countries. These types let a
// host app pin arbitrary coordinates, ask for dotted arcs between them, and
// read every marker's position on screen each frame, so pins, photo stamps
// and arcs can be drawn as ordinary SwiftUI views that track the spinning
// globe. Nothing here changes the upstream behaviour unless it is used.

/// A latitude/longitude pair in degrees.
public struct GlobeCoordinate: Hashable, Sendable {
    public var latitude: Double
    public var longitude: Double
    public init(latitude: Double, longitude: Double) {
        self.latitude = latitude
        self.longitude = longitude
    }
}

/// A point on the globe the host wants to track on screen.
public struct GlobeMarker: Identifiable, Hashable, Sendable {
    public var id: String
    public var coordinate: GlobeCoordinate
    /// Height above the clay surface in globe radii (0 sits on the land).
    public var altitude: Double
    public init(id: String, coordinate: GlobeCoordinate, altitude: Double = 0.03) {
        self.id = id
        self.coordinate = coordinate
        self.altitude = altitude
    }
}

/// A great-circle arc between two coordinates, lifted off the surface in
/// the middle. Sampled into screen points every frame.
public struct GlobeArc: Identifiable, Hashable, Sendable {
    public var id: String
    public var from: GlobeCoordinate
    public var to: GlobeCoordinate
    /// Peak height above the surface in globe radii.
    public var height: Double
    public var samples: Int
    public init(id: String, from: GlobeCoordinate, to: GlobeCoordinate,
                height: Double = 0.16, samples: Int = 40) {
        self.id = id
        self.from = from
        self.to = to
        self.height = height
        self.samples = max(2, samples)
    }
}

/// Where something on the globe currently sits in the globe view's own
/// coordinate space (points).
public struct ProjectedPoint: Sendable, Equatable {
    public var position: CGPoint
    /// True when the point is on the hemisphere facing the camera.
    public var isVisible: Bool
    /// -1 (directly behind) ... 1 (facing the camera head on). Handy for
    /// fading things out as they roll over the horizon.
    public var facing: Double
    public init(position: CGPoint, isVisible: Bool, facing: Double) {
        self.position = position
        self.isVisible = isVisible
        self.facing = facing
    }
}

/// Live screen positions of the manager's markers and arcs, refreshed from
/// the render loop. Observe this (not the manager) from overlay views so
/// only the overlay redraws every frame.
@MainActor
public final class GlobeProjection: ObservableObject {
    @Published public private(set) var markers: [String: ProjectedPoint] = [:]
    @Published public private(set) var arcs: [String: [ProjectedPoint]] = [:]
    /// The ball's centre and on-screen radius, in view points.
    @Published public private(set) var globeCenter: CGPoint = .zero
    @Published public private(set) var globeRadius: CGFloat = 0

    public init() {}

    func apply(markers: [String: ProjectedPoint], arcs: [String: [ProjectedPoint]],
               center: CGPoint, radius: CGFloat) {
        if self.markers != markers { self.markers = markers }
        if self.arcs != arcs { self.arcs = arcs }
        if self.globeCenter != center { self.globeCenter = center }
        if self.globeRadius != radius { self.globeRadius = radius }
    }
}

/// A request to turn the globe so a coordinate faces the viewer.
public struct GlobeFocus: Equatable, Sendable {
    public var coordinate: GlobeCoordinate
    /// 1 is the default framing; 1.4 brings the camera noticeably closer.
    public var zoom: Double
    public var duration: Double
    /// How far above the ball's centre line the coordinate lands, as a
    /// fraction of the globe's on-screen radius (0 is dead centre).
    public var lift: Double
    let serial: Int
}

/// Unit direction for a coordinate in the globe's local frame (matches the
/// texture mapping used by the upstream scene).
func globeDirection(_ c: GlobeCoordinate) -> simd_float3 {
    let lat = Float(c.latitude) * .pi / 180
    let lon = Float(c.longitude) * .pi / 180
    return simd_float3(cos(lat) * sin(lon), sin(lat), cos(lat) * cos(lon))
}

/// Spherical interpolation between two unit vectors.
func slerpDirection(_ a: simd_float3, _ b: simd_float3, _ t: Float) -> simd_float3 {
    let d = max(-1, min(1, simd_dot(a, b)))
    let omega = acos(d)
    if omega < 0.0001 { return a }
    let s = sin(omega)
    return simd_normalize(a * (sin((1 - t) * omega) / s) + b * (sin(t * omega) / s))
}
