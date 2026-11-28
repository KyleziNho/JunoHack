import Foundation
import CryptoKit

/// HMAC-SHA256 over "cell|month" keyed by a per-conversation random salt, truncated.
///
/// This deters casual reading of the message, and the salt stops digests being compared across
/// conversations. It is not cryptographic private set intersection: see `PSI` and PRIVACY.md.
public struct BucketHasher: Sendable, Hashable {
    public static let digestLength = 12
    public static let saltLength = 16
    static let domain = "juno.v1"

    public let salt: Data
    private let key: SymmetricKey

    public init(salt: Data) {
        self.salt = salt
        self.key = SymmetricKey(data: salt)
    }

    public static func randomSalt() -> Data { randomBytes(saltLength) }

    public func digest(key bucketKey: String) -> Data {
        mac("\(Self.domain)|b|\(bucketKey)")
    }

    public func digest(_ bucket: PlaceBucket) -> Data { digest(key: bucket.key) }

    public func countryDigest(_ alpha2: String) -> Data {
        mac("\(Self.domain)|c|\(alpha2.uppercased())")
    }

    private func mac(_ message: String) -> Data {
        let code = HMAC<SHA256>.authenticationCode(for: Data(message.utf8), using: key)
        return Data(code.prefix(Self.digestLength))
    }

    public static func == (a: BucketHasher, b: BucketHasher) -> Bool { a.salt == b.salt }
    public func hash(into h: inout Hasher) { h.combine(salt) }
}

func randomBytes(_ count: Int) -> Data {
    var g = SystemRandomNumberGenerator()
    return Data((0..<count).map { _ in UInt8.random(in: .min ... .max, using: &g) })
}
