# Juno design rules (reset, 2026-11-28)

Design is the feature. If something isn't one of the three selling points, delete it.

## The three selling points (everything else is noise)
1. **The clay globe** with your shared crossings on it. It is the hero of every screen it is on and fills the screen.
2. **Stamps**: each crossing is a clay-diorama photo cut into a postage-stamp shape.
3. **The reveal**: the iMessage scratch-to-reveal bubble and the stamp lifting into a card.

## Hard rules
- **Stamps are full bleed.** The photo fills the whole stamp. The perforated or scalloped edge *is* the photo's edge (a mask). No white or cream paper border, no inner frame, no drop-in rim. Shadow: one soft contact shadow, nothing else. Slight rotation (±4°) only when several are scattered.
- **Native Liquid Glass only.** Use SwiftUI's iOS 26 APIs: `.glassEffect(.regular.interactive(), in: .capsule)`, `.buttonStyle(.glass)` / `.buttonStyle(.glassProminent)`, `GlassEffectContainer` with `.glassEffectID(_:in:)` so controls **morph** into each other (e.g. the friend capsule expanding into the friend picker, a pill splitting into actions), `.glassEffectUnion`, native toolbars and sheets (they get glass for free). Never fake glass with materials + gradient strokes + inner shadows. Tint glass (`.tint(.green)`) for the "crossed" pill instead of painting a custom capsule.
- **One focal point per screen, one action per screen.** At most one line of headline + one line of support copy. No eyebrows, badges, chips, counters and pills all at once.
- **Fewer components.** No custom share-sheet screen (use `ShareLink` with an `ImageRenderer` image). No scanning screen in the clip. No calendar/passport in the clip. No tap ripples, sparkles, floating particles, decorative orbit rings, glows, or star fields that compete with the globe (the globe's own night sky is enough).
- **Type**: SF Pro Rounded for numbers and headlines, SF Pro for body, the handwritten font only for the caption under a stamp. Max 3 text sizes per screen.
- **Colour**: night navy for globe screens, luminous blue only for the single onboarding screen, green only for "crossed". The clay photos and faces bring the rest of the colour.
- **Motion**: springs, ≤0.45 s, purposeful. Camera moves on the globe are smooth and slow. Morph instead of fade wherever a control becomes another control. Respect Reduce Motion.
- **Copy**: lowercase-friendly, short, warm. No em dashes.

## Screen list (that's all of it)
1. **Hello** (luminous blue): three full-bleed clay stamps fanned, headline "you've crossed paths before.", one `.glassProminent` button "find out with maya" (or "pick a friend"). Nothing else.
2. **Globe** (home, night navy): the clay globe fills the screen. Top: one native glass capsule with both faces ("you + maya"), which morphs into the friend picker on tap. Bottom: the big rounded number "7 crossings". Crossings on the globe as tiny stamps on pins (or as the flag cloth itself, textured with the stamp photo, if ClayGlobe's flag shader allows it). The camera tours to each crossing as it appears.
3. **Crossing** (tap a stamp): the stamp zooms (`matchedTransitionSource` / `.navigationTransition(.zoom)`) into a large full-bleed stamp. Handwritten caption below. One green-tinted native glass pill ("same street, 2 hours apart"). Swipe horizontally between crossings; the globe behind turns to match. Share is one glass icon button.
4. **iMessage bubble**: sealed clay envelope → scratch → tiny globe + count. See BRIEF.md.

Verify with screenshots after every change: if a screen has more than one thing fighting for attention, remove something.
