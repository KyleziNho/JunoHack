# Filming the iMessage demo (one laptop, both sides)

The hero shot: a sealed clay envelope wobbles in a chat, the friend taps it, the bubble updates in
place, they rub off a lilac clay layer and a tiny spinning clay globe with "7 crossings" appears.
Everything below runs on one Mac with Xcode 26 and the iOS 26 simulator.

## How the two sides work

Xcode's Messages simulator has one conversation you can view as either person: **Kate Bell** and
**John Appleseed** (the switch is at the top of the conversation). Both sides run in the same
extension process with the same App Group, so the extension picks the demo person by role:

- whoever **composes** the sealed bubble is the sender ("You", home GB)
- whoever **opens** it is the receiver ("Maya", home PT)

No launch arguments are needed. To force a side, enable `-demoSeed sender` or `-demoSeed receiver`
in the JunoMessages scheme (Edit Scheme, Run, Arguments), or long-press the envelope in the compact
view for the hidden controls (Auto / You / Maya / Photos, PSI mode, Reset bubbles, Bubble harness).

The demo pair always gives the same result: 7 crossings (New York Dec 2018, Lisbon Aug 2019, London
Feb 2020, Paris Sep 2021, Barcelona Jul 2022, Tokyo Apr 2023, Bali Jan 2024) and 8 shared countries.

## Setup (once)

1. `xcodegen generate` in the repo root, open `Juno.xcodeproj`.
2. Pick the **JunoMessages** scheme and an iPhone 17 Pro iOS 26 simulator.
3. Run. Xcode asks which app to run: choose **Messages**.
4. In the simulator, open the conversation. Tap the App Store/apps button by the text field and pick
   **Juno**. If Juno isn't there, tap "More" and add it.
5. Long-press the envelope in the compact view, tap **Reset bubbles**, then long-press again to hide
   the controls. Delete any earlier test bubbles from the conversation (long-press, More, Delete).
6. Simulator: Device menu, uncheck "Show Device Bezels" is optional. Settings, Accessibility,
   Motion: make sure **Reduce Motion is off** (otherwise there's no wobble and scratching becomes a
   tap-to-reveal fade).

## The take

Record with `xcrun simctl io booted recordVideo --codec h264 juno-imessage.mov` (Ctrl-C to stop), or
QuickTime screen recording of the Simulator window for the close-up crop.

1. **As Kate Bell (sender).** Open Juno from the app drawer. Compact view: envelope and "send a
   sealed bubble". Tap it. The sealed bubble drops into the text field; tap send. The bubble wobbles
   in the transcript and reads "waiting for maya".
2. **Switch to John Appleseed (receiver).** The same bubble reads "tap to open", wobbling every
   couple of seconds. Hold for two wobbles.
3. **Tap the envelope.** Maya's side is computed on this device (`Overlap.compute` against her
   cache) and the session's bubble is replaced in place by the reveal message (no stacking: older
   messages in the session collapse to a summary line). The new bubble arrives covered in lilac clay
   with one embossed word, "scratch".
4. **The scratch close-up.** Rub with the mouse (or a finger on a device) in slow strokes first,
   then faster. On a device you feel soft grains when slow and crisp rigid ticks when scrubbing fresh
   clay. Past about 60% cleared it finishes itself: success haptic, a small pop of shared-country
   flags, and the spinning clay globe with "7 crossings".
5. **Tap the revealed bubble** to expand: one big full-bleed clay stamp per crossing, swipe through.
   Each has a handwritten caption ("lisbon, aug 2019. same street, 2 hours apart"), one green glass
   pill and one quiet line to ask about it. Tap the line and it lands in the message field.
6. **Switch back to Kate Bell.** Her bubble is the reveal too, also under clay, so she gets her own
   scratch.

### Close-up tips

- For the scratch shot, zoom the Simulator window (Window, Physical Size, or Cmd-1/2/3) and crop
  to the bubble in the edit. Start your first stroke from the top-left corner so the globe shows
  through early.
- If you want the scratch bigger than transcript size, tap the scratch bubble instead of rubbing:
  the expanded view shows the same scratch card at 330 x 390.
- To retake: Reset bubbles from the hidden controls and send a new sealed bubble. Scratch state is
  stored per invite and per side, so an old bubble stays revealed.

## If the Messages flow won't cooperate

Long-press the envelope, tap **Bubble harness**: all bubble states side by side at transcript size
(the scratch one is live, Reset re-covers it), plus the full reveal.

## Privacy, honestly

The sealed bubble's URL carries only salted HMAC-SHA256 digests of coarse place-and-month buckets
(about city level, one month) plus the salt. The receiver hashes their own buckets with the same
salt; only the intersection is ever shown. Coarse buckets are a small space, so this deters casual
reading but is not cryptographic private set intersection: someone with the URL could hash every
city-month and test. The opt-in `-psi` mode (or the hidden toggle) runs real ECDH-PSI over three
turns: sealed bubble, "waiting for sam to unlock" while the sender's phone finishes the maths, then
both scratch. "2 hours apart" style timing exists only in the demo data; real data says "both here
in Aug 2019".
