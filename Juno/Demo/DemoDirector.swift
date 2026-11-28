import SwiftUI

/// Plays the 15 second clip hands-free when the app is launched with `-demo`.
/// Every beat is scheduled against one clock from the start, so the timings
/// are the same on every run and a screen recording can be cut to the brief.
///
///  0.0  onboarding, stamps fan in
///  1.5  tap "Find my crossings"
///  2.8  tap Maya
///  3.1  reading your photos (counters roll)
///  4.3  globe: tour of 7 crossings, counter rolls to 7
/// 10.2  tap the Lisbon stamp: it lifts into the framed card
/// 12.9  passport page
/// 14.0  share card
@MainActor
final class DemoDirector {
    private let model: AppModel
    private let clock = ContinuousClock()

    init(model: AppModel) { self.model = model }

    func run(startDelay: Double) async {
        try? await Task.sleep(for: .seconds(startDelay))
        let start = clock.now
        func at(_ t: Double) async {
            try? await clock.sleep(until: start.advanced(by: .seconds(t)))
        }

        await at(1.5)
        model.tap(anchor: "cta")
        await at(1.62)
        model.start()

        await at(2.8)
        model.tap(anchor: "chip-maya")
        model.pick(MockData.maya)           // → scanning at ~3.1, globe at ~4.3

        await at(4.45)
        Task { await model.runTour(step: 0.74) }   // 7 stops ≈ 5.2s + pull back

        await at(10.4)
        if let lisbon = model.crossings.first(where: { $0.cityKey == "lisbon" }) {
            model.tap(anchor: "stamp-lisbon")
            await at(10.52)
            model.open(lisbon)
        }

        await at(12.9)
        model.openPassport()

        await at(14.0)
        model.tap(anchor: "share")
        await at(14.12)
        Haptics.tap()
        model.showShare = true
    }
}
