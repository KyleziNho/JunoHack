# Juno art prompts

Model: `gemini-3-pro-image` via `generativelanguage.googleapis.com/v1beta/models/gemini-3-pro-image:generateContent`, `responseModalities: [IMAGE]`, `imageConfig: {aspectRatio, imageSize: "1K"}`.

Post-processing: photos cropped 3.5% per side (to remove film borders the model adds) and resized to 1024; avatars resized to 512 with a circle-masked PNG; props and envelopes cut out with Apple Vision `VNGenerateForegroundInstanceMaskRequest`, cropped, padded square, 720px; textures made seamless with a half-offset crossfade; PNGs compressed with pngquant (not the app icons).

Style references: the other avatars used `avatar_maya` as a reference image; pin, camera, sealed envelope and the iMessage icon used `prop_plane`; the tilted envelope used `envelope_sealed`.

## crossing_lisbon
Aspect 1:1

```
A candid travel snapshot on 35mm film, Kodak Portra 400 look: warm golden tones, soft natural grain, gentle halation, slightly lifted shadows, a faint vignette, casual imperfect framing like a real holiday photo, not a polished stock image. Few or no people; if any appear they are small distant figures seen from behind, naturally rendered, never with blurred or pixelated faces, no faces visible. No text, no readable signs, no logos, no watermark. Full-bleed image filling the entire frame: no black or white film border, no rounded frame, no frame edges, no sprocket holes. Any signs, destination boards or shop names are blank, blurred or too far away to read. Scene: a yellow vintage tram climbing a steep narrow cobbled street in Alfama, Lisbon, pastel facades with blue and white azulejo tiles, laundry hanging from wrought-iron balconies, late afternoon sun raking across the cobbles.
```

## crossing_lisbon_friend
Aspect 1:1

```
A candid travel snapshot on 35mm film, Kodak Portra 400 look: warm golden tones, soft natural grain, gentle halation, slightly lifted shadows, a faint vignette, casual imperfect framing like a real holiday photo, not a polished stock image. Few or no people; if any appear they are small distant figures seen from behind, naturally rendered, never with blurred or pixelated faces, no faces visible. No text, no readable signs, no logos, no watermark. Full-bleed image filling the entire frame: no black or white film border, no rounded frame, no frame edges, no sprocket holes. Any signs, destination boards or shop names are blank, blurred or too far away to read. Scene: looking out from a Lisbon miradouro viewpoint over a jumble of terracotta rooftops and white houses down to the wide Tagus river, a church dome, a bougainvillea branch and the stone parapet of the viewpoint in the foreground, a tiny yellow tram far below, no people in the foreground, warm late afternoon haze.
```

## crossing_paris
Aspect 1:1

```
A candid travel snapshot on 35mm film, Kodak Portra 400 look: warm golden tones, soft natural grain, gentle halation, slightly lifted shadows, a faint vignette, casual imperfect framing like a real holiday photo, not a polished stock image. Few or no people; if any appear they are small distant figures seen from behind, naturally rendered, never with blurred or pixelated faces, no faces visible. No text, no readable signs, no logos, no watermark. Full-bleed image filling the entire frame: no black or white film border, no rounded frame, no frame edges, no sprocket holes. Any signs, destination boards or shop names are blank, blurred or too far away to read. Scene: a Parisian cafe terrace on a Haussmann street corner, woven rattan chairs and small round marble tables, a cafe creme and a croissant on the nearest table, cream stone buildings with black iron balconies, the Eiffel Tower small and soft in the distance, autumn morning light and a few golden leaves.
```

## crossing_paris_friend
Aspect 1:1

```
A candid travel snapshot on 35mm film, Kodak Portra 400 look: warm golden tones, soft natural grain, gentle halation, slightly lifted shadows, a faint vignette, casual imperfect framing like a real holiday photo, not a polished stock image. Few or no people; if any appear they are small distant figures seen from behind, naturally rendered, never with blurred or pixelated faces, no faces visible. No text, no readable signs, no logos, no watermark. Full-bleed image filling the entire frame: no black or white film border, no rounded frame, no frame edges, no sprocket holes. Any signs, destination boards or shop names are blank, blurred or too far away to read. Scene: the Seine quayside in Paris at golden hour, dark green bouquiniste book stalls along the stone parapet, the arches of an old stone bridge, plane trees, a person seen from behind leaning on the wall far away.
```

## crossing_tokyo
Aspect 1:1

