import Foundation
import CryptoKit

/// ECDH-based private set intersection on P-256 (the classic Meadows / Huberman-Franklin-Hogg
/// protocol), built only from public CryptoKit API.
///
/// Each element `k` ("b|cell|month" or "c|PT") is hashed to a curve point `H(k)` by
/// try-and-increment. The sender blinds with a secret scalar `a`, the receiver with `b`, and
/// `x(a·b·H(k))` is compared. Because scalar multiplication commutes, equal elements collide,
/// and without the other side's scalar nobody can test guesses offline.
///
/// CryptoKit's ECDH returns only the x-coordinate of `d·P`. That is enough: rebuilding a point
/// from x with the 0x02 prefix gives either `Q` or `-Q`, and `x(d·Q) == x(d·(-Q))`, so the
/// x-only values still commute.
///
/// Turns (each an in-place MSSession update):
/// 1. sender -> receiver: `Invite` with `x(a·H(x_i))`.
/// 2. receiver -> sender: `Response` with `x(b·a·H(x_i))` (truncated, same order) and `x(b·H(y_j))`.
/// 3. sender -> receiver: `Finish` with the indices `j` where `x(a·b·H(y_j))` matched.
/// The sender learns the intersection at turn 3 and tells the receiver which of theirs matched.
/// Set sizes are visible to both sides. A malicious sender could lie in turn 3 (claim fewer
/// matches or name receiver elements from the response); this is semi-honest PSI.
public enum PSI {
    public static let maxBuckets = 40
    public static let maxCountries = 16
    public static let maxElements = maxBuckets + maxCountries
    static let pointLength = 32
    static let compareLength = 12
    static let domain = Data("juno.psi.v1|".utf8)

    /// `-psi` launch argument or `JUNO_PSI=1` environment variable.
    public static var isEnabled: Bool {
        let info = ProcessInfo.processInfo
        return info.arguments.contains("-psi") || info.environment["JUNO_PSI"] == "1"
    }

    public enum Failure: Error, Sendable { case malformed, mismatchedInvite, hashToCurveFailed }

    // MARK: Messages and local state

    public struct Invite: Codable, Hashable, Sendable {
        public var id: String
        public var salt: Data
        public var senderName: String
        public var senderCountry: String
        public var createdAt: Date
        /// x(a·H(k)), sorted by byte value.
        public var blinded: [Data]
        public var senderFlag: String { Countries.flag(senderCountry) }
    }

    /// Keep on the sender's device until the response arrives.
    public struct SenderSecret: Codable, Hashable, Sendable {
        public var inviteID: String
        public var scalar: Data
        /// Element keys aligned with `Invite.blinded`.
        public var keys: [String]
        public var senderName: String
        public var senderCountry: String
    }

    public struct Response: Codable, Hashable, Sendable {
        public var inviteID: String
        public var receiverName: String
        public var receiverCountry: String
        /// x(b·a·H(x_i)) truncated, same order as `Invite.blinded`.
        public var doubleBlinded: [Data]
        /// x(b·H(y_j)), sorted by byte value.
        public var receiverBlinded: [Data]
        public var receiverFlag: String { Countries.flag(receiverCountry) }
    }

    /// Keep on the receiver's device until the finish arrives. Holds no scalar.
    public struct ReceiverState: Codable, Hashable, Sendable {
        public var inviteID: String
        /// Element keys aligned with `Response.receiverBlinded`.
        public var keys: [String]
        public var senderName: String
        public var senderCountry: String
        public var receiverName: String
        public var receiverCountry: String
    }

    public struct Finish: Codable, Hashable, Sendable {
        public var inviteID: String
        public var senderName: String
        public var senderCountry: String
        public var receiverName: String
        public var receiverCountry: String
        /// Indices into `Response.receiverBlinded` that are in the intersection.
        public var matchedReceiverIndices: [Int]
    }

    // MARK: Protocol

    public static func makeInvite(buckets: [PlaceBucket], senderName: String,
                                  senderCountry: String) throws -> (Invite, SenderSecret) {
        let salt = BucketHasher.randomSalt()
        let id = Wire.randomID()
        let a = P256.KeyAgreement.PrivateKey()
        let pairs = try elements(buckets).map { key in (key, try blind(hashToCurve(key, salt: salt), a)) }
            .sorted { $0.1.lexicographicallyPrecedes($1.1) }
        let name = Wire.clip(senderName, SealedInvite.maxNameLength)
        let invite = Invite(id: id, salt: salt, senderName: name, senderCountry: senderCountry.uppercased(),
                            createdAt: Date(timeIntervalSince1970: Date.now.timeIntervalSince1970.rounded(.down)),
                            blinded: pairs.map(\.1))
        let secret = SenderSecret(inviteID: id, scalar: a.rawRepresentation, keys: pairs.map(\.0),
                                  senderName: name, senderCountry: senderCountry.uppercased())
        return (invite, secret)
    }

