import Foundation

/// Progress for the scanning UI. Available on every platform so views compile anywhere.
public struct ScanProgress: Sendable, Hashable {
    public enum Phase: Sendable, Hashable { case requestingAccess, denied, reading, naming, saving, done }

    public var phase: Phase
    public var photosScanned: Int
    public var totalPhotos: Int
    public var placesFound: Int
    public var countriesFound: Int
    public var latestPlaceName: String?
    public var fraction: Double
    /// Set when `phase == .done`.
    public var snapshot: BucketSnapshot?

    public init(phase: Phase, photosScanned: Int = 0, totalPhotos: Int = 0, placesFound: Int = 0,
                countriesFound: Int = 0, latestPlaceName: String? = nil, fraction: Double = 0,
                snapshot: BucketSnapshot? = nil) {
        self.phase = phase
        self.photosScanned = photosScanned
        self.totalPhotos = totalPhotos
        self.placesFound = placesFound
        self.countriesFound = countriesFound
        self.latestPlaceName = latestPlaceName
        self.fraction = fraction
        self.snapshot = snapshot
    }
}

#if canImport(Photos) && canImport(CoreLocation)
import Photos
import CoreLocation

/// MAIN APP ONLY. Do not run from the iMessage extension (it has a tight memory and time budget);
/// the extension reads `BucketCache` instead.
///
/// Reads only `PHAsset.location` and `PHAsset.creationDate`. It never requests image data, and
/// exact coordinates are snapped to cell centres before anything is stored.
public final class PhotoScanner: Sendable {
    public typealias CountryResolver = @Sendable (_ latitude: Double, _ longitude: Double) -> String?

    let cache: BucketCache
    let ownerName: String
    let homeCountry: String?
    let countryResolver: CountryResolver?
    let maxGeocodes: Int

    public init(cache: BucketCache = .shared, ownerName: String = "You", homeCountry: String? = nil,
                countryResolver: CountryResolver? = nil, maxGeocodes: Int = 40) {
        self.cache = cache
        self.ownerName = ownerName
        self.homeCountry = homeCountry
        self.countryResolver = countryResolver
        self.maxGeocodes = maxGeocodes
    }

    /// Photos has no read-only level, so this asks for `.readWrite`. Limited access works too.
    public static func requestAccess() async -> Bool {
        switch PHPhotoLibrary.authorizationStatus(for: .readWrite) {
        case .authorized, .limited: return true
        case .notDetermined:
            let status = await PHPhotoLibrary.requestAuthorization(for: .readWrite)
            return status == .authorized || status == .limited
        default: return false
        }
    }

    /// Scans, names, saves to the cache, then yields `.done` with the snapshot.
    public func scan() -> AsyncStream<ScanProgress> {
        AsyncStream { continuation in
            let task = Task.detached(priority: .userInitiated) { [self] in
                await self.run(continuation)
                continuation.finish()
            }
            continuation.onTermination = { _ in task.cancel() }
        }
    }

    private struct Accumulator {
        var first: Date
        var last: Date
        var count: Int
    }