```
A candid travel snapshot on 35mm film, Kodak Portra 400 look: warm golden tones, soft natural grain, gentle halation, slightly lifted shadows, a faint vignette, casual imperfect framing like a real holiday photo, not a polished stock image. Few or no people; if any appear they are small distant figures seen from behind, naturally rendered, never with blurred or pixelated faces, no faces visible. No text, no readable signs, no logos, no watermark. Full-bleed image filling the entire frame: no black or white film border, no rounded frame, no frame edges, no sprocket holes. Any signs, destination boards or shop names are blank, blurred or too far away to read. Scene: a narrow Tokyo yokocho alley at dusk, glowing red and white paper lanterns, tiny izakaya fronts with noren curtains, steam rising from a grill, tangled overhead wires, a lone figure seen from behind walking away, wet ground reflecting the warm lights.
```

## crossing_tokyo_friend
Aspect 1:1

```
A candid travel snapshot on 35mm film, Kodak Portra 400 look: warm golden tones, soft natural grain, gentle halation, slightly lifted shadows, a faint vignette, casual imperfect framing like a real holiday photo, not a polished stock image. Few or no people; if any appear they are small distant figures seen from behind, naturally rendered, never with blurred or pixelated faces, no faces visible. No text, no readable signs, no logos, no watermark. Full-bleed image filling the entire frame: no black or white film border, no rounded frame, no frame edges, no sprocket holes. Any signs, destination boards or shop names are blank, blurred or too far away to read. Scene: a high view down onto a huge Tokyo scramble crossing at blue hour, crowds of tiny umbrella-holding pedestrians far below, glowing city lights and long-exposure taillight streaks, tall buildings with soft bokeh lights, gentle rain.
```

## crossing_newyork
Aspect 1:1

```
A candid travel snapshot on 35mm film, Kodak Portra 400 look: warm golden tones, soft natural grain, gentle halation, slightly lifted shadows, a faint vignette, casual imperfect framing like a real holiday photo, not a polished stock image. Few or no people; if any appear they are small distant figures seen from behind, naturally rendered, never with blurred or pixelated faces, no faces visible. No text, no readable signs, no logos, no watermark. Full-bleed image filling the entire frame: no black or white film border, no rounded frame, no frame edges, no sprocket holes. Any signs, destination boards or shop names are blank, blurred or too far away to read. Scene: a leafy West Village street in New York in autumn, red-brick brownstones with stoops and black zig-zag fire escapes, a yellow taxi passing, orange and gold trees, a person seen from behind walking away holding a coffee cup, low warm sun.
```

## crossing_barcelona
Aspect 1:1

```
A candid travel snapshot on 35mm film, Kodak Portra 400 look: warm golden tones, soft natural grain, gentle halation, slightly lifted shadows, a faint vignette, casual imperfect framing like a real holiday photo, not a polished stock image. Few or no people; if any appear they are small distant figures seen from behind, naturally rendered, never with blurred or pixelated faces, no faces visible. No text, no readable signs, no logos, no watermark. Full-bleed image filling the entire frame: no black or white film border, no rounded frame, no frame edges, no sprocket holes. Any signs, destination boards or shop names are blank, blurred or too far away to read. Scene: the curving colourful broken-tile mosaic bench at Park Guell in Barcelona, bright Mediterranean sun, palm trees, nobody sitting on the bench, the city spreading below to a hazy blue sea, the spires of the Sagrada Familia in the distance.
```

## crossing_london
Aspect 1:1

```
A candid travel snapshot on 35mm film, Kodak Portra 400 look: warm golden tones, soft natural grain, gentle halation, slightly lifted shadows, a faint vignette, casual imperfect framing like a real holiday photo, not a polished stock image. Few or no people; if any appear they are small distant figures seen from behind, naturally rendered, never with blurred or pixelated faces, no faces visible. No text, no readable signs, no logos, no watermark. Full-bleed image filling the entire frame: no black or white film border, no rounded frame, no frame edges, no sprocket holes. Any signs, destination boards or shop names are blank, blurred or too far away to read. Scene: a red double-decker bus crossing Westminster Bridge in London, the Elizabeth Tower clock tower behind it, wet pavement after rain reflecting warm golden-hour light, a black cab, a person with an umbrella seen from behind.
```

## crossing_bali
Aspect 1:1

