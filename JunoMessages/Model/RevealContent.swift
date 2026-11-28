import Foundation
import JunoCore

/// Everything the revealed bubble and the expanded reveal show, from the
/// point of view of whoever is looking.
struct RevealContent: Equatable {
    var count: Int
    var friendName: String
    var myName: String
    var myFlag: String
    var friendFlag: String
    var sharedFlags: [String]
    /// ISO alpha-3 for ClayGlobe.
    var sharedAlpha3: Set<String>
    /// "same month in lisbon"
    var pill: String
    var heroLatitude: Double
    var heroLongitude: Double
    var nearMisses: [NearMiss]
    var cards: [ConversationCard]

    var crossingsWord: String { count == 1 ? "crossing" : "crossings" }

    /// - viewerIsInviter: true for the person who sent the sealed bubble.
    init(result: RevealResult, viewerIsInviter: Bool, useDemoDetail: Bool) {
        count = result.count
        if viewerIsInviter {
            friendName = result.receiverName.isEmpty ? "your friend" : result.receiverName
            myName = result.senderName
            myFlag = result.senderFlag
            friendFlag = result.receiverFlag
        } else {
            friendName = result.senderName.isEmpty ? "your friend" : result.senderName
            myName = result.receiverName
            myFlag = result.receiverFlag
            friendFlag = result.senderFlag
        }
        sharedFlags = result.sharedFlags
        sharedAlpha3 = Set(result.sharedCountries.compactMap { Countries.alpha3(fromAlpha2: $0) })

        let misses = Timeline.nearMisses(from: result,
                                         detail: useDemoDetail ? { DemoSeed.detail(for: $0) } : nil)
        nearMisses = misses
        cards = Timeline.cards(for: misses, friendName: friendName)

        // The headline crossing: the closest call in time, else the latest.
        let best = misses.min { ($0.timeApart ?? .infinity) < ($1.timeApart ?? .infinity) } ?? misses.last
        if let best {
            pill = "same month in \(best.bucket.name.lowercased())"
            heroLatitude = best.bucket.latitude
            heroLongitude = best.bucket.longitude
        } else {
            pill = result.sharedCountries.isEmpty ? "not yet" : "\(result.sharedCountries.count) countries in common"
            heroLatitude = 38.7
            heroLongitude = -9.1
        }
    }

    /// The demo pair as Maya sees it, for previews and the debug harness.
    static var sample: RevealContent {
        let invite = SealedInvite.make(buckets: DemoSeed.sender.buckets,
                                       senderName: DemoSettings.demoSenderName,
                                       senderCountry: DemoSeed.sender.homeCountry)
        let result = Overlap.compute(myBuckets: DemoSeed.receiver.buckets, invite: invite,
                                     receiverName: DemoSeed.receiver.personName,
                                     receiverCountry: DemoSeed.receiver.homeCountry)
        return RevealContent(result: result, viewerIsInviter: true, useDemoDetail: true)
    }
}

typealias NearMissView = NearMiss
typealias ConversationCardModel = ConversationCard
