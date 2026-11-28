import Foundation
import Testing
@testable import JunoCore

@Suite("Buckets")
struct BucketTests {
    @Test func lisbonCellAndCentre() {
        let cell = PlaceBucket.cell(latitude: 38.7223, longitude: -9.1393)
        #expect(cell == "g:154:-37")
        let c = PlaceBucket.centre(ofCell: cell)!
        #expect(abs(c.latitude - 38.625) < 1e-9 && abs(c.longitude - (-9.125)) < 1e-9)
        #expect(PlaceBucket.cell(latitude: c.latitude, longitude: c.longitude) == cell)
    }

    @Test func monthIsUTCAndLabelled() {
        let b = PlaceBucket(latitude: 38.72, longitude: -9.14, date: Date(timeIntervalSince1970: 1_565_740_800),
                            countryCode: "pt", name: "Lisbon")
        #expect(b.month == "2019-08")
        #expect(b.monthLabel == "Aug 2019")
        #expect(b.countryCode == "PT")
        #expect(b.flag == "🇵🇹")
        #expect(b.latitude == 38.625) // snapped, never the exact coordinate
    }

    @Test func neighboursWrapAtAntimeridian() {
        let n = PlaceBucket.neighbourCells(of: "g:0:719")
        #expect(n.count == 9 && n.first == "g:0:719")
        #expect(n.contains("g:0:-720"))
    }

    @Test func countryTables() {
        #expect(Countries.alpha3(fromAlpha2: "PT") == "PRT")
        #expect(Countries.alpha2(fromAlpha3: "JPN") == "JP")
        #expect(Countries.flag("gb") == "🇬🇧")
        #expect(Countries.flag("") == "")
    }
}

@Suite("Hashing")
struct HashingTests {
    @Test func deterministic() {
        let salt = Data(repeating: 7, count: 16)
        let a = BucketHasher(salt: salt).digest(key: "g:154:-37|2019-08")
        let b = BucketHasher(salt: salt).digest(key: "g:154:-37|2019-08")
        #expect(a == b)
        #expect(a.count == BucketHasher.digestLength)
    }

    @Test func saltSeparation() {
        let key = "g:154:-37|2019-08"
        let a = BucketHasher(salt: Data(repeating: 1, count: 16)).digest(key: key)
        let b = BucketHasher(salt: Data(repeating: 2, count: 16)).digest(key: key)
        #expect(a != b)
        #expect(BucketHasher.randomSalt() != BucketHasher.randomSalt())
    }

    @Test func domainSeparation() {
        let h = BucketHasher(salt: Data(repeating: 3, count: 16))
        #expect(h.digest(key: "PT") != h.countryDigest("PT"))
        #expect(h.digest(key: "g:1:1|2019-08") != h.digest(key: "g:1:1|2019-09"))
    }
}

@Suite("URL encoding")
struct EncodingTests {
    @Test func inviteRoundTrip() throws {
        let invite = SealedInvite.make(buckets: DemoSeed.sender.buckets, senderName: "Kyle & co", senderCountry: "GB")
        let url = JunoMessage.invite(invite).url
        guard case .invite(let decoded)? = JunoMessage(url: url) else { Issue.record("not an invite"); return }
        #expect(decoded == invite)
        #expect(decoded.senderFlag == "🇬🇧")
        #expect(!url.absoluteString.contains("Lisbon"))
    }

    @Test func revealRoundTripStripsLocalFields() throws {
        let invite = SealedInvite.make(buckets: DemoSeed.sender.buckets, senderName: "You", senderCountry: "GB")
        let result = Overlap.compute(myBuckets: DemoSeed.receiver.buckets, invite: invite,
                                     receiverName: "Maya", receiverCountry: "PT")
        let url = JunoMessage.reveal(result).url
        #expect(url.absoluteString.count < JunoMessage.maxURLLength)
        guard case .reveal(let decoded)? = JunoMessage(url: url) else { Issue.record("not a reveal"); return }
        #expect(decoded.count == 7)
        #expect(decoded.matches.map(\.key) == result.matches.map(\.key))
        #expect(decoded.matches.allSatisfy { $0.firstSeen == nil && $0.photoCount == 0 })
        #expect(decoded.sharedCountries == result.sharedCountries)
        #expect(decoded.senderName == "You" && decoded.receiverName == "Maya")
    }