```
A candid travel snapshot on 35mm film, Kodak Portra 400 look: warm golden tones, soft natural grain, gentle halation, slightly lifted shadows, a faint vignette, casual imperfect framing like a real holiday photo, not a polished stock image. Few or no people; if any appear they are small distant figures seen from behind, naturally rendered, never with blurred or pixelated faces, no faces visible. No text, no readable signs, no logos, no watermark. Full-bleed image filling the entire frame: no black or white film border, no rounded frame, no frame edges, no sprocket holes. Any signs, destination boards or shop names are blank, blurred or too far away to read. Scene: lush green Bali rice terraces at Tegallalang in early morning, curving stepped paddies, tall coconut palms, soft mist in the valley, a tiny farmer in a conical hat far away in the fields.
```

## crossing_bali_friend
Aspect 1:1

```
A candid travel snapshot on 35mm film, Kodak Portra 400 look: warm golden tones, soft natural grain, gentle halation, slightly lifted shadows, a faint vignette, casual imperfect framing like a real holiday photo, not a polished stock image. Few or no people; if any appear they are small distant figures seen from behind, naturally rendered, never with blurred or pixelated faces, no faces visible. No text, no readable signs, no logos, no watermark. Full-bleed image filling the entire frame: no black or white film border, no rounded frame, no frame edges, no sprocket holes. Any signs, destination boards or shop names are blank, blurred or too far away to read. Scene: a rope swing hanging from a palm tree over a quiet Bali beach at sunset, calm turquoise water, a wooden outrigger fishing boat pulled up on the sand, warm pink and orange sky, footprints in the sand.
```

## avatar_you
Aspect 1:1, reference: avatar_maya

```
Use the attached image ONLY as a style reference: match its exact 3D rendering style, materials, lighting, framing and scale, but draw a completely different character. A cute 3D cartoon character avatar for a friendly social app, head and shoulders, front-facing with a slight three-quarter turn, centred so it fits inside a circle crop. Stylised animated-film proportions: slightly large head, big warm expressive eyes, small nose, gentle happy smile. Soft matte clay-like materials, smooth skin shading, soft diffused studio lighting from the top left with a subtle rim light. Background: one flat solid pastel colour filling the ENTIRE square edge to edge (full bleed, not a circle, no white anywhere), no gradient, no props. An original character, not resembling any real person. No text, no logos. Character: a young person with short tousled chestnut-brown hair, round tortoiseshell glasses, a cream knit sweater over a white collar; background pastel sky blue (#BFDDFF).
```

## avatar_maya
Aspect 1:1

```
A cute 3D cartoon character avatar for a friendly social app, head and shoulders, front-facing with a slight three-quarter turn, centred so it fits inside a circle crop. Stylised animated-film proportions: slightly large head, big warm expressive eyes, small nose, gentle happy smile. Soft matte clay-like materials, smooth skin shading, soft diffused studio lighting from the top left with a subtle rim light. Background: one flat solid pastel colour filling the ENTIRE square edge to edge (full bleed, not a circle, no white anywhere), no gradient, no props. An original character, not resembling any real person. No text, no logos. Character: a young woman named Maya with voluminous dark curly hair tied in a loose high bun, small gold hoop earrings, light freckles, warm tan skin, a tangerine orange knit sweater; background pastel peach (#FFD3C2).
```

## avatar_leo
Aspect 1:1, reference: avatar_maya

```
Use the attached image ONLY as a style reference: match its exact 3D rendering style, materials, lighting, framing and scale, but draw a completely different character. A cute 3D cartoon character avatar for a friendly social app, head and shoulders, front-facing with a slight three-quarter turn, centred so it fits inside a circle crop. Stylised animated-film proportions: slightly large head, big warm expressive eyes, small nose, gentle happy smile. Soft matte clay-like materials, smooth skin shading, soft diffused studio lighting from the top left with a subtle rim light. Background: one flat solid pastel colour filling the ENTIRE square edge to edge (full bleed, not a circle, no white anywhere), no gradient, no props. An original character, not resembling any real person. No text, no logos. Character: a young man with short black hair and light stubble, warm brown skin, a denim jacket over a white t-shirt; background pastel mint green (#C4EFD3).
```

## avatar_sofia
Aspect 1:1, reference: avatar_maya

```
Use the attached image ONLY as a style reference: match its exact 3D rendering style, materials, lighting, framing and scale, but draw a completely different character. A cute 3D cartoon character avatar for a friendly social app, head and shoulders, front-facing with a slight three-quarter turn, centred so it fits inside a circle crop. Stylised animated-film proportions: slightly large head, big warm expressive eyes, small nose, gentle happy smile. Soft matte clay-like materials, smooth skin shading, soft diffused studio lighting from the top left with a subtle rim light. Background: one flat solid pastel colour filling the ENTIRE square edge to edge (full bleed, not a circle, no white anywhere), no gradient, no props. An original character, not resembling any real person. No text, no logos. Character: a young woman with a sleek blonde bob and a fringe, rosy cheeks, a navy and white striped Breton top; background: the whole square is flat pastel lilac (#DCCCFF) right into all four corners.
```

