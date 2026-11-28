import Foundation

/// Deterministic mock caches for the two sides of the demo conversation.
///
/// "You" (GB) and "Maya" (PT) cross paths exactly 7 times. Each also has places of their own,
/// some in the same cities at different months, so the month part of the bucket visibly matters.
public enum DemoSeed: String, CaseIterable, Sendable, Codable {
    case sender
    case receiver

    public var personName: String { self == .sender ? "You" : "Maya" }
    public var homeCountry: String { self == .sender ? "GB" : "PT" }
    public var photoCount: Int { self == .sender ? 4_212 : 3_087 }
    public var other: DemoSeed { self == .sender ? .receiver : .sender }

    /// Reads `-demoSeed sender|receiver`, `-demoSeed=receiver`, or env `JUNO_DEMO_SEED`.
    public static func fromLaunchArguments(_ arguments: [String] = ProcessInfo.processInfo.arguments,
                                           environment: [String: String] = ProcessInfo.processInfo.environment) -> DemoSeed? {
        for (i, arg) in arguments.enumerated() {
            if arg == "-demoSeed" || arg == "--demoSeed", i + 1 < arguments.count,
               let seed = DemoSeed(rawValue: arguments[i + 1].lowercased()) { return seed }
            for prefix in ["-demoSeed=", "--demoSeed="] where arg.hasPrefix(prefix) {
                if let seed = DemoSeed(rawValue: String(arg.dropFirst(prefix.count)).lowercased()) { return seed }
            }
        }
        if let env = environment["JUNO_DEMO_SEED"], let seed = DemoSeed(rawValue: env.lowercased()) { return seed }
        return nil
    }

    /// `fromLaunchArguments()` for this process, read once.
    public static let active: DemoSeed? = fromLaunchArguments()

    public var buckets: [PlaceBucket] {
        let crossings = Self.crossings.map { c in
            Self.bucket(c.city, c.month, day: c.day, hour: self == .sender ? c.hour : c.hour + c.hoursLater,
                        photos: self == .sender ? c.photos : c.photos / 2 + 3)
        }
        let own = (self == .sender ? Self.senderOwn : Self.receiverOwn).map { o in
            Self.bucket(o.0, o.1, day: o.2, hour: 11, photos: o.3)
        }
        return (crossings + own).sorted { $0.month != $1.month ? $0.month < $1.month : $0.cell < $1.cell }
    }

    public var snapshot: BucketSnapshot {
        BucketSnapshot(buckets: buckets, scannedAt: Date(timeIntervalSince1970: 1_764_000_000),
                       photoCount: photoCount, ownerName: personName, homeCountry: homeCountry,
                       source: "demo:\(rawValue)")
    }

    /// The 7 expected crossing keys, oldest first.
    public static let crossingKeys: [String] = crossings.map { bucket($0.city, $0.month, day: 1, hour: 0, photos: 0).key }

    /// Mock cross-person detail for the demo crossings. Real data never has this (see PRIVACY.md).
    public static func detail(for bucket: PlaceBucket) -> NearMissDetail? {
        guard let c = crossings.first(where: { Self.bucket($0.city, $0.month, day: 1, hour: 0, photos: 0).key == bucket.key })
        else { return nil }
        return NearMissDetail(distanceApartMetres: c.metres, timeApart: c.minutesApart * 60, note: c.note)
    }

    // MARK: Data

    struct Crossing {
        let city: String, month: String, day: Int, hour: Int, hoursLater: Int, photos: Int
        let metres: Double, minutesApart: Double, note: String
    }

    static let crossings: [Crossing] = [
        Crossing(city: "New York", month: "2018-12", day: 21, hour: 14, hoursLater: 0, photos: 38,
                 metres: 90, minutesApart: 40, note: "same block, 40 minutes apart"),
        Crossing(city: "Lisbon", month: "2019-08", day: 14, hour: 18, hoursLater: 2, photos: 64,
                 metres: 200, minutesApart: 120, note: "same street, 2 hours apart"),
        Crossing(city: "London", month: "2020-02", day: 8, hour: 9, hoursLater: 0, photos: 12,
                 metres: 600, minutesApart: 10, note: "same tube line, 10 minutes apart"),
        Crossing(city: "Paris", month: "2021-09", day: 25, hour: 16, hoursLater: 24, photos: 41,
                 metres: 1_200, minutesApart: 1_440, note: "same arrondissement, a day apart"),
        Crossing(city: "Barcelona", month: "2022-07", day: 3, hour: 13, hoursLater: 3, photos: 57,
                 metres: 350, minutesApart: 180, note: "same beach, same afternoon"),
        Crossing(city: "Tokyo", month: "2023-04", day: 2, hour: 10, hoursLater: 5, photos: 96,
                 metres: 800, minutesApart: 300, note: "same park, cherry blossom week"),
        Crossing(city: "Bali", month: "2024-01", day: 11, hour: 8, hoursLater: 26, photos: 73,
                 metres: 50, minutesApart: 1_560, note: "same café, a day apart"),
    ]

    /// (city, month, day, photos). Same cities as crossings appear only in other months.
    static let senderOwn: [(String, String, Int, Int)] = [
        ("New York", "2016-05", 3, 22),
        ("Lisbon", "2017-06", 10, 31),
        ("London", "2018-03", 17, 18),
        ("Edinburgh", "2019-04", 20, 27),
        ("London", "2019-11", 5, 9),
        ("Berlin", "2021-06", 12, 33),
        ("London", "2021-12", 24, 15),
        ("Reykjavik", "2022-02", 6, 48),
        ("Rome", "2022-10", 15, 52),
        ("Kyoto", "2023-04", 6, 39),
        ("London", "2023-10", 2, 11),
        ("Mexico City", "2023-11", 1, 44),
        ("London", "2024-06", 22, 20),
    ]

    static let receiverOwn: [(String, String, Int, Int)] = [
        ("Lisbon", "2018-04", 25, 19),
        ("Cape Town", "2019-01", 12, 58),
        ("Bali", "2019-09", 3, 35),
        ("Barcelona", "2020-07", 18, 21),
        ("Lisbon", "2020-12", 24, 14),
        ("Porto", "2021-02", 13, 26),
        ("Florence", "2021-05", 9, 42),
        ("Lisbon", "2022-03", 6, 12),
        ("Amsterdam", "2022-11", 19, 30),
        ("Seoul", "2023-05", 28, 61),
        ("Lisbon", "2023-09", 9, 17),
        ("Marrakesh", "2024-03", 16, 37),
    ]

    static func bucket(_ city: String, _ month: String, day: Int, hour: Int, photos: Int) -> PlaceBucket {
        let c = Gazetteer.city(named: city)!
        let parts = month.split(separator: "-").compactMap { Int($0) }
        let date = DateComponents(calendar: .utc, timeZone: .gmt, year: parts[0], month: parts[1],
                                  day: day, hour: hour).date!
        var b = PlaceBucket(latitude: c.latitude, longitude: c.longitude, date: date,
                            countryCode: c.countryCode, name: c.name, photoCount: photos)
        b.lastSeen = date.addingTimeInterval(3 * 3600)
        return b
    }
}