    @Test func rejectsGarbage() {
        #expect(JunoMessage(url: URL(string: "https://juno.app/m?k=invite&v=1")) == nil)
        #expect(JunoMessage(url: URL(string: "https://example.com")) == nil)
        #expect(JunoMessage(url: nil) == nil)
    }
}

@Suite("Overlap")
struct OverlapTests {
    @Test func demoSeedsCrossExactlySevenTimes() {
        let invite = SealedInvite.make(buckets: DemoSeed.sender.buckets, senderName: "You", senderCountry: "GB")
        let result = Overlap.compute(myBuckets: DemoSeed.receiver.buckets, invite: invite,
                                     receiverName: "Maya", receiverCountry: "PT")
        #expect(result.count == 7)
        #expect(result.matches.map(\.key) == DemoSeed.crossingKeys)
        #expect(result.matches.map(\.name) == ["New York", "Lisbon", "London", "Paris", "Barcelona", "Tokyo", "Bali"])
        #expect(result.sharedCountries == ["ES", "FR", "GB", "ID", "IT", "JP", "PT", "US"])
    }

    @Test func symmetricAndExactWithoutNeighbours() {
        let invite = SealedInvite.make(buckets: DemoSeed.receiver.buckets, senderName: "Maya", senderCountry: "PT")
        let a = Overlap.compute(myBuckets: DemoSeed.sender.buckets, invite: invite, matchNeighbours: false)
        #expect(a.matches.map(\.key) == DemoSeed.crossingKeys)
    }

    @Test func neighbourCellsMatchAcrossGridLine() {
        let date = Date(timeIntervalSince1970: 1_565_740_800)
        let a = PlaceBucket(latitude: 38.999, longitude: -9.1, date: date, countryCode: "PT", name: "A")
        let b = PlaceBucket(latitude: 39.001, longitude: -9.1, date: date, countryCode: "PT", name: "B")
        #expect(a.cell != b.cell)
        let invite = SealedInvite.make(buckets: [a], senderName: "x", senderCountry: "PT")
        #expect(Overlap.compute(myBuckets: [b], invite: invite).count == 1)
        #expect(Overlap.compute(myBuckets: [b], invite: invite, matchNeighbours: false).count == 0)
    }

    @Test func wrongSaltFindsNothing() {
        var invite = SealedInvite.make(buckets: DemoSeed.sender.buckets, senderName: "You", senderCountry: "GB")
        invite.salt = BucketHasher.randomSalt()
        #expect(Overlap.compute(myBuckets: DemoSeed.receiver.buckets, invite: invite).count == 0)
    }

    @Test func senderLocalises() {
        let invite = SealedInvite.make(buckets: DemoSeed.sender.buckets, senderName: "You", senderCountry: "GB")
        let r = Overlap.compute(myBuckets: DemoSeed.receiver.buckets, invite: invite)
        let mine = r.localised(to: DemoSeed.sender.buckets)
        #expect(mine.count == 7)
        #expect(mine.matches.allSatisfy { $0.firstSeen != nil })
    }
}

@Suite("Payload cap")
struct CapTests {
    static func bigLibrary(_ n: Int) -> [PlaceBucket] {
        (0 ..< n).map { i in
            PlaceBucket(cell: "g:\(i % 300):\(i / 300)", month: String(format: "%04d-%02d", 2000 + i / 12 % 25, i % 12 + 1),
                        countryCode: Countries.alpha2(fromAlpha3: ["PRT", "FRA", "JPN", "USA", "ESP", "GBR", "IDN", "ITA", "DEU", "BRA"][i % 10])!,
                        name: "Place \(i)", latitude: 0, longitude: 0)
        }
    }

