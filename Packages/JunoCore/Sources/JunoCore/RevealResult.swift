import Foundation

/// What the receiver learned: cleartext only for the intersection.
public struct RevealResult: Codable, Hashable, Sendable {
    public static let maxMatches = 24

    public var inviteID: String
    public var senderName: String
    public var senderCountry: String
    public var receiverName: String
    public var receiverCountry: String
    /// The matched buckets, oldest first.
    public var matches: [PlaceBucket]
    /// Countries both people have been to at any time (alpha-2, sorted).
    public var sharedCountries: [String]

    public var count: Int { matches.count }
    public var senderFlag: String { Countries.flag(senderCountry) }
    public var receiverFlag: String { Countries.flag(receiverCountry) }
    public var sharedFlags: [String] { sharedCountries.map(Countries.flag) }

    public init(inviteID: String, senderName: String, senderCountry: String,
                receiverName: String, receiverCountry: String,
                matches: [PlaceBucket], sharedCountries: [String]) {
        self.inviteID = inviteID
        self.senderName = senderName
        self.senderCountry = senderCountry.uppercased()
        self.receiverName = receiverName
        self.receiverCountry = receiverCountry.uppercased()
        let sorted = matches.sorted { a, b in a.month != b.month ? a.month < b.month : a.cell < b.cell }
        self.matches = Array(sorted.suffix(RevealResult.maxMatches))
        self.sharedCountries = Array(Set(sharedCountries.map { $0.uppercased() })).sorted()
    }

    public var queryItems: [URLQueryItem] {
        [
            URLQueryItem(name: "v", value: "1"),
            URLQueryItem(name: "id", value: inviteID),
            URLQueryItem(name: "sn", value: senderName),
            URLQueryItem(name: "sc", value: senderCountry),
            URLQueryItem(name: "rn", value: receiverName),
            URLQueryItem(name: "rc", value: receiverCountry),
            URLQueryItem(name: "m", value: Wire.json(matches.map(Wire.Bucket.init))),
            URLQueryItem(name: "x", value: sharedCountries.joined(separator: ",")),
        ]
    }

    public init?(queryItems q: [URLQueryItem]) {
        guard q["v"] == "1", let id = q["id"],
              let wire = Wire.decode([Wire.Bucket].self, from: q["m"]) else { return nil }
        let x = (q["x"] ?? "").split(separator: ",").map(String.init).filter { $0.count == 2 }
        self.init(inviteID: id,
                  senderName: Wire.clip(q["sn"] ?? "", SealedInvite.maxNameLength),
                  senderCountry: q["sc"] ?? "",
                  receiverName: Wire.clip(q["rn"] ?? "", SealedInvite.maxNameLength),
                  receiverCountry: q["rc"] ?? "",
                  matches: wire.map(\.bucket), sharedCountries: x)
    }

    /// Sender side: replace the receiver's copies of the matched buckets with my own (so local
    /// detail like dates is mine), and drop any I do not actually have.
    public func localised(to myBuckets: [PlaceBucket]) -> RevealResult {
        let mine = Dictionary(myBuckets.map { ($0.key, $0) }, uniquingKeysWith: { a, _ in a })
        let local: [PlaceBucket] = matches.compactMap { m in
            for cell in PlaceBucket.neighbourCells(of: m.cell) {
                if let b = mine["\(cell)|\(m.month)"] { return b }
            }
            return nil
        }
        var copy = self
        copy.matches = local
        return copy
    }
}
