import SwiftUI
import JunoCore

/// Believable mock data for the prototype. The crossings come from JunoCore's
/// deterministic demo seeds (You and Maya), run through the real overlap and
/// timeline code, so the app, the iMessage extension and the clip all tell the
/// same story. The app only adds the visual dressing (stamp edge, frame colour,
/// the exact spot and times).
enum MockData {

    static let you = Friend(id: "you", name: "You",
                            face: FaceStyle(background: 0x9FC6FF, skin: 0xF2C9A5, hair: 0x5A3A22, hairStyle: .short),
                            crossings: 0, isYou: true, faceName: "blue-1")

    static let friends: [Friend] = [
        Friend(id: "maya", name: "Maya",
               face: FaceStyle(background: 0xFFC9A8, skin: 0xB9805A, hair: 0x221814, hairStyle: .bun),
               crossings: 7, faceName: "pink-2"),
        Friend(id: "kenji", name: "Kenji",
               face: FaceStyle(background: 0xB8E6C9, skin: 0xE8C29E, hair: 0x15151C, hairStyle: .short),
               crossings: 3, faceName: "orange-2"),
        Friend(id: "sofia", name: "Sofia",
               face: FaceStyle(background: 0xE3C8FF, skin: 0xF0CDB0, hair: 0x8A4B26, hairStyle: .long),
               crossings: 2, faceName: "purple-3"),
        Friend(id: "leo", name: "Leo",
               face: FaceStyle(background: 0xFFE59A, skin: 0x8D5A3B, hair: 0x1D1410, hairStyle: .curls),
               crossings: 4, faceName: "green-1"),
        Friend(id: "ines", name: "Inês",
               face: FaceStyle(background: 0xFFB8C9, skin: 0xF5D3B8, hair: 0xC9772F, hairStyle: .bob),
               crossings: 1, faceName: "teal-2"),
    ]

    static var maya: Friend { friends[0] }

    /// Visual dressing per city.
    private struct Dressing {
        var spot: String
        var alpha3: String
        var edge: StampShape.Edge
        var frame: Color
        var tilt: Double
        var youTime: String
        var friendTime: String
    }

    private static let dressing: [String: Dressing] = [
        "newyork": .init(spot: "Bedford Ave, Brooklyn", alpha3: "USA", edge: .perforated, frame: JN.Palette.cobalt, tilt: -4, youTime: "18:20", friendTime: "18:29"),
        "lisbon": .init(spot: "Rua da Rosa, Bairro Alto", alpha3: "PRT", edge: .scalloped, frame: JN.Palette.cobalt, tilt: 3, youTime: "14:10", friendTime: "16:05"),
        "london": .init(spot: "Columbia Road, Shoreditch", alpha3: "GBR", edge: .perforated, frame: JN.Palette.tangerine, tilt: -2, youTime: "10:40", friendTime: "11:15"),
        "paris": .init(spot: "Canal Saint-Martin", alpha3: "FRA", edge: .starburst, frame: JN.Palette.bubblegum, tilt: 5, youTime: "21:00", friendTime: "21:30"),
        "barcelona": .init(spot: "Platja de la Barceloneta", alpha3: "ESP", edge: .scalloped, frame: JN.Palette.tangerine, tilt: -5, youTime: "17:45", friendTime: "17:20"),
        "tokyo": .init(spot: "Shibuya crossing", alpha3: "JPN", edge: .perforated, frame: JN.Palette.cobalt, tilt: 4, youTime: "19:02", friendTime: "19:02"),
        "bali": .init(spot: "Ubud market", alpha3: "IDN", edge: .starburst, frame: JN.Palette.tangerine, tilt: -3, youTime: "09:15", friendTime: "10:05"),
    ]

    /// The seven crossings with Maya, oldest first.
    static let crossings: [Crossing] = {
        let you = DemoSeed.sender, maya = DemoSeed.receiver
        let invite = SealedInvite.make(buckets: maya.buckets, senderName: maya.personName,
                                       senderCountry: maya.homeCountry)
        let result = Overlap.compute(myBuckets: you.buckets, invite: invite,
                                     receiverName: you.personName, receiverCountry: you.homeCountry)
        let misses = Timeline.nearMisses(from: result, detail: { DemoSeed.detail(for: $0) })
        let built = misses.compactMap(crossing(from:))
        return built.isEmpty ? fallback : built
    }()

