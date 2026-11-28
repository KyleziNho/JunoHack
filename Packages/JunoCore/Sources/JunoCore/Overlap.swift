import Foundation

public enum Overlap {
    /// Receiver side. Hashes my buckets with the invite's salt and intersects with the sender's
    /// digests. Only my buckets that match ever appear in the result.
    ///
    /// With `matchNeighbours`, each of my buckets also tries its 8 neighbouring cells, so two
    /// people either side of a grid line in the same city still match. Each sender digest and
    /// each of my buckets is used at most once; exact cell matches win.
    public static func compute(myBuckets: [PlaceBucket], invite: SealedInvite,
                               receiverName: String = "", receiverCountry: String = "",
                               matchNeighbours: Bool = true) -> RevealResult {
        let hasher = BucketHasher(salt: invite.salt)
        let theirs = Set(invite.bucketDigests)

        struct Candidate { let digest: Data; let bucket: PlaceBucket; let rank: Int }
        var candidates: [Candidate] = []
        var seen = Set<String>()
        for bucket in myBuckets where seen.insert(bucket.key).inserted {
            let cells = matchNeighbours ? PlaceBucket.neighbourCells(of: bucket.cell) : [bucket.cell]
            for (rank, cell) in cells.enumerated() {
                let d = hasher.digest(key: "\(cell)|\(bucket.month)")
                if theirs.contains(d) { candidates.append(Candidate(digest: d, bucket: bucket, rank: rank == 0 ? 0 : 1)) }
            }
        }
        candidates.sort { a, b in
            if a.rank != b.rank { return a.rank < b.rank }
            if a.bucket.photoCount != b.bucket.photoCount { return a.bucket.photoCount > b.bucket.photoCount }
            return a.bucket.key < b.bucket.key
        }
        var usedDigests = Set<Data>(), usedKeys = Set<String>()
        var matches: [PlaceBucket] = []
        for c in candidates where !usedDigests.contains(c.digest) && !usedKeys.contains(c.bucket.key) {
            usedDigests.insert(c.digest)
            usedKeys.insert(c.bucket.key)
            matches.append(c.bucket)
        }

        let theirCountries = Set(invite.countryDigests)
        var shared = Wire.countries(myBuckets).filter { theirCountries.contains(hasher.countryDigest($0)) }
        shared += matches.map(\.countryCode).filter { $0.count == 2 }

        return RevealResult(inviteID: invite.id,
                            senderName: invite.senderName, senderCountry: invite.senderCountry,
                            receiverName: receiverName, receiverCountry: receiverCountry,
                            matches: matches, sharedCountries: shared)
    }
}
