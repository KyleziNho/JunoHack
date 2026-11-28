import Foundation

/// Everything the scanner learned, as stored on disk.
public struct BucketSnapshot: Codable, Hashable, Sendable {
    public var buckets: [PlaceBucket]
    public var scannedAt: Date
    public var photoCount: Int
    public var ownerName: String?
    public var homeCountry: String?
    /// "photos", "demo:sender", "demo:receiver" or "empty"
    public var source: String

    public init(buckets: [PlaceBucket], scannedAt: Date = .now, photoCount: Int,
                ownerName: String? = nil, homeCountry: String? = nil, source: String = "photos") {
        self.buckets = buckets
        self.scannedAt = scannedAt
        self.photoCount = photoCount
        self.ownerName = ownerName
        self.homeCountry = homeCountry
        self.source = source
    }

    public static let empty = BucketSnapshot(buckets: [], scannedAt: .distantPast, photoCount: 0, source: "empty")

    public var placeCount: Int { Set(buckets.map(\.cell)).count }
    public var countries: [String] { Wire.countries(buckets) }
}

/// JSON cache in the App Group container, so the iMessage extension can read what the app scanned.
/// Reads are synchronous and small. Falls back to Application Support if the group is missing.
public final class BucketCache: @unchecked Sendable {
    public static let appGroupID = "group.app.juno.prototype"
    public static let shared = BucketCache()

    public let directory: URL
    public let isUsingAppGroup: Bool
    private let lock = NSLock()

    private var fileURL: URL { directory.appendingPathComponent("buckets.json") }
    private var psiDirectory: URL { directory.appendingPathComponent("psi", isDirectory: true) }

    /// `directory` nil means the App Group container (or the fallback).
    public init(directory: URL? = nil) {
        let fm = FileManager.default
        if let directory {
            self.directory = directory
            isUsingAppGroup = false
        } else if let group = fm.containerURL(forSecurityApplicationGroupIdentifier: Self.appGroupID) {
            self.directory = group.appendingPathComponent("JunoCore", isDirectory: true)
            isUsingAppGroup = true
        } else {
            let base = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
                ?? fm.temporaryDirectory
            self.directory = base.appendingPathComponent("JunoCore", isDirectory: true)
            isUsingAppGroup = false
        }
        try? fm.createDirectory(at: self.directory, withIntermediateDirectories: true)
    }

    public func load() -> BucketSnapshot? {
        guard let data = try? Data(contentsOf: fileURL) else { return nil }
        return try? Self.decoder.decode(BucketSnapshot.self, from: data)
    }

    public func save(_ snapshot: BucketSnapshot) throws {
        try write(snapshot, to: fileURL)
    }

    public func clear() {
        lock.lock(); defer { lock.unlock() }
        try? FileManager.default.removeItem(at: fileURL)
        try? FileManager.default.removeItem(at: psiDirectory)
    }

    /// Demo seed from launch arguments or env wins, then the saved cache, then empty.
    public func loadOrDemo() -> BucketSnapshot {
        if let seed = DemoSeed.active { return seed.snapshot }
        return load() ?? .empty
    }

    // MARK: PSI state

    public func savePSISecret(_ secret: PSI.SenderSecret) throws {
        try write(secret, to: psiURL(secret.inviteID, "sender"))
    }

    public func loadPSISecret(inviteID: String) -> PSI.SenderSecret? {
        read(PSI.SenderSecret.self, from: psiURL(inviteID, "sender"))
    }

    public func savePSIReceiverState(_ state: PSI.ReceiverState) throws {
        try write(state, to: psiURL(state.inviteID, "receiver"))
    }

    public func loadPSIReceiverState(inviteID: String) -> PSI.ReceiverState? {
        read(PSI.ReceiverState.self, from: psiURL(inviteID, "receiver"))
    }

    // MARK: Internals

    private func psiURL(_ id: String, _ role: String) -> URL {
        let safe = id.filter { $0.isLetter || $0.isNumber || $0 == "-" || $0 == "_" }
        return psiDirectory.appendingPathComponent("\(safe).\(role).json")
    }

    private func write<T: Encodable>(_ value: T, to url: URL) throws {
        let data = try Self.encoder.encode(value)
        lock.lock(); defer { lock.unlock() }
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try data.write(to: url, options: [.atomic])
    }

    private func read<T: Decodable>(_ type: T.Type, from url: URL) -> T? {
        guard let data = try? Data(contentsOf: url) else { return nil }
        return try? Self.decoder.decode(T.self, from: data)
    }

    private static let encoder: JSONEncoder = {
        let e = JSONEncoder()
        e.dateEncodingStrategy = .iso8601
        e.outputFormatting = .sortedKeys
        return e
    }()

    private static let decoder: JSONDecoder = {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .iso8601
        return d
    }()
}