    @Test func inviteStaysUnderFourKilobytes() {
        let invite = SealedInvite.make(buckets: Self.bigLibrary(5_000),
                                       senderName: String(repeating: "Ä", count: 200), senderCountry: "GB")
        let url = JunoMessage.invite(invite).url.absoluteString
        #expect(url.count <= JunoMessage.maxURLLength)
        #expect(invite.bucketDigests.count <= SealedInvite.maxBucketDigests)
        #expect(invite.senderName.count == SealedInvite.maxNameLength)
    }

    @Test func capKeepsNewestAndDropsOldest() {
        let old = PlaceBucket(cell: "g:1:1", month: "1999-01", countryCode: "PT", name: "Old", latitude: 0, longitude: 0)
        let library = [old] + Self.bigLibrary(400)
        let invite = SealedInvite.make(buckets: library, senderName: "You", senderCountry: "GB")
        #expect(Overlap.compute(myBuckets: [old], invite: invite, matchNeighbours: false).count == 0)
        let newest = Wire.newest(library, limit: 1)
        #expect(Overlap.compute(myBuckets: newest, invite: invite, matchNeighbours: false).count == 1)
    }

    @Test func digestsSortedDeterministically() {
        let salt = Data(repeating: 9, count: 16)
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        let a = SealedInvite.make(buckets: DemoSeed.sender.buckets, senderName: "You", senderCountry: "GB", salt: salt, now: now)
        let b = SealedInvite.make(buckets: DemoSeed.sender.buckets.reversed(), senderName: "You", senderCountry: "GB", salt: salt, now: now)
        #expect(a.bucketDigests == b.bucketDigests)
        #expect(a.bucketDigests == a.bucketDigests.sorted { $0.lexicographicallyPrecedes($1) })
    }
}

@Suite("PSI")
struct PSITests {
    @Test func demoSeedsCrossSevenTimesOverThreeTurns() throws {
        let (invite, secret) = try PSI.makeInvite(buckets: DemoSeed.sender.buckets, senderName: "You", senderCountry: "GB")
        // Turn 1 over the wire
        guard case .psiInvite(let inv)? = JunoMessage(url: JunoMessage.psiInvite(invite).url) else { Issue.record("t1"); return }
        let (response, state) = try PSI.respond(to: inv, myBuckets: DemoSeed.receiver.buckets,
                                                receiverName: "Maya", receiverCountry: "PT")
        // Turn 2
        let url2 = JunoMessage.psiResponse(response).url
        #expect(url2.absoluteString.count <= JunoMessage.maxURLLength)
        guard case .psiResponse(let resp)? = JunoMessage(url: url2) else { Issue.record("t2"); return }
        let (finish, senderResult) = try PSI.finish(response: resp, secret: secret, myBuckets: DemoSeed.sender.buckets)
        #expect(senderResult.matches.map(\.key) == DemoSeed.crossingKeys)
        #expect(senderResult.sharedCountries == ["ES", "FR", "GB", "ID", "IT", "JP", "PT", "US"])
        // Turn 3
        guard case .psiFinish(let fin)? = JunoMessage(url: JunoMessage.psiFinish(finish).url) else { Issue.record("t3"); return }
        let receiverResult = PSI.reveal(finish: fin, state: state, myBuckets: DemoSeed.receiver.buckets)
        #expect(receiverResult.matches.map(\.key) == DemoSeed.crossingKeys)
        #expect(receiverResult.sharedCountries == senderResult.sharedCountries)
        #expect(receiverResult.senderName == "You" && receiverResult.receiverName == "Maya")
    }

    @Test func blindingCommutes() throws {
        let x = try PSI.hashToCurve("b|g:154:-37|2019-08", salt: Data(repeating: 1, count: 16))
        let a = P256Key(), b = P256Key()
        #expect(try PSI.blind(PSI.blind(x, a.key), b.key) == PSI.blind(PSI.blind(x, b.key), a.key))
    }

