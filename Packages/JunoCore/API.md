# JunoCore public API (stable)

Local Swift package shared by the Juno app and the JunoMessages iMessage extension.
`import JunoCore`. Platforms: iOS 26, macOS 15 (tests). No third-party dependencies.
Everything is `Sendable` unless noted. If this file changes, it changes in the same commit as the code.

Add to project.yml:

```yaml
packages:
  JunoCore:
    path: Packages/JunoCore
# then in each target: dependencies: [{ package: JunoCore }]
```

## Typical flow (hash mode, the default)

```swift
// Sender (extension, compose):
let snapshot = BucketCache.shared.loadOrDemo()           // fast, synchronous
let invite = SealedInvite.make(buckets: snapshot.buckets,
                               senderName: snapshot.ownerName ?? "You",
                               senderCountry: snapshot.homeCountry ?? "GB")
message.url = JunoMessage.invite(invite).url              // MSMessage(session:)

// Receiver (extension, didSelect / willBecomeActive):
guard case .invite(let invite)? = JunoMessage(url: message.url) else { return }
let mine = BucketCache.shared.loadOrDemo()
let result = Overlap.compute(myBuckets: mine.buckets, invite: invite,
                             receiverName: mine.ownerName ?? "Maya",
                             receiverCountry: mine.homeCountry ?? "PT")
let reply = MSMessage(session: message.session!)
reply.url = JunoMessage.reveal(result).url                // same bubble updates in place

// Anyone viewing the revealed bubble:
let nearMisses = Timeline.nearMisses(from: result)        // uses demo detail when the seed is active
let cards = Timeline.cards(for: nearMisses, friendName: result.senderName)
```

## Types

### `PlaceBucket` (Codable, Hashable, Identifiable)
A coarse place-and-month cell. The cell is a 0.25 degree lat/lon grid (about 28 km north-south,
narrower east-west away from the equator), so roughly "city level".
```swift
public struct PlaceBucket {
    public var cell: String          // "g:<latIndex>:<lonIndex>", e.g. "g:154:-37" (Lisbon)
    public var month: String         // "2019-08" (UTC)
    public var countryCode: String   // ISO 3166 alpha-2, "PT". "" if unknown
    public var name: String          // display name, "Lisbon"
    public var latitude: Double      // cell centre, never the exact photo coordinate
    public var longitude: Double
    public var firstSeen: Date?      // LOCAL ONLY, never put in a message
    public var lastSeen: Date?       // LOCAL ONLY
    public var photoCount: Int       // LOCAL ONLY
    public var key: String           // "\(cell)|\(month)", also `id`
    public var flag: String          // "🇵🇹" ("" if no country)
    public var monthDate: Date?      // first day of the month, UTC
    public var monthLabel: String    // "Aug 2019" (fixed English, no locale)

    public init(cell:month:countryCode:name:latitude:longitude:firstSeen:lastSeen:photoCount:)
    /// Buckets a raw point. Lat/lon are snapped to the cell centre.
    public init(latitude:longitude:date:countryCode:name:photoCount: = 1)
    public static func cell(latitude: Double, longitude: Double) -> String
    public static func centre(ofCell: String) -> (latitude: Double, longitude: Double)?
    public static func neighbourCells(of cell: String) -> [String]   // 3x3 block incl. itself
    public static func month(for date: Date) -> String               // "2019-08"
    public static let cellSizeDegrees: Double                         // 0.25
}
```

### `BucketHasher`
HMAC-SHA256 keyed by a per-conversation random salt, truncated to 12 bytes.
```swift
public struct BucketHasher {
    public static let digestLength = 12
    public static let saltLength = 16
    public let salt: Data
    public init(salt: Data)
    public static func randomSalt() -> Data
    public func digest(key: String) -> Data          // HMAC(salt, "juno.v1|b|" + key)
    public func digest(_ bucket: PlaceBucket) -> Data
    public func countryDigest(_ alpha2: String) -> Data // HMAC(salt, "juno.v1|c|" + code)
}
```

