import Foundation

/// Extra colour for a crossing that the hashes cannot carry (how close, how far apart in time).
/// Only the demo seed supplies this today; see PRIVACY.md.
public struct NearMissDetail: Hashable, Codable, Sendable {
    public var distanceApartMetres: Double?
    public var timeApart: TimeInterval?
    /// Lowercase handwritten note, "same street, 2 hours apart".
    public var note: String?

    public init(distanceApartMetres: Double? = nil, timeApart: TimeInterval? = nil, note: String? = nil) {
        self.distanceApartMetres = distanceApartMetres
        self.timeApart = timeApart
        self.note = note
    }
}

/// One entry in the expanded timeline.
public struct NearMiss: Identifiable, Hashable, Codable, Sendable {
    public var id: String
    public var bucket: PlaceBucket
    public var distanceApartMetres: Double?
    public var timeApart: TimeInterval?
    /// "Lisbon, Aug 2019"
    public var headline: String
    /// "Same street, 2 hours apart"
    public var detail: String
    /// "You were 2 hours apart in Lisbon, Aug 2019"
    public var sentence: String
    /// Handwritten stamp caption, lowercase: "lisbon, aug 2019. same street, 2 hours apart"
    public var caption: String
    /// Glass pill label: "200m apart", "2 hours apart" or "same month"
    public var pill: String
}

/// A prompt to talk about the overlap.
public struct ConversationCard: Identifiable, Hashable, Codable, Sendable {
    public var id: String
    public var emoji: String
    public var prompt: String
    public var nearMissID: String?
}

public enum Timeline {
    public static func nearMisses(from result: RevealResult,
                                  detail: ((PlaceBucket) -> NearMissDetail?)? = nil) -> [NearMiss] {
        let provider = detail ?? { DemoSeed.active == nil ? nil : DemoSeed.detail(for: $0) }
        return result.matches.map { nearMiss($0, detail: provider($0)) }
    }

    public static func nearMiss(_ bucket: PlaceBucket, detail: NearMissDetail?) -> NearMiss {
        let headline = "\(bucket.name), \(bucket.monthLabel)"
        let time = detail?.timeApart.map(formatTime)
        let distance = detail?.distanceApartMetres.map(formatDistance)

        let note: String = detail?.note
            ?? time.map { "\($0) apart" }
            ?? distance.map { "\($0) apart" }
            ?? "both here"
        let sentence: String = if let time {
            "You were \(time) apart in \(headline)"
        } else if let distance {
            "You were \(distance) apart in \(headline)"
        } else {
            "You were both in \(bucket.name) in \(bucket.monthLabel)"
        }
        let pill: String = if let distance { "\(distance) apart" }
            else if let time { "\(time) apart" }
            else { "same month" }

        return NearMiss(id: bucket.key, bucket: bucket,
                        distanceApartMetres: detail?.distanceApartMetres, timeApart: detail?.timeApart,
                        headline: headline, detail: sentenceCase(note), sentence: sentence,
                        caption: "\(headline). \(note)".lowercased(), pill: pill)
    }

    public static func cards(for nearMisses: [NearMiss], friendName: String) -> [ConversationCard] {
        let friend = friendName.isEmpty || friendName == "You" ? "them" : friendName
        var cards: [ConversationCard] = []
        if !nearMisses.isEmpty {
            let n = nearMisses.count
            let closest = nearMisses.min { ($0.distanceApartMetres ?? .infinity) < ($1.distanceApartMetres ?? .infinity) }
            let text = n == 1
                ? "You've crossed paths once. Did you ever spot each other?"
                : "You've crossed paths \(n) times. Which one was the closest call?"
            cards.append(ConversationCard(id: "summary", emoji: "🌍", prompt: text, nearMissID: closest?.id))
        }
        for (i, miss) in nearMisses.enumerated() {
            let t = templates[i % templates.count]
            let prompt = t.1
                .replacingOccurrences(of: "{place}", with: miss.bucket.name)
                .replacingOccurrences(of: "{month}", with: miss.bucket.monthLabel)
                .replacingOccurrences(of: "{friend}", with: friend)
            cards.append(ConversationCard(id: "card-\(miss.id)", emoji: t.0, prompt: prompt, nearMissID: miss.id))
        }
        cards.append(ConversationCard(id: "next", emoji: "🗺️",
                                      prompt: "Next time, on purpose. Where should you both be?", nearMissID: nil))
        return cards
    }

    static let templates: [(String, String)] = [
        ("📸", "{place}, {month}. Swap your best photo from that trip."),
        ("🍜", "Ask {friend} what they ate in {place}."),
        ("🤔", "What took you both to {place} in {month}?"),
        ("☕️", "Were you at the same café in {place}? Compare notes."),
        ("🏆", "{place}, {month}. Who had the better day?"),
        ("🧭", "Where were you staying in {place}? Was it close?"),
        ("🎶", "What were you listening to in {place}? Make a playlist."),
    ]

    static func formatTime(_ seconds: TimeInterval) -> String {
        let minutes = Int((seconds / 60).rounded())
        switch minutes {
        case ..<1: return "moments"
        case 1: return "1 minute"
        case ..<60: return "\(minutes) minutes"
        case ..<120: return "1 hour"
        case ..<(24 * 60): return "\(minutes / 60) hours"
        case ..<(48 * 60): return "a day"
        default: return "\(minutes / (24 * 60)) days"
        }
    }

    static func formatDistance(_ metres: Double) -> String {
        if metres < 1_000 { return "\(Int((metres / 10).rounded()) * 10)m" }
        let km = metres / 1_000
        return km < 10 ? String(format: "%.1fkm", km) : "\(Int(km.rounded()))km"
    }

    static func sentenceCase(_ s: String) -> String {
        guard let first = s.first else { return s }
        return first.uppercased() + s.dropFirst()
    }
}
