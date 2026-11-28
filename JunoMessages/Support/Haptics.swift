import UIKit

/// Haptics for the extension. The scratch ticks are rate-limited and tied to
/// finger speed and freshly cleared foil, so slow rubbing feels like a few
/// soft grains and a fast scrub feels like a crisp rattle.
@MainActor
final class ScratchHaptics {
    private let soft = UIImpactFeedbackGenerator(style: .soft)
    private let rigid = UIImpactFeedbackGenerator(style: .rigid)
    private let light = UIImpactFeedbackGenerator(style: .light)
    private let notify = UINotificationFeedbackGenerator()
    private var lastTick: CFTimeInterval = 0
    private var travelSinceTick: CGFloat = 0

    func prepare() {
        soft.prepare(); rigid.prepare(); notify.prepare()
    }

    /// Call on every drag sample.
    /// - distance: points moved since the last sample
    /// - speed: points per second
    /// - freshCells: newly cleared grid cells in this sample
    func scratch(distance: CGFloat, speed: CGFloat, freshCells: Int) {
        travelSinceTick += distance
        let now = CACurrentMediaTime()
        // Faster fingers tick more often: 14 pt of travel per tick when slow,
        // down to 6 pt when scrubbing, never more than ~45 ticks a second.
        let spacing = max(6, 14 - speed / 160)
        guard travelSinceTick >= spacing, now - lastTick > 1.0 / 45 else { return }
        travelSinceTick = 0
        lastTick = now
        let speedPart = min(1, speed / 1400)
        if freshCells > 0 {
            // Biting into fresh clay: crisp, stronger with more cleared.
            let intensity = min(1, 0.35 + speedPart * 0.4 + CGFloat(min(freshCells, 6)) * 0.05)
            rigid.impactOccurred(intensity: intensity)
        } else {
            // Rubbing over bare ground: a soft grain.
            soft.impactOccurred(intensity: 0.25 + speedPart * 0.35)
        }
    }

    func success() { notify.notificationOccurred(.success) }
    func tap() { light.impactOccurred(intensity: 0.7) }
}