### `SealedInvite` (Codable, Hashable)
The sealed bubble payload. Contains only salted digests, never cleartext places.
```swift
public struct SealedInvite {
    public static let currentVersion = 1
    public static let maxBucketDigests = 200   // newest 200 buckets kept, oldest dropped
    public static let maxCountryDigests = 64
    public static let maxNameLength = 32
    public var version: Int
    public var id: String                      // random, base64url, 8 bytes
    public var salt: Data
    public var senderName: String
    public var senderCountry: String           // alpha-2, "GB"
    public var senderFlag: String              // computed from senderCountry
    public var bucketDigests: [Data]           // sorted by byte value (hides order)
    public var countryDigests: [Data]          // sorted by byte value
    public var createdAt: Date
    public static func make(buckets: [PlaceBucket], senderName: String, senderCountry: String,
                            salt: Data = BucketHasher.randomSalt(), now: Date = .now) -> SealedInvite
    public var queryItems: [URLQueryItem]
    public init?(queryItems: [URLQueryItem])
}
```
Size: digests are packed into one base64url blob. 200 x 12 bytes = 3200 chars, so a full invite URL
stays under 4 KB (asserted in tests: `JunoMessage.maxURLLength == 4096`).

### `RevealResult` (Codable, Hashable)
```swift
public struct RevealResult {
    public static let maxMatches = 24
    public var inviteID: String
    public var senderName: String, senderCountry: String
    public var receiverName: String, receiverCountry: String
    public var matches: [PlaceBucket]     // cleartext ONLY for the intersection, sorted oldest first
    public var sharedCountries: [String]  // alpha-2, both have been there at any time, sorted
    public var count: Int                 // matches.count ("you've crossed paths 7 times")
    public var senderFlag: String, receiverFlag: String
    public var sharedFlags: [String]
    public var queryItems: [URLQueryItem] // local-only fields (firstSeen etc.) are stripped
    public init?(queryItems: [URLQueryItem])
    /// Sender side: swap in my own versions of the matched buckets (drops any I don't have).
    public func localised(to myBuckets: [PlaceBucket]) -> RevealResult
}
```

### `Overlap`
```swift
public enum Overlap {
    /// Receiver side. Hashes my buckets with the invite's salt and intersects.
    /// matchNeighbours: also tries the 8 neighbouring cells of each of my buckets, so two people
    /// either side of a grid line in the same city still match. One match per sender digest.
    public static func compute(myBuckets: [PlaceBucket], invite: SealedInvite,
                               receiverName: String = "", receiverCountry: String = "",
                               matchNeighbours: Bool = true) -> RevealResult
}
```

### `JunoMessage` (the MSMessage.url codec)
```swift
public enum JunoMessage: Hashable {
    case invite(SealedInvite)          // hash mode, turn 1
    case reveal(RevealResult)          // hash mode, turn 2 (bubble updates in place)
    case psiInvite(PSI.Invite)         // PSI mode, turn 1
    case psiResponse(PSI.Response)     // PSI mode, turn 2
    case psiFinish(PSI.Finish)         // PSI mode, turn 3
    public static let baseURL: URL     // https://juno.app/m
    public static let maxURLLength = 4096
    public init?(url: URL?)
    public var url: URL
    public var kind: String            // "invite" | "reveal" | "psi1" | "psi2" | "psi3"
}
```