    public static func respond(to invite: Invite, myBuckets: [PlaceBucket], receiverName: String,
                               receiverCountry: String) throws -> (Response, ReceiverState) {
        guard invite.blinded.count <= maxElements else { throw Failure.malformed }
        let b = P256.KeyAgreement.PrivateKey()
        let double = try invite.blinded.map { Data(try blind($0, b).prefix(compareLength)) }
        let mine = try elements(myBuckets).map { key in (key, try blind(hashToCurve(key, salt: invite.salt), b)) }
            .sorted { $0.1.lexicographicallyPrecedes($1.1) }
        let name = Wire.clip(receiverName, SealedInvite.maxNameLength)
        let response = Response(inviteID: invite.id, receiverName: name,
                                receiverCountry: receiverCountry.uppercased(),
                                doubleBlinded: double, receiverBlinded: mine.map(\.1))
        let state = ReceiverState(inviteID: invite.id, keys: mine.map(\.0),
                                  senderName: invite.senderName, senderCountry: invite.senderCountry,
                                  receiverName: name, receiverCountry: receiverCountry.uppercased())
        return (response, state)
    }

    public static func finish(response: Response, secret: SenderSecret,
                              myBuckets: [PlaceBucket]) throws -> (Finish, RevealResult) {
        guard response.inviteID == secret.inviteID else { throw Failure.mismatchedInvite }
        guard response.doubleBlinded.count == secret.keys.count,
              response.receiverBlinded.count <= maxElements else { throw Failure.malformed }
        let a = try P256.KeyAgreement.PrivateKey(rawRepresentation: secret.scalar)
        let theirs = try response.receiverBlinded.map { Data(try blind($0, a).prefix(compareLength)) }
        let mineSet = Set(response.doubleBlinded)
        let theirSet = Set(theirs)
        let matchedReceiver = theirs.indices.filter { mineSet.contains(theirs[$0]) }
        let matchedKeys = secret.keys.indices.filter { theirSet.contains(response.doubleBlinded[$0]) }
            .map { secret.keys[$0] }
        let finish = Finish(inviteID: secret.inviteID,
                            senderName: secret.senderName, senderCountry: secret.senderCountry,
                            receiverName: response.receiverName, receiverCountry: response.receiverCountry,
                            matchedReceiverIndices: matchedReceiver)
        let result = makeResult(keys: matchedKeys, buckets: myBuckets, inviteID: secret.inviteID,
                                senderName: secret.senderName, senderCountry: secret.senderCountry,
                                receiverName: response.receiverName, receiverCountry: response.receiverCountry)
        return (finish, result)
    }

    public static func reveal(finish: Finish, state: ReceiverState, myBuckets: [PlaceBucket]) -> RevealResult {
        let keys = finish.matchedReceiverIndices.filter { state.keys.indices.contains($0) }.map { state.keys[$0] }
        return makeResult(keys: keys, buckets: myBuckets, inviteID: state.inviteID,
                          senderName: state.senderName, senderCountry: state.senderCountry,
                          receiverName: state.receiverName, receiverCountry: state.receiverCountry)
    }

    // MARK: Internals

    /// Newest buckets first, then the most visited countries. Deterministic.
    static func elements(_ buckets: [PlaceBucket]) -> [String] {
        let kept = Wire.newest(buckets, limit: maxBuckets).map { "b|\($0.key)" }
        var counts: [String: Int] = [:]
        for b in buckets where b.countryCode.count == 2 { counts[b.countryCode, default: 0] += 1 }
        let countries = counts.sorted { $0.value != $1.value ? $0.value > $1.value : $0.key < $1.key }
            .prefix(maxCountries).map { "c|\($0.key)" }
        return kept + countries
    }

    static func makeResult(keys: [String], buckets: [PlaceBucket], inviteID: String,
                           senderName: String, senderCountry: String,
                           receiverName: String, receiverCountry: String) -> RevealResult {
        let byKey = Dictionary(buckets.map { ($0.key, $0) }, uniquingKeysWith: { a, _ in a })
        let matches = keys.filter { $0.hasPrefix("b|") }.compactMap { byKey[String($0.dropFirst(2))] }
        let countries = keys.filter { $0.hasPrefix("c|") }.map { String($0.dropFirst(2)) }
        return RevealResult(inviteID: inviteID, senderName: senderName, senderCountry: senderCountry,
                            receiverName: receiverName, receiverCountry: receiverCountry,
                            matches: matches, sharedCountries: countries + matches.map(\.countryCode).filter { $0.count == 2 })
    }

