# Handoff (2026-11-28): moved to the M3 Max

Read this first, then `DESIGN.md` (the rules, which override everything) and `BRIEF.md` (background).

## Setup on a new Mac
```
git clone https://github.com/KyleziNho/JunoHack.git Juno && cd Juno
brew install xcodegen && xcodegen
cd Packages/JunoCore && swift test && cd ../..   # 26 tests should pass
```
Needs Xcode 26 with an iOS 26 simulator. Art originals (`Art/raw/`) are not in git. The Gemini key is not in this repo. Ask the user before generating more art.

## What the user wants
Hackathon entry plus a viral 15 s clip. **Design is the feature.** They called the first build "awful, too vibe coded, too much stuff going on". They want:
- full-bleed stamps (the photo fills the stamp, no white edge)
- native Liquid Glass with morphing
- less noise and a focus on the selling points: the clay globe ("cool"), the clay stamps, and the reveal
- everything in clay style; friend faces are the OnlyBills 3D faces

## State of each part
| Part | Path | State |
|---|---|---|
| Art | `Art/` | Done. Clay diorama photos, OnlyBills faces (mapping in `Art/manifest.json`), clay props, envelope, scratch textures, icons. Imported into `Shared/JunoArt.xcassets`. |
| Privacy engine | `Packages/JunoCore` | Done. 26 tests passing; spec in `API.md`. Hash mode (instant reveal) and opt-in ECDH-PSI (`-psi`, 3 turns). `docs/PRIVACY.md` explains it honestly. |
| ClayGlobe | `Packages/ClayGlobe` | Vendored, with an added compact render mode and glowing countries for small embeds. |
| Main app | `Juno/` | **Mid-rewrite, does not build.** The design-reset agent deleted the old cluttered screens (Design/, Features/, parts of App/ and Model/) and was about to rebuild the 4 screens in DESIGN.md. In the old build the globe didn't render (empty star field). Fix that first. |
| iMessage extension | `JunoMessages/` | Sealed bubble, scratch to reveal, live globe reveal and expanded timeline exist (commit 46c74c0). It was being simplified to DESIGN.md rules when stopped (uncommitted edits are in the WIP commit). Filming steps are in `docs/IMESSAGE_DEMO.md`. |

## Next steps
1. Main app: build the 4 screens in DESIGN.md (Hello, Globe home, Crossing, plus the iMessage bubble from the extension). Use native iOS 26 glass only: `.glassEffect`, `GlassEffectContainer` with `glassEffectID` morphing, `.buttonStyle(.glass/.glassProminent)`. Keep the `-demo` launch argument for a hands-free 15 s run.
2. iMessage: give each bubble state one focal point; the expanded view is full-bleed stamps you swipe through.
3. Review screenshots critically after every change (`xcrun simctl io booted screenshot`) and show the user before calling anything done.
4. Run one simulator at a time.