### `PSI` (real private set intersection, opt-in)
ECDH-PSI on P-256 with CryptoKit. Each side blinds hashed-to-curve elements with a secret scalar;
H(x)^ab is compared, so neither side can test guesses offline. Three turns because the receiver
cannot finish alone. Elements: up to 40 newest buckets plus up to 16 countries (`maxElements = 56`).
```swift
public enum PSI {
    public static let maxBuckets = 40, maxCountries = 16, maxElements = 56
    public static var isEnabled: Bool              // `-psi` launch arg or JUNO_PSI=1 env
    public struct Invite: Codable, Hashable        // id, salt, senderName, senderCountry, createdAt, blinded
    public struct SenderSecret: Codable            // keep on the sender device (BucketCache)
    public struct Response: Codable, Hashable      // inviteID, receiverName, receiverCountry, ...
    public struct ReceiverState: Codable           // keep on the receiver device (BucketCache)
    public struct Finish: Codable, Hashable        // inviteID, names, matchedReceiverIndices

    // Turn 1, sender
    public static func makeInvite(buckets: [PlaceBucket], senderName: String,
                                  senderCountry: String) throws -> (Invite, SenderSecret)
    // Turn 2, receiver
    public static func respond(to invite: Invite, myBuckets: [PlaceBucket],
                               receiverName: String, receiverCountry: String) throws -> (Response, ReceiverState)
    // Turn 3, sender: learns the intersection and tells the receiver which of theirs matched
    public static func finish(response: Response, secret: SenderSecret,
                              myBuckets: [PlaceBucket]) throws -> (Finish, RevealResult)
    // Receiver, on seeing turn 3
    public static func reveal(finish: Finish, state: ReceiverState,
                              myBuckets: [PlaceBucket]) -> RevealResult
}
```
PSI flow in the extension:
```swift
// Sender, compose:  let (inv, secret) = try PSI.makeInvite(...); try BucketCache.shared.savePSISecret(secret)
//                   message.url = JunoMessage.psiInvite(inv).url
// Receiver taps:    let (resp, state) = try PSI.respond(to: inv, ...); try cache.savePSIReceiverState(state)
//                   reply.url = JunoMessage.psiResponse(resp).url          // bubble shows "unsealing..."
// Sender sees psi2: let secret = cache.loadPSISecret(inviteID: resp.inviteID)!
//                   let (fin, mine) = try PSI.finish(response: resp, secret: secret, myBuckets: ...)
//                   reply.url = JunoMessage.psiFinish(fin).url             // sender can reveal `mine` now
// Receiver sees psi3: PSI.reveal(finish: fin, state: cache.loadPSIReceiverState(inviteID: fin.inviteID)!, myBuckets: ...)
```
Persist secrets with `BucketCache.shared.savePSISecret(_:)` / `loadPSISecret(inviteID:)` and
`savePSIReceiverState(_:)` / `loadPSIReceiverState(inviteID:)`.

### `NearMiss`, `ConversationCard`, `Timeline`
```swift
public struct NearMiss: Identifiable, Hashable, Codable {
    public var id: String                    // bucket key
    public var bucket: PlaceBucket
    public var distanceApartMetres: Double?  // demo detail only (see PRIVACY.md)
    public var timeApart: TimeInterval?      // demo detail only
    public var headline: String              // "Lisbon, Aug 2019"
    public var detail: String                // "Same street, 2 hours apart"
    public var sentence: String              // "You were 2 hours apart in Lisbon, Aug 2019"
    public var caption: String               // handwritten, lowercase: "lisbon, aug 2019. same street, 2 hours apart"
    public var pill: String                  // "200m apart" | "2 hours apart" | "same month"
}
public struct NearMissDetail: Hashable, Codable { distanceApartMetres, timeApart, note: String? }
public struct ConversationCard: Identifiable, Hashable, Codable {
    public var id: String
    public var emoji: String
    public var prompt: String               // sentence case, no em dashes
    public var nearMissID: String?
}
public enum Timeline {
    /// detail: defaults to DemoSeed detail when a demo seed is active, else nil (real data has no
    /// cross-person timing, so copy falls back to "Both here in Aug 2019").
    public static func nearMisses(from result: RevealResult,
                                  detail: ((PlaceBucket) -> NearMissDetail?)? = nil) -> [NearMiss]
    public static func nearMiss(_ bucket: PlaceBucket, detail: NearMissDetail?) -> NearMiss
    /// A summary card, one card per near miss, and a closing "next time" card.
    public static func cards(for nearMisses: [NearMiss], friendName: String) -> [ConversationCard]
}
```

### `BucketCache`
JSON file `buckets.json` in the App Group container `group.app.juno.prototype`, falling back to
Application Support when the group is unavailable. Reads are synchronous and small (tens of KB).
```swift
public struct BucketSnapshot: Codable, Hashable {
    public var buckets: [PlaceBucket]
    public var scannedAt: Date
    public var photoCount: Int        // photos scanned
    public var ownerName: String?     // "You" / "Maya"
    public var homeCountry: String?   // alpha-2
    public var source: String         // "photos" | "demo:sender" | "demo:receiver"
    public var placeCount: Int        // distinct cells
    public var countries: [String]    // distinct alpha-2, sorted
}
public final class BucketCache: @unchecked Sendable {
    public static let appGroupID = "group.app.juno.prototype"
    public static let shared: BucketCache
    public init(directory: URL? = nil)   // nil = App Group, else fallback
    public let directory: URL
    public let isUsingAppGroup: Bool
    public func load() -> BucketSnapshot?
    public func save(_ snapshot: BucketSnapshot) throws
    public func clear()
    /// Demo seed from launch args / env wins, then the saved cache, then an empty snapshot.
    public func loadOrDemo() -> BucketSnapshot
    public func savePSISecret(_: PSI.SenderSecret) throws
    public func loadPSISecret(inviteID: String) -> PSI.SenderSecret?
    public func savePSIReceiverState(_: PSI.ReceiverState) throws
    public func loadPSIReceiverState(inviteID: String) -> PSI.ReceiverState?
}
```

