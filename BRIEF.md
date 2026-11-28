# Juno: product + design brief (v0, UX/UI prototype)

Juno shows you every place you and a friend have crossed paths, often before you even knew each
other. Real detection (photo metadata matching) is NOT built yet. This phase is UX/UI only, driven
by believable mock data, so we can record a viral 15 second screen clip.

## References (from the user)
1. **Clay globe**: github.com/haplollc/ClayGlobe (SwiftUI, claymorphic, waving flags, night sky,
   clouds, little plane). Use it as an SPM dependency. Crossings show on it.
2. **Stamp photos**: "Your Museum" calendar. Photos are cut into funky postage-stamp shapes
   (perforated, scalloped, starburst edges), slightly rotated, with tiny handwritten captions
   ("sep 14 night events"). Tapping one lifts it into a big polaroid-like card with a bold coloured
   frame (cobalt blue / orange) and a fat handwritten caption, background blurred.
3. **Liquid Glass status pill**: the Emirates "on time" pill: saturated green glossy capsule,
   inner highlight, soft glow, tiny SF Symbol arrow, rounded bold lowercase label. Use this
   treatment for status pills ("same day", "200m apart", "3 times").
4. **Luminous blue onboarding**: fanned photo cards with date + place overlays, small glass
   circle badges floating around them, thin orbit rings, white glass capsule CTA, small caps
   eyebrow, big bold white headline, airy.

## Design language
Follow /Users/kylezinho/Desktop/Projects/Apps/OnlyBills/SplitSwift-regional/DESIGN.md for UX
principles (Apple first-party feel, glass only on floating chrome, one primary action per
screen, springy motion ≤0.45s, faces not initials, short plain copy, no em dashes, British
English, sentence case, Reduce Motion fallbacks). Juno differs: it is cuter and more playful.
Palette: luminous blue (#78B2FF → #2868E2) for onboarding, deep navy night sky (#0B1036) for the
globe, the green glass pill (#2FD36B-ish) as the "crossed" colour, stamp frame colours cobalt
#3A5BFF, tangerine #FF5A1F, plus warm cream paper for stamp backs. Handwritten captions use a
bundled OFL handwriting font (e.g. "Caveat Brush" or "Gochi Hand" from Google Fonts).

## Apple ecosystem to use (real or mocked convincingly)
iOS 26 Liquid Glass (`.glassEffect`, `GlassEffectContainer`), Contacts (friend picker / faces),
PhotoKit (later: location + date metadata), MapKit (Look Around / place names), SharePlay or
share sheet + ImageRenderer share card, Live Activity / widget later, haptics, SF Symbols
effects, `.matchedGeometryEffect` / zoom navigation transitions.

## The 15 second clip (the app must make this flow look great; build for it)
- 0 to 2s  Onboarding: luminous blue, fanned stamp cards. "You've crossed paths before." CTA "Find my crossings".
- 2 to 4s  Pick a friend: glass contact chips with faces; tap "Maya". Quick "Reading your photos" moment (counter of photos/places ticking up).
- 4 to 10s Night-sky clay globe spins; camera tours to each crossing; for each, a pin/flag drops and a little stamp photo pops beside it; a dotted arc joins your path and theirs. A big counter rolls "You've crossed paths 7 times".
- 10 to 13s Tap a crossing: stamp lifts into a framed card with handwritten caption ("lisbon, aug 2019. same street, 2 hours apart") and green glass pill "200m apart".
- 13 to 15s "Your crossings" stamp calendar / passport page, then share card.
A hidden "demo mode" (launch argument `-demo`) should auto-play this whole sequence hands-free with fixed timings so it can be screen-recorded.

## Mock data
One friend "Maya" (and 3 to 4 others), 7 crossings across e.g. Lisbon, Paris, Tokyo, New York,
Barcelona, London, Bali, each with date, place name, lat/lon, distance apart, time apart, a stamp
image and a caption. Photos must be AI-generated or abstract (no real people's likenesses).

## Locations
- App code: /Users/kylezinho/Desktop/Projects/Apps/Juno (Xcode project `Juno`).
- Generated art: /Users/kylezinho/Desktop/Projects/Apps/Juno/Art (with `manifest.json`).

## Hackathon pivot: the iMessage app "Where have we crossed paths?" 🔒 (headline feature)
Repo: github.com/kylezinho/junohack (this folder, branch main).

Flow:
1. In any chat, tap the Juno iMessage app and send a **sealed bubble** that wobbles gently, like a
   clay envelope with a wax-seal lock.
2. Your friend taps it. Their side is computed **on-device** from their own cache, and the **same
   bubble updates in place** (MSSession) to show a tiny ClayGlobe spinning inside the conversation,
   both people's flags and the shared countries glowing. Use `MSMessageLiveLayout` so it renders
   live in the transcript, not as a static image.
3. **Scratch to reveal**: before the overlap shows, the bubble is covered in a clay/foil layer. Rub
   it with a finger, feel haptic ticks (UIImpactFeedbackGenerator, rate tied to scratch speed),
   and the overlap appears underneath. Reveal fully past ~60% scratched with a success haptic.
   This is the close-up hero shot for the video.
4. Tap again to expand into the full reveal: a timeline of near misses ("you were 2 hours apart
   in Lisbon, Aug 2019") and conversation cards (prompts to talk about it).

Architecture:
- `Packages/JunoCore` (local Swift package, shared by app + extension): coarse buckets
  (place cell ~ city level + year-month), HMAC/SHA256 hashing with a per-conversation salt,
  overlap computation, App Group cache read/write (`group.app.juno.prototype`), PhotoKit scanner
  (main app only) and a seeded mock dataset for demos.
- Main app scans Photos and writes coarse place-and-month buckets to the App Group. The extension
  only reads that cache, so it stays fast.
- The message URL carries only the sender's hashed buckets plus the salt; the receiver hashes
  their own buckets the same way and only the intersection is ever revealed. Be honest in docs:
  coarse buckets are a small space, so hashing deters casual reading but is not cryptographic PSI;
  note a real PSI upgrade path.
- Solo demo: Xcode's Messages simulator conversation lets you switch between sender and receiver
  on one laptop. Add a `-demoSeed sender|receiver` style switch so each side loads a different mock
  person's cache.