## avatar_kenji
Aspect 1:1, reference: avatar_maya

```
Use the attached image ONLY as a style reference: match its exact 3D rendering style, materials, lighting, framing and scale, but draw a completely different character. A cute 3D cartoon character avatar for a friendly social app, head and shoulders, front-facing with a slight three-quarter turn, centred so it fits inside a circle crop. Stylised animated-film proportions: slightly large head, big warm expressive eyes, small nose, gentle happy smile. Soft matte clay-like materials, smooth skin shading, soft diffused studio lighting from the top left with a subtle rim light. Background: one flat solid pastel colour filling the ENTIRE square edge to edge (full bleed, not a circle, no white anywhere), no gradient, no props. An original character, not resembling any real person. No text, no logos. Character: a young East Asian man with messy black hair under a sage green bucket hat, a mustard yellow hoodie; background pastel butter yellow (#FFEFB0).
```

## prop_plane
Aspect 1:1

```
A single cute 3D claymation object, handmade from soft matte plasticine modelling clay with subtle fingerprint and tool marks, chunky rounded toy-like forms, in a soft pastel palette of sage green (#9FD9A8), sky blue (#8CC6FF) and cream white with tiny accents of tangerine (#FF7A45). Matching a claymorphic cartoon globe illustration style. Soft diffused studio lighting from the top left, gentle ambient occlusion, a very soft contact shadow beneath. Three-quarter angle, centred with generous empty space around it. Plain seamless very light grey (#EDEDED) background. No text, no logos. Subject: a classic origami paper airplane like a child folds from a sheet of paper, instantly recognisable as a paper plane: pointed nose, two wide flat triangular wings folded out from a central keel, crisp but softly rounded clay folds, seen from slightly above and to the side as if gliding upwards. Top of the wings sky blue, keel and underside cream white, a thin sage green stripe along each wing edge.
```

## prop_pin
Aspect 1:1, reference: prop_plane

```
Use the attached image ONLY as a style reference: match its exact clay material, colours, lighting, background and scale, but make a different object. A single cute 3D claymation object, handmade from soft matte plasticine modelling clay with subtle fingerprint and tool marks, chunky rounded toy-like forms, in a soft pastel palette of sage green (#9FD9A8), sky blue (#8CC6FF) and cream white with tiny accents of tangerine (#FF7A45). Matching a claymorphic cartoon globe illustration style. Soft diffused studio lighting from the top left, gentle ambient occlusion, a very soft contact shadow beneath. Three-quarter angle, centred with generous empty space around it. Plain seamless very light grey (#EDEDED) background. No text, no logos. Subject: a map location pin made of clay, a round tangerine head on a short cream stem, with a small sage green triangular flag on a little pole beside it, planted in a tiny round sky blue clay base.
```

## prop_camera
Aspect 1:1, reference: prop_plane

```
Use the attached image ONLY as a style reference: match its exact clay material, colours, lighting, background and scale, but make a different object. A single cute 3D claymation object, handmade from soft matte plasticine modelling clay with subtle fingerprint and tool marks, chunky rounded toy-like forms, in a soft pastel palette of sage green (#9FD9A8), sky blue (#8CC6FF) and cream white with tiny accents of tangerine (#FF7A45). Matching a claymorphic cartoon globe illustration style. Soft diffused studio lighting from the top left, gentle ambient occlusion, a very soft contact shadow beneath. Three-quarter angle, centred with generous empty space around it. Plain seamless very light grey (#EDEDED) background. No text, no logos. Subject: a little retro compact film camera made of clay, sky blue body with a cream white top panel, a big round lens, a sage green shutter button and a tiny tangerine strap loop.
```

## icon_globe_a
Aspect 1:1

```
App icon artwork for an iOS app, square, filling the entire canvas edge to edge, no rounded corners, no frame, no border, no text or letters. Background: a smooth luminous vertical gradient from bright sky blue #78B2FF at the top to rich cobalt blue #2868E2 at the bottom, with a soft glow behind the subject. Centred, filling about 60% of the canvas: a cute claymorphic globe made of soft matte plasticine clay, pastel sky-blue oceans and soft sage-green continents, a couple of small white clay clouds. Two dotted paths arc over the globe and cross each other in an X: one dotted path in white, one in bright glossy green (#2FD36B), with a small glowing spark where they cross. Bold, simple, readable at small sizes.
```

