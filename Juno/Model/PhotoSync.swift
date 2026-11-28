import Foundation
import JunoCore
import ClayGlobe

/// The onboarding "reading your photos" step. Writes the coarse place-and-month
/// buckets to the App Group cache so the iMessage extension has data.
///  • Demo (`-demo`, or a `-demoSeed` launch arg): saves JunoCore's mock seed
///    straight away, no permission prompt, fixed counters.
///  • Otherwise: runs JunoCore's PhotoScanner (location and date metadata only).
@MainActor
@Observable
final class PhotoSync {
    var photos = 0
    var places = 0
    var countries = 0
    var latestPlace: String?
    var isDone = false
    var denied = false

    func run(demo: Bool) async {
        if demo || DemoSeed.active != nil {
            let seed = DemoSeed.active ?? .sender
            var snapshot = seed.snapshot
            snapshot.scannedAt = .now
            try? BucketCache.shared.save(snapshot)
            photos = MockData.photosRead
            places = MockData.placesFound
            countries = snapshot.countries.count
            isDone = true
            return
        }

        guard await PhotoScanner.requestAccess() else {
            // No access: keep the prototype moving with the mock seed.
            denied = true
            try? BucketCache.shared.save(DemoSeed.sender.snapshot)
            photos = MockData.photosRead
            places = MockData.placesFound
            isDone = true
            return
        }
        let scanner = PhotoScanner(ownerName: "You", countryResolver: { lat, lon in
            GlobeManager.countryCode(latitude: lat, longitude: lon).flatMap { Countries.alpha2(fromAlpha3: $0) }
        })
        for await progress in scanner.scan() {
            photos = progress.photosScanned
            places = progress.placesFound
            countries = progress.countriesFound
            latestPlace = progress.latestPlaceName
            if progress.phase == .done { isDone = true }
        }
        // An empty simulator library still needs something for the extension.
        if (BucketCache.shared.load()?.buckets.isEmpty ?? true) {
            try? BucketCache.shared.save(DemoSeed.sender.snapshot)
        }
        isDone = true
    }
}
