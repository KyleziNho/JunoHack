import Foundation

/// Helpers for packing things into URL query items.
enum Wire {
    static func base64url(_ data: Data) -> String {
        data.base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }

    static func data(base64url string: String) -> Data? {
        var s = string.replacingOccurrences(of: "-", with: "+").replacingOccurrences(of: "_", with: "/")
        while s.count % 4 != 0 { s += "=" }
        return Data(base64Encoded: s)
    }

    /// Concatenates fixed-length chunks into one blob.
    static func pack(_ chunks: [Data]) -> String {
        base64url(chunks.reduce(into: Data()) { $0.append($1) })
    }

    static func unpack(_ string: String?, chunkLength: Int) -> [Data]? {
        guard let string else { return nil }
        if string.isEmpty { return [] }
        guard let blob = data(base64url: string), blob.count % chunkLength == 0 else { return nil }
        let bytes = [UInt8](blob)
        return stride(from: 0, to: bytes.count, by: chunkLength).map { Data(bytes[$0 ..< $0 + chunkLength]) }
    }

    static func json<T: Encodable>(_ value: T) -> String {
        let e = JSONEncoder()
        e.outputFormatting = .sortedKeys
        return base64url((try? e.encode(value)) ?? Data())
    }

    static func decode<T: Decodable>(_ type: T.Type, from string: String?) -> T? {
        guard let string, let data = data(base64url: string) else { return nil }
        return try? JSONDecoder().decode(T.self, from: data)
    }

    static func clip(_ name: String, _ max: Int) -> String {
        String(name.trimmingCharacters(in: .whitespacesAndNewlines).prefix(max))
    }

    static func randomID() -> String { base64url(randomBytes(8)) }

    /// Keeps the newest buckets (by month), one per key, deterministic order.
    static func newest(_ buckets: [PlaceBucket], limit: Int) -> [PlaceBucket] {
        var seen = Set<String>()
        let unique = buckets.filter { seen.insert($0.key).inserted }
        let sorted = unique.sorted { a, b in a.month != b.month ? a.month > b.month : a.cell < b.cell }
        return Array(sorted.prefix(limit))
    }

    static func countries(_ buckets: [PlaceBucket]) -> [String] {
        Array(Set(buckets.map(\.countryCode).filter { $0.count == 2 })).sorted()
    }

    /// The message form of a bucket: local-only fields are dropped, coordinates rounded.
    struct Bucket: Codable {
        var c: String, m: String, cc: String, n: String, la: Double, lo: Double
        init(_ b: PlaceBucket) {
            c = b.cell; m = b.month; cc = b.countryCode; n = b.name
            la = (b.latitude * 1000).rounded() / 1000
            lo = (b.longitude * 1000).rounded() / 1000
        }
        var bucket: PlaceBucket {
            PlaceBucket(cell: c, month: m, countryCode: cc, name: n, latitude: la, longitude: lo)
        }
    }
}

extension Array where Element == URLQueryItem {
    subscript(_ name: String) -> String? { first { $0.name == name }?.value }
}