    @Test func fullSizeMessagesFit() throws {
        let lib = CapTests.bigLibrary(2_000)
        let (invite, _) = try PSI.makeInvite(buckets: lib, senderName: String(repeating: "x", count: 99), senderCountry: "GB")
        #expect(invite.blinded.count <= PSI.maxElements)
        #expect(JunoMessage.psiInvite(invite).url.absoluteString.count <= JunoMessage.maxURLLength)
        let (response, _) = try PSI.respond(to: invite, myBuckets: lib, receiverName: String(repeating: "y", count: 99), receiverCountry: "PT")
        #expect(JunoMessage.psiResponse(response).url.absoluteString.count <= JunoMessage.maxURLLength)
    }

    @Test func secretsPersist() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let cache = BucketCache(directory: dir)
        let (_, secret) = try PSI.makeInvite(buckets: DemoSeed.sender.buckets, senderName: "You", senderCountry: "GB")
        try cache.savePSISecret(secret)
        #expect(cache.loadPSISecret(inviteID: secret.inviteID) == secret)
        try? FileManager.default.removeItem(at: dir)
    }
}

import CryptoKit
struct P256Key { let key = P256.KeyAgreement.PrivateKey() }

@Suite("Cache, seeds and copy")
struct MiscTests {
    @Test func cacheRoundTrip() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let cache = BucketCache(directory: dir)
        #expect(cache.load() == nil)
        let snap = DemoSeed.receiver.snapshot
        try cache.save(snap)
        #expect(cache.load() == snap)
        cache.clear()
        #expect(cache.load() == nil)
        try? FileManager.default.removeItem(at: dir)
    }

    @Test func launchArguments() {
        #expect(DemoSeed.fromLaunchArguments(["app", "-demoSeed", "receiver"], environment: [:]) == .receiver)
        #expect(DemoSeed.fromLaunchArguments(["app", "-demoSeed=sender"], environment: [:]) == .sender)
        #expect(DemoSeed.fromLaunchArguments(["app"], environment: ["JUNO_DEMO_SEED": "receiver"]) == .receiver)
        #expect(DemoSeed.fromLaunchArguments(["app", "-demo"], environment: [:]) == nil)
    }

    @Test func seedsHaveOwnPlaces() {
        let s = Set(DemoSeed.sender.buckets.map(\.key)), r = Set(DemoSeed.receiver.buckets.map(\.key))
        #expect(s.subtracting(r).count >= 5 && r.subtracting(s).count >= 5)
        #expect(DemoSeed.sender.snapshot.ownerName == "You" && DemoSeed.receiver.personName == "Maya")
    }

    @Test func nearMissCopy() {
        let invite = SealedInvite.make(buckets: DemoSeed.sender.buckets, senderName: "You", senderCountry: "GB")
        let result = Overlap.compute(myBuckets: DemoSeed.receiver.buckets, invite: invite)
        let misses = Timeline.nearMisses(from: result, detail: DemoSeed.detail(for:))
        let lisbon = misses[1]
        #expect(lisbon.headline == "Lisbon, Aug 2019")
        #expect(lisbon.caption == "lisbon, aug 2019. same street, 2 hours apart")
        #expect(lisbon.pill == "200m apart")
        #expect(lisbon.sentence == "You were 2 hours apart in Lisbon, Aug 2019")
        #expect(lisbon.detail == "Same street, 2 hours apart")

        let plain = Timeline.nearMiss(lisbon.bucket, detail: nil)
        #expect(plain.pill == "same month")
        #expect(plain.sentence == "You were both in Lisbon in Aug 2019")

        let cards = Timeline.cards(for: misses, friendName: "Maya")
        #expect(cards.count == 9)
        #expect(cards.allSatisfy { !$0.prompt.contains("\u{2014}") && !$0.prompt.contains("{") })
        #expect(cards.first?.prompt == "You've crossed paths 7 times. Which one was the closest call?")
        #expect(cards.first?.nearMissID == DemoSeed.crossingKeys[6]) // Bali, 50m
    }
}