### `PhotoScanner` (MAIN APP ONLY, `#if canImport(Photos)`)
Reads only `PHAsset.location` and `creationDate`. Never requests image data.
```swift
public struct ScanProgress: Sendable, Hashable {       // available on all platforms
    public enum Phase: Sendable { case requestingAccess, denied, reading, naming, saving, done }
    public var phase: Phase
    public var photosScanned: Int, totalPhotos: Int
    public var placesFound: Int, countriesFound: Int
    public var latestPlaceName: String?
    public var fraction: Double
    public var snapshot: BucketSnapshot?               // set when phase == .done
}
public final class PhotoScanner: Sendable {
    public typealias CountryResolver = @Sendable (_ latitude: Double, _ longitude: Double) -> String?  // alpha-2
    /// countryResolver: optional offline lookup, e.g. ClayGlobe:
    ///   { lat, lon in GlobeManager.countryCode(latitude: lat, longitude: lon).flatMap(Countries.alpha2(fromAlpha3:)) }
    public init(cache: BucketCache = .shared, ownerName: String = "You", homeCountry: String? = nil,
                countryResolver: CountryResolver? = nil,
                maxGeocodes: Int = 40)
    public static func requestAccess() async -> Bool
    public func scan() -> AsyncStream<ScanProgress>    // saves to cache before yielding .done
}
```
Naming order: built-in offline gazetteer (about 100 big cities) then `countryResolver`, then
CLGeocoder (rate limited to one request per 1.2 s, capped at `maxGeocodes`, cached on disk).

### `DemoSeed`
```swift
public enum DemoSeed: String, CaseIterable {
    case sender, receiver                     // "You" (GB), "Maya" (PT)
    public var personName: String
    public var homeCountry: String
    public var buckets: [PlaceBucket]         // deterministic
    public var snapshot: BucketSnapshot
    public var photoCount: Int
    public var other: DemoSeed
    /// Reads `-demoSeed sender|receiver` (or `-demoSeed=receiver`, or env JUNO_DEMO_SEED).
    public static func fromLaunchArguments(_ arguments: [String] = ProcessInfo.processInfo.arguments,
                                           environment: [String: String] = ProcessInfo.processInfo.environment) -> DemoSeed?
    public static var active: DemoSeed?       // fromLaunchArguments(), cached
    public static let crossingKeys: [String]  // the 7 expected bucket keys, oldest first
    public static func detail(for bucket: PlaceBucket) -> NearMissDetail?
}
```
The 7 crossings: New York Dec 2018, Lisbon Aug 2019, London Feb 2020, Paris Sep 2021,
Barcelona Jul 2022, Tokyo Apr 2023, Bali Jan 2024. Shared countries (8): ES, FR, GB, ID, IT, JP, PT, US
(both went to Italy, but at different times and places, so it is a shared country, not a crossing).

Launch arguments reach only the process they are set on. For the Messages simulator, put
`-demoSeed sender` or `-demoSeed receiver` (and `-psi` if wanted) on the **JunoMessages extension
scheme's** Run arguments, or set env `JUNO_DEMO_SEED`. Alternatively the app can write a seed
into the shared cache: `try BucketCache.shared.save(DemoSeed.receiver.snapshot)`.

### Helpers
```swift
public enum Countries {
    public static func flag(_ alpha2: String) -> String
    public static func alpha3(fromAlpha2: String) -> String?   // for ClayGlobe ("PT" -> "PRT")
    public static func alpha2(fromAlpha3: String) -> String?
    public static func name(_ alpha2: String) -> String        // English, "Portugal"
}
public enum Gazetteer {
    public struct City: Sendable, Hashable { name, countryCode, latitude, longitude }
    public static let cities: [City]
    public static func nearest(latitude: Double, longitude: Double, within km: Double = 40) -> City?
    public static func city(named: String) -> City?
}
```