    static func key(for name: String) -> String {
        name.lowercased().folding(options: .diacriticInsensitive, locale: nil)
            .filter { $0.isLetter }
    }

    private static func crossing(from miss: NearMiss) -> Crossing? {
        let b = miss.bucket
        let k = key(for: b.name)
        let d = dressing[k] ?? .init(spot: b.name, alpha3: Countries.alpha3(fromAlpha2: b.countryCode) ?? "",
                                     edge: .perforated, frame: JN.Palette.cobalt, tilt: 2,
                                     youTime: "12:00", friendTime: "12:30")
        let time: String = {
            if let t = miss.timeApart {
                if t < 60 * 2 { return "same minute" }
                if t < 3600 { return "\(Int(t / 60)) min apart" }
                if t < 3600 * 24 { let h = Int((t / 3600).rounded()); return h == 1 ? "1 hour apart" : "\(h) hours apart" }
                let days = Int((t / 86400).rounded()); return days == 1 ? "1 day apart" : "\(days) days apart"
            }
            return "same month"
        }()
        return Crossing(id: miss.id, cityKey: k, place: b.name, spot: d.spot,
                        countryAlpha3: d.alpha3, flag: b.flag,
                        latitude: b.latitude, longitude: b.longitude,
                        month: b.monthDate ?? .now, monthLabel: b.monthLabel.lowercased(),
                        caption: miss.caption, detail: miss.detail.lowercased(),
                        distancePill: miss.pill, timePill: time,
                        youTime: d.youTime, friendTime: d.friendTime,
                        edge: d.edge, frame: d.frame, tilt: d.tilt)
    }

    /// Used only if JunoCore's seed ever comes back empty.
    private static let fallback: [Crossing] = {
        func date(_ y: Int, _ m: Int) -> Date {
            Calendar(identifier: .gregorian).date(from: DateComponents(year: y, month: m, day: 1)) ?? .now
        }
        let rows: [(String, String, Double, Double, Int, Int, String, String, String)] = [
            ("newyork", "New York", 40.71, -74.0, 2018, 12, "same subway car, 9 minutes apart", "1.2km apart", "9 min apart"),
            ("lisbon", "Lisbon", 38.72, -9.14, 2019, 8, "same street, 2 hours apart", "200m apart", "2 hours apart"),
            ("london", "London", 51.51, -0.13, 2020, 2, "same flower market, same morning", "80m apart", "35 min apart"),
            ("paris", "Paris", 48.86, 2.35, 2021, 9, "same canal, same sunset", "60m apart", "30 min apart"),
            ("barcelona", "Barcelona", 41.38, 2.17, 2022, 7, "same beach, same afternoon", "300m apart", "25 min apart"),
            ("tokyo", "Tokyo", 35.66, 139.7, 2023, 4, "same crossing, same minute", "40m apart", "same minute"),
            ("bali", "Bali", -8.51, 115.26, 2024, 1, "same market, a morning apart", "15m apart", "50 min apart"),
        ]
        return rows.map { r in
            let d = dressing[r.0]!
            let month = date(r.4, r.5)
            let label = month.formatted(.dateTime.month(.abbreviated).year()).lowercased()
            return Crossing(id: r.0, cityKey: r.0, place: r.1, spot: d.spot, countryAlpha3: d.alpha3, flag: "",
                            latitude: r.2, longitude: r.3, month: month, monthLabel: label,
                            caption: "\(r.1.lowercased()), \(label). \(r.6)", detail: r.6,
                            distancePill: r.7, timePill: r.8, youTime: d.youTime, friendTime: d.friendTime,
                            edge: d.edge, frame: d.frame, tilt: d.tilt)
        }
    }()

    /// Mock numbers for the "reading your photos" moment.
    static let photosRead = 2_481
    static let placesFound = 38
}
