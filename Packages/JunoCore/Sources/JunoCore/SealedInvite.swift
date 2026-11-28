import Foundation

/// The sealed bubble: the sender's salted bucket digests, and nothing in cleartext except the
/// sender's display name and home country flag.
///
/// Size cap: at most `maxBucketDigests` (200) bucket digests, the newest by month; older buckets
/// are dropped. Digests are 12 bytes, packed into one base64url blob (about 3.2 KB at the cap),
/// and countries add at most 64 more digests of the same size. The full URL is kept under
/// `JunoMessage.maxURLLength` (4096) by trimming country digests, then bucket digests, if needed.
public struct SealedInvite: Codable, Hashable, Sendable {
    public static let currentVersion = 1
    public static let maxBucketDigests = 200
    public static let maxCountryDigests = 64
    public static let maxNameLength = 32

    public var version: Int
    public var id: String
    public var salt: Data
    public var senderName: String
    public var senderCountry: String
    public var bucketDigests: [Data]
    public var countryDigests: [Data]
    public var createdAt: Date

    public var senderFlag: String { Countries.flag(senderCountry) }

    public init(version: Int = SealedInvite.currentVersion, id: String, salt: Data,
                senderName: String, senderCountry: String,
                bucketDigests: [Data], countryDigests: [Data], createdAt: Date) {
        self.version = version
        self.id = id
        self.salt = salt
        self.senderName = senderName
        self.senderCountry = senderCountry.uppercased()
        self.bucketDigests = bucketDigests
        self.countryDigests = countryDigests
        self.createdAt = createdAt
    }

    public static func make(buckets: [PlaceBucket], senderName: String, senderCountry: String,
                            salt: Data = BucketHasher.randomSalt(), now: Date = .now) -> SealedInvite {
        let hasher = BucketHasher(salt: salt)
        let kept = Wire.newest(buckets, limit: maxBucketDigests)
        let byNewest = kept.map { hasher.digest($0) }
        let countries = Array(Wire.countries(buckets).prefix(maxCountryDigests)).map { hasher.countryDigest($0) }
        var invite = SealedInvite(id: Wire.randomID(), salt: salt,
                                  senderName: Wire.clip(senderName, maxNameLength),
                                  senderCountry: senderCountry,
                                  bucketDigests: sortedDigests(byNewest),
                                  countryDigests: sortedDigests(countries),
                                  createdAt: Date(timeIntervalSince1970: now.timeIntervalSince1970.rounded(.down)))
        // Belt and braces: long names or a future digest size could push past the URL limit.
        var keep = byNewest.count
        while JunoMessage.invite(invite).url.absoluteString.count > JunoMessage.maxURLLength {
            if !invite.countryDigests.isEmpty {
                invite.countryDigests.removeLast()
            } else if keep > 0 {
                keep -= 1
                invite.bucketDigests = sortedDigests(Array(byNewest.prefix(keep)))
            } else { break }
        }
        return invite
    }

    /// Sorted by byte value, so the order says nothing about time.
    static func sortedDigests(_ digests: [Data]) -> [Data] {
        digests.sorted { $0.lexicographicallyPrecedes($1) }
    }

    public var queryItems: [URLQueryItem] {
        [
            URLQueryItem(name: "v", value: String(version)),
            URLQueryItem(name: "id", value: id),
            URLQueryItem(name: "s", value: Wire.base64url(salt)),
            URLQueryItem(name: "n", value: senderName),
            URLQueryItem(name: "c", value: senderCountry),
            URLQueryItem(name: "t", value: String(Int(createdAt.timeIntervalSince1970))),
            URLQueryItem(name: "b", value: Wire.pack(bucketDigests)),
            URLQueryItem(name: "cc", value: Wire.pack(countryDigests)),
        ]
    }

    public init?(queryItems q: [URLQueryItem]) {
        guard let v = q["v"].flatMap(Int.init), v == SealedInvite.currentVersion,
              let id = q["id"], let salt = q["s"].flatMap(Wire.data(base64url:)), !salt.isEmpty,
              let b = Wire.unpack(q["b"], chunkLength: BucketHasher.digestLength)
        else { return nil }
        let cc = Wire.unpack(q["cc"] ?? "", chunkLength: BucketHasher.digestLength) ?? []
        let t = q["t"].flatMap(Double.init) ?? 0
        self.init(version: v, id: id, salt: salt,
                  senderName: Wire.clip(q["n"] ?? "", SealedInvite.maxNameLength),
                  senderCountry: q["c"] ?? "",
                  bucketDigests: Array(b.prefix(SealedInvite.maxBucketDigests)),
                  countryDigests: Array(cc.prefix(SealedInvite.maxCountryDigests)),
                  createdAt: Date(timeIntervalSince1970: t))
    }
}