## icon_globe_b
Aspect 1:1

```
App icon artwork for an iOS app, square, filling the entire canvas edge to edge, no rounded corners, no frame, no border, no text or letters. Background: a smooth luminous vertical gradient from bright sky blue #78B2FF at the top to rich cobalt blue #2868E2 at the bottom, with a soft glow behind the subject. Centred, filling about 62% of the canvas: a chubby claymorphic globe made of soft matte plasticine clay, slightly tilted, pastel sky-blue oceans and soft sage-green continents. Two dotted paths of little round clay beads loop around the globe from opposite sides and cross at the front: one path cream white ending in a tiny clay paper plane, one path bright green (#2FD36B) ending in a tiny tangerine map pin. A small soft green glow where the paths cross. Playful, bold, simple, readable at small sizes.
```

## envelope_sealed
Aspect 1:1, reference: prop_plane

```
Use the attached image ONLY as a style reference: match its exact clay material, colours, lighting, background and scale, but make a different object. A single cute 3D claymation object, handmade from soft matte plasticine modelling clay with subtle fingerprint and tool marks, chunky rounded toy-like forms, in a soft pastel palette of sage green (#9FD9A8), sky blue (#8CC6FF) and cream white with tiny accents of tangerine (#FF7A45). Matching a claymorphic cartoon globe illustration style. Soft diffused studio lighting from the top left, gentle ambient occlusion, a very soft contact shadow beneath. Three-quarter angle, centred with generous empty space around it. Plain seamless very light grey (#EDEDED) background. No text, no logos. Subject: a sealed envelope made of clay, cream white with soft rounded edges and a closed triangular flap outlined in a thin sage green rim, sealed in the centre of the flap by a round tangerine (#FF7A45) wax seal pressed with a small embossed padlock symbol. Straight-on front view, perfectly upright and level, flap side facing the viewer.
```

## envelope_sealed_tilt
Aspect 1:1, reference: envelope_sealed

```
The attached image shows a clay envelope. Re-render exactly the same envelope (same clay, colours, wax-seal padlock, lighting, background and size) but rotated about 8 degrees clockwise and turned very slightly to the right, as if caught mid-wobble. Same plain light grey background, no other changes, no text.
```

## scratch_lilac
Aspect 1:1

```
A square, seamless, tileable flat texture seen straight on, filling the whole frame evenly: a scratch-off covering made of soft matte modelling clay mixed with a faint metallic foil sheen, uniform colour with very fine sparse speckles of white and slightly darker flecks, tiny subtle surface dimples. Perfectly even lighting, no shadows, no vignette, no objects, no edges, no text. Colour: pastel lilac (#CFC2FF).
```

## scratch_mint
Aspect 1:1

```
A square, seamless, tileable flat texture seen straight on, filling the whole frame evenly: a scratch-off covering made of soft matte modelling clay mixed with a faint metallic foil sheen, uniform colour with very fine sparse speckles of white and slightly darker flecks, tiny subtle surface dimples. Perfectly even lighting, no shadows, no vignette, no objects, no edges, no text. Colour: pastel mint green (#BDEFD2).
```

## imessage_icon
Aspect 4:3, reference: prop_plane

```
Use the attached image ONLY as a style reference for the clay material. Icon artwork for an iMessage app, wide landscape canvas filled edge to edge, no rounded corners, no frame, no border, no text or letters. Background: a smooth luminous vertical gradient from bright sky blue #78B2FF at the top to rich cobalt blue #2868E2 at the bottom, with a soft glow behind the subject. Centred, filling about 60% of the height: a cute chubby clay envelope made of soft matte plasticine, cream white with a thin sage green rim, its flap slightly open, and a tiny round claymorphic globe (pastel sky-blue oceans, sage-green continents) peeking out of the top of the envelope. A small round tangerine wax seal with an embossed padlock on the open flap. Bold, simple, readable at small sizes.
```

## paper_cream
Aspect 1:1

```
A flat top-down scan of plain warm cream paper (around #F4ECDA), subtle uncoated paper fibre texture and very faint tiny speckles, perfectly even lighting, uniform colour across the whole square, no folds, no creases, no shadows, no stains, no edges, no text. Suitable as a seamless background texture.
```