    /// Try-and-increment hash to a P-256 x-coordinate. Nobody knows its discrete log.
    static func hashToCurve(_ key: String, salt: Data) throws -> Data {
        for counter in 0 ..< 256 {
            var input = domain
            input.append(salt)
            input.append(Data("|\(key)|".utf8))
            input.append(UInt8(counter))
            let x = Data(SHA256.hash(data: input))
            if (try? P256.KeyAgreement.PublicKey(compressedRepresentation: Data([0x02]) + x)) != nil { return x }
        }
        throw Failure.hashToCurveFailed
    }

    /// x(d·P) where P is the point with x-coordinate `x`.
    static func blind(_ x: Data, _ d: P256.KeyAgreement.PrivateKey) throws -> Data {
        guard x.count == pointLength else { throw Failure.malformed }
        let point = try P256.KeyAgreement.PublicKey(compressedRepresentation: Data([0x02]) + x)
        let shared = try d.sharedSecretFromKeyAgreement(with: point)
        return shared.withUnsafeBytes { Data($0) }
    }
}

// MARK: - URL encoding

extension PSI.Invite {
    public var queryItems: [URLQueryItem] {
        [
            URLQueryItem(name: "v", value: "1"),
            URLQueryItem(name: "id", value: id),
            URLQueryItem(name: "s", value: Wire.base64url(salt)),
            URLQueryItem(name: "n", value: senderName),
            URLQueryItem(name: "c", value: senderCountry),
            URLQueryItem(name: "t", value: String(Int(createdAt.timeIntervalSince1970))),
            URLQueryItem(name: "e", value: Wire.pack(blinded)),
        ]
    }

    public init?(queryItems q: [URLQueryItem]) {
        guard q["v"] == "1", let id = q["id"], let salt = q["s"].flatMap(Wire.data(base64url:)),
              let e = Wire.unpack(q["e"], chunkLength: PSI.pointLength), e.count <= PSI.maxElements
        else { return nil }
        self.init(id: id, salt: salt, senderName: Wire.clip(q["n"] ?? "", SealedInvite.maxNameLength),
                  senderCountry: q["c"] ?? "",
                  createdAt: Date(timeIntervalSince1970: q["t"].flatMap(Double.init) ?? 0), blinded: e)
    }
}

extension PSI.Response {
    public var queryItems: [URLQueryItem] {
        [
            URLQueryItem(name: "v", value: "1"),
            URLQueryItem(name: "id", value: inviteID),
            URLQueryItem(name: "rn", value: receiverName),
            URLQueryItem(name: "rc", value: receiverCountry),
            URLQueryItem(name: "d", value: Wire.pack(doubleBlinded)),
            URLQueryItem(name: "e", value: Wire.pack(receiverBlinded)),
        ]
    }

    public init?(queryItems q: [URLQueryItem]) {
        guard q["v"] == "1", let id = q["id"],
              let d = Wire.unpack(q["d"], chunkLength: PSI.compareLength), d.count <= PSI.maxElements,
              let e = Wire.unpack(q["e"], chunkLength: PSI.pointLength), e.count <= PSI.maxElements
        else { return nil }
        self.init(inviteID: id, receiverName: Wire.clip(q["rn"] ?? "", SealedInvite.maxNameLength),
                  receiverCountry: q["rc"] ?? "", doubleBlinded: d, receiverBlinded: e)
    }
}

extension PSI.Finish {
    public var queryItems: [URLQueryItem] {
        [
            URLQueryItem(name: "v", value: "1"),
            URLQueryItem(name: "id", value: inviteID),
            URLQueryItem(name: "sn", value: senderName),
            URLQueryItem(name: "sc", value: senderCountry),
            URLQueryItem(name: "rn", value: receiverName),
            URLQueryItem(name: "rc", value: receiverCountry),
            URLQueryItem(name: "i", value: matchedReceiverIndices.map(String.init).joined(separator: ",")),
        ]
    }

    public init?(queryItems q: [URLQueryItem]) {
        guard q["v"] == "1", let id = q["id"] else { return nil }
        let indices = (q["i"] ?? "").split(separator: ",").compactMap { Int($0) }
            .filter { (0 ..< PSI.maxElements).contains($0) }
        self.init(inviteID: id,
                  senderName: Wire.clip(q["sn"] ?? "", SealedInvite.maxNameLength), senderCountry: q["sc"] ?? "",
                  receiverName: Wire.clip(q["rn"] ?? "", SealedInvite.maxNameLength), receiverCountry: q["rc"] ?? "",
                  matchedReceiverIndices: indices)
    }
}
