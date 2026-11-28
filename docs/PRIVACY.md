# Juno privacy, honestly

Juno answers "where have we crossed paths?" inside an iMessage chat. Here is exactly what moves
between phones, and where the limits are.

## What happens on your phone

The Juno app reads two fields from each item in your photo library: its **location** and its
**creation date**. It never loads image data. Each point is snapped to a coarse **bucket**: a
0.25 degree grid square (about 28 km, roughly a city) plus a month, like "Lisbon, Aug 2019".
Exact coordinates are thrown away straight away; even the local cache only stores the centre of
each grid square. The buckets sit in a small JSON file in the app's App Group container, so the
iMessage extension can read them without scanning anything itself.

## What leaves the device

When you send a sealed bubble, the message carries:

- your display name and home country flag,
- a random 16-byte **salt**, fresh for every invite,
- for each bucket, `HMAC-SHA256(salt, "cell|month")` truncated to 12 bytes, sorted so the order
  says nothing about time, plus the same kind of digest for each country you have been to.

That is all. No place names, no coordinates, no dates in the clear.

Your friend's phone hashes **their own** buckets with your salt and compares. The bubble then
updates in place with **only the matches**: the shared place-and-month buckets and shared
countries. That intersection is the one thing either of you sees in the clear.

## What never leaves

- Photos, thumbnails or any image data.
- Exact coordinates or exact timestamps (the "2 hours apart" detail in the demo is mock data; real
  timing between two people would need extra data we deliberately do not send).
- Places that do not overlap. Your friend's non-matching places are never sent at all, and yours
  only travel as salted hashes.
- Nothing goes to a Juno server. There is no Juno server. Messages travel inside iMessage.

## Limitations (please read)

Salted hashing is **not** cryptographic private set intersection. The bucket space is small: a
few hundred thousand populated cells times a few hundred months. A determined receiver who
writes some code can hash every plausible bucket with the salt in the message and recover the
sender's full list of buckets. Hashing stops casual reading and cross-conversation linking, not a
motivated attacker.

What we do about it today:

- **Per-conversation salt.** Digests from one chat are useless in another, and no precomputed
  table works across invites.
- **A cap.** An invite holds at most the 200 newest buckets (older ones are dropped) and 64
  countries, so it never exposes a whole lifetime of travel. The URL stays under 4 KB.
- **Coarse buckets.** City and month, never street and hour.
- **Intersection only in the UI.** The app only ever renders what matched.

## The upgrade: real PSI (implemented, behind a flag)

JunoCore also ships an **ECDH-based private set intersection** mode (`PSI`, enabled with the
`-psi` launch argument or `JUNO_PSI=1`). It uses only Apple's CryptoKit on P-256:

1. **Sender** hashes each element to a curve point `H(x)` and sends `a·H(x)` for a secret scalar
   `a` that never leaves the phone.
2. **Receiver** sends back `b·a·H(x)` (same order) and `b·H(y)` for its own elements, with its
   own secret `b`.
3. **Sender** computes `a·b·H(y)`, finds the equal values, and replies with which of the
   receiver's elements matched.

Because neither side knows the other's scalar, neither can test guesses offline. The brute-force
attack above stops working: to test a guess you need the other phone to take part. Each turn is
one in-place update of the same iMessage bubble, which is the MSSession turn-taking Juno already
uses. Messages stay under 4 KB with up to 40 buckets and 16 countries per side.

Honest caveats for PSI mode: it takes three turns (the sender's phone must see the reply before
the receiver's reveal), both sides learn each other's set sizes, a malicious receiver can still
probe up to 56 guesses per exchange, and it assumes both apps follow the protocol (semi-honest).
Hashing to the curve uses simple try-and-increment rather than the RFC 9380 standard, which is
fine for this prototype but would change for production.