    private func run(_ out: AsyncStream<ScanProgress>.Continuation) async {
        out.yield(ScanProgress(phase: .requestingAccess))
        guard await Self.requestAccess() else {
            out.yield(ScanProgress(phase: .denied))
            return
        }

        // 1. Read metadata only.
        let options = PHFetchOptions()
        options.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: true)]
        let assets = PHAsset.fetchAssets(with: options)
        let total = assets.count
        var buckets: [String: Accumulator] = [:]   // key "cell|month"
        var cells = Set<String>()
        var scanned = 0
        assets.enumerateObjects { asset, _, stop in
            scanned += 1
            if let coordinate = asset.location?.coordinate, let date = asset.creationDate,
               CLLocationCoordinate2DIsValid(coordinate),
               !(coordinate.latitude == 0 && coordinate.longitude == 0) {
                let cell = PlaceBucket.cell(latitude: coordinate.latitude, longitude: coordinate.longitude)
                let key = "\(cell)|\(PlaceBucket.month(for: date))"
                cells.insert(cell)
                if var acc = buckets[key] {
                    acc.first = min(acc.first, date)
                    acc.last = max(acc.last, date)
                    acc.count += 1
                    buckets[key] = acc
                } else {
                    buckets[key] = Accumulator(first: date, last: date, count: 1)
                }
            }
            if scanned % 200 == 0 || scanned == total {
                out.yield(ScanProgress(phase: .reading, photosScanned: scanned, totalPhotos: total,
                                       placesFound: cells.count,
                                       fraction: total == 0 ? 0.8 : 0.8 * Double(scanned) / Double(total)))
                if Task.isCancelled { stop.pointee = true }
            }
        }
        if Task.isCancelled { return }

        // 2. Name each distinct cell, busiest first.
        var weight: [String: Int] = [:]
        for (key, acc) in buckets { weight[String(key.split(separator: "|")[0]), default: 0] += acc.count }
        let ordered = weight.sorted { $0.value != $1.value ? $0.value > $1.value : $0.key < $1.key }.map(\.key)
        let namer = PlaceNamer(directory: cache.directory, countryResolver: countryResolver, maxGeocodes: maxGeocodes)
        var names: [String: (cc: String, name: String)] = [:]
        var countries = Set<String>()
        for (i, cell) in ordered.enumerated() {
            if Task.isCancelled { return }
            let place = await namer.name(cell: cell)
            names[cell] = place
            if place.cc.count == 2 { countries.insert(place.cc) }
            out.yield(ScanProgress(phase: .naming, photosScanned: scanned, totalPhotos: total,
                                   placesFound: ordered.count, countriesFound: countries.count,
                                   latestPlaceName: place.name,
                                   fraction: 0.8 + 0.18 * Double(i + 1) / Double(max(ordered.count, 1))))
        }
        await namer.persist()

        // 3. Save.
        out.yield(ScanProgress(phase: .saving, photosScanned: scanned, totalPhotos: total,
                               placesFound: ordered.count, countriesFound: countries.count, fraction: 0.99))
        let result: [PlaceBucket] = buckets.compactMap { key, acc in
            let parts = key.split(separator: "|").map(String.init)
            guard parts.count == 2, let centre = PlaceBucket.centre(ofCell: parts[0]) else { return nil }
            let place = names[parts[0]] ?? ("", "Somewhere")
            return PlaceBucket(cell: parts[0], month: parts[1], countryCode: place.cc, name: place.name,
                               latitude: centre.latitude, longitude: centre.longitude,
                               firstSeen: acc.first, lastSeen: acc.last, photoCount: acc.count)
        }.sorted { $0.month != $1.month ? $0.month < $1.month : $0.cell < $1.cell }
        let snapshot = BucketSnapshot(buckets: result, scannedAt: .now, photoCount: total,
                                      ownerName: ownerName, homeCountry: homeCountry ?? Self.guessHome(result),
                                      source: "photos")
        try? cache.save(snapshot)
        out.yield(ScanProgress(phase: .done, photosScanned: scanned, totalPhotos: total,
                               placesFound: ordered.count, countriesFound: countries.count,
                               fraction: 1, snapshot: snapshot))
    }

    /// The country with the most photos.
    static func guessHome(_ buckets: [PlaceBucket]) -> String? {
        var counts: [String: Int] = [:]
        for b in buckets where b.countryCode.count == 2 { counts[b.countryCode, default: 0] += b.photoCount }
        return counts.max { $0.value < $1.value }?.key
    }
}

/// Names cells cheaply: offline gazetteer, then CLGeocoder (rate limited, capped, cached on
/// disk), then the injected offline country resolver.
actor PlaceNamer {
    struct Entry: Codable { var cc: String; var name: String }

    private let url: URL
    private let countryResolver: PhotoScanner.CountryResolver?
    private let maxGeocodes: Int
    private var cache: [String: Entry]
    private var geocodes = 0
    private var lastGeocode: ContinuousClock.Instant?

    init(directory: URL, countryResolver: PhotoScanner.CountryResolver?, maxGeocodes: Int) {
        url = directory.appendingPathComponent("places.json")
        self.countryResolver = countryResolver
        self.maxGeocodes = maxGeocodes
        cache = (try? JSONDecoder().decode([String: Entry].self, from: Data(contentsOf: url))) ?? [:]
    }

    func name(cell: String) async -> (cc: String, name: String) {
        if let hit = cache[cell] { return (hit.cc, hit.name) }
        guard let centre = PlaceBucket.centre(ofCell: cell) else { return ("", "Somewhere") }
        var entry: Entry?
        if let city = Gazetteer.nearest(latitude: centre.latitude, longitude: centre.longitude, within: 35) {
            entry = Entry(cc: city.countryCode, name: city.name)
        } else if geocodes < maxGeocodes {
            entry = await geocode(centre.latitude, centre.longitude)
        }
        if entry == nil, let cc = countryResolver?(centre.latitude, centre.longitude) {
            entry = Entry(cc: cc.uppercased(), name: Countries.name(cc))
        }
        let result = entry ?? Entry(cc: "", name: "Somewhere")
        if entry != nil { cache[cell] = result }
        return (result.cc, result.name)
    }

    func persist() {
        if let data = try? JSONEncoder().encode(cache) { try? data.write(to: url, options: .atomic) }
    }

    private func geocode(_ lat: Double, _ lon: Double) async -> Entry? {
        // CLGeocoder allows roughly one request a second before throttling.
        if let last = lastGeocode {
            let wait = Duration.milliseconds(1_200) - (ContinuousClock.now - last)
            if wait > .zero { try? await Task.sleep(for: wait) }
        }
        lastGeocode = .now
        geocodes += 1
        let geocoder = CLGeocoder()
        guard let mark = try? await geocoder.reverseGeocodeLocation(CLLocation(latitude: lat, longitude: lon)).first,
              let cc = mark.isoCountryCode else { return nil }
        let name = mark.locality ?? mark.subAdministrativeArea ?? mark.administrativeArea ?? Countries.name(cc)
        return Entry(cc: cc.uppercased(), name: name)
    }
}
#endif
