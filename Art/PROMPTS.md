# Juno art prompts

Model: `gemini-3-pro-image` via `generativelanguage.googleapis.com/v1beta/models/gemini-3-pro-image:generateContent`, `responseModalities: [IMAGE]`, `imageConfig: {aspectRatio, imageSize: "1K"}`.

Post-processing: crossing photos saved as 1024px JPEG q84; avatars resized to 512 with a circle-masked PNG; props and envelopes cut out with Apple Vision `VNGenerateForegroundInstanceMaskRequest`, cropped, padded square, 720px; textures made seamless with a half-offset crossfade; PNGs compressed with pngquant (not the app icons).

Style references: crossing photos used `prop_camera` and `envelope_sealed` as material/colour references; the other avatars used `avatar_maya` as a reference image; pin, camera, sealed envelope and the iMessage icon used `prop_plane`; the tilted envelope used `envelope_sealed`.

## Crossing photos (claymation dioramas, current)

The photoreal first versions (Kodak Portra film prompt) are archived in Art/raw/photoreal/ and are no longer used.

### crossing_lisbon
Aspect 1:1, reference: prop_camera, envelope_sealed

```
Use the attached images ONLY as a material and colour reference: the same soft matte plasticine clay, same pastel palette, same handmade feel. Do not include those objects. A handmade claymation miniature diorama, everything sculpted from soft matte plasticine modelling clay with visible thumbprints and tool marks, chunky rounded simplified shapes, cute and cosy. Palette: pastel sage green (#9FD9A8), sky blue (#8CC6FF), cream white, with warm accents of tangerine (#FF7A45) and soft butter yellow. Shot like a warm holiday snapshot taken inside this clay world: tilt-shift miniature look with shallow depth of field, soft warm golden light, gentle shadows. Tiny clay figures are allowed only seen from behind, no faces. Absolutely no text, letters, numbers or signs with writing anywhere. No border, no frame, full-bleed square image. Scene: a steep cobbled clay street in Lisbon with a yellow vintage tram climbing it, pastel houses covered in little blue and white clay tiles, tiny laundry hanging from empty balconies, nobody on the balconies, only one tiny figure on the pavement seen from behind walking away up the hill, late afternoon sun.
```

### crossing_lisbon_friend
Aspect 1:1, reference: prop_camera, envelope_sealed

```
Use the attached images ONLY as a material and colour reference: the same soft matte plasticine clay, same pastel palette, same handmade feel. Do not include those objects. A handmade claymation miniature diorama, everything sculpted from soft matte plasticine modelling clay with visible thumbprints and tool marks, chunky rounded simplified shapes, cute and cosy. Palette: pastel sage green (#9FD9A8), sky blue (#8CC6FF), cream white, with warm accents of tangerine (#FF7A45) and soft butter yellow. Shot like a warm holiday snapshot taken inside this clay world: tilt-shift miniature look with shallow depth of field, soft warm golden light, gentle shadows. Tiny clay figures are allowed only seen from behind, no faces. Absolutely no text, letters, numbers or signs with writing anywhere. No border, no frame, full-bleed square image. Scene: a Lisbon viewpoint looking over a jumble of tiny terracotta clay rooftops and white houses down to a blue clay river, a church dome, a pink bougainvillea branch on the stone parapet in front, a tiny yellow tram far below.
```

### crossing_paris
Aspect 1:1, reference: prop_camera, envelope_sealed

```
Use the attached images ONLY as a material and colour reference: the same soft matte plasticine clay, same pastel palette, same handmade feel. Do not include those objects. A handmade claymation miniature diorama, everything sculpted from soft matte plasticine modelling clay with visible thumbprints and tool marks, chunky rounded simplified shapes, cute and cosy. Palette: pastel sage green (#9FD9A8), sky blue (#8CC6FF), cream white, with warm accents of tangerine (#FF7A45) and soft butter yellow. Shot like a warm holiday snapshot taken inside this clay world: tilt-shift miniature look with shallow depth of field, soft warm golden light, gentle shadows. Tiny clay figures are allowed only seen from behind, no faces. Absolutely no text, letters, numbers or signs with writing anywhere. No border, no frame, full-bleed square image. Scene: a Paris cafe terrace in clay: little round tables and woven chairs, a tiny coffee cup and croissant on the nearest table, cream stone buildings with black balconies, the Eiffel Tower in the distance, a few golden autumn leaves, the cafe empty except for one tiny figure seen from behind walking away towards the tower.
```

### crossing_paris_friend
Aspect 1:1, reference: prop_camera, envelope_sealed

```
Use the attached images ONLY as a material and colour reference: the same soft matte plasticine clay, same pastel palette, same handmade feel. Do not include those objects. A handmade claymation miniature diorama, everything sculpted from soft matte plasticine modelling clay with visible thumbprints and tool marks, chunky rounded simplified shapes, cute and cosy. Palette: pastel sage green (#9FD9A8), sky blue (#8CC6FF), cream white, with warm accents of tangerine (#FF7A45) and soft butter yellow. Shot like a warm holiday snapshot taken inside this clay world: tilt-shift miniature look with shallow depth of field, soft warm golden light, gentle shadows. Tiny clay figures are allowed only seen from behind, no faces. Absolutely no text, letters, numbers or signs with writing anywhere. No border, no frame, full-bleed square image. Scene: the Seine quayside in Paris in clay at golden hour: dark green book-stall boxes along a stone wall, the arches of an old stone bridge over sky-blue water, plane trees, a tiny figure seen from behind leaning on the wall.
```

### crossing_tokyo
Aspect 1:1, reference: prop_camera, envelope_sealed

```
Use the attached images ONLY as a material and colour reference: the same soft matte plasticine clay, same pastel palette, same handmade feel. Do not include those objects. A handmade claymation miniature diorama, everything sculpted from soft matte plasticine modelling clay with visible thumbprints and tool marks, chunky rounded simplified shapes, cute and cosy. Palette: pastel sage green (#9FD9A8), sky blue (#8CC6FF), cream white, with warm accents of tangerine (#FF7A45) and soft butter yellow. Shot like a warm holiday snapshot taken inside this clay world: tilt-shift miniature look with shallow depth of field, soft warm golden light, gentle shadows. Tiny clay figures are allowed only seen from behind, no faces. Absolutely no text, letters, numbers or signs with writing anywhere. No border, no frame, full-bleed square image. Scene: a narrow Tokyo lantern alley at dusk in clay: glowing round red and white paper lanterns, tiny izakaya fronts with plain fabric curtains, a puff of clay steam from a grill, overhead wires, a tiny figure seen from behind walking away, warm glowing light against a dusky blue sky.
```

### crossing_tokyo_friend
Aspect 1:1, reference: prop_camera, envelope_sealed

```
Use the attached images ONLY as a material and colour reference: the same soft matte plasticine clay, same pastel palette, same handmade feel. Do not include those objects. A handmade claymation miniature diorama, everything sculpted from soft matte plasticine modelling clay with visible thumbprints and tool marks, chunky rounded simplified shapes, cute and cosy. Palette: pastel sage green (#9FD9A8), sky blue (#8CC6FF), cream white, with warm accents of tangerine (#FF7A45) and soft butter yellow. Shot like a warm holiday snapshot taken inside this clay world: tilt-shift miniature look with shallow depth of field, soft warm golden light, gentle shadows. Tiny clay figures are allowed only seen from behind, no faces. Absolutely no text, letters, numbers or signs with writing anywhere. No border, no frame, full-bleed square image. Scene: a high view down onto a big Tokyo scramble crossing in clay at blue hour: white zebra stripes, dozens of tiny figures with little round umbrellas, tiny clay cars with glowing lights, tall rounded buildings with glowing blank screens and windows.
```

### crossing_newyork
Aspect 1:1, reference: prop_camera, envelope_sealed

```
Use the attached images ONLY as a material and colour reference: the same soft matte plasticine clay, same pastel palette, same handmade feel. Do not include those objects. A handmade claymation miniature diorama, everything sculpted from soft matte plasticine modelling clay with visible thumbprints and tool marks, chunky rounded simplified shapes, cute and cosy. Palette: pastel sage green (#9FD9A8), sky blue (#8CC6FF), cream white, with warm accents of tangerine (#FF7A45) and soft butter yellow. Shot like a warm holiday snapshot taken inside this clay world: tilt-shift miniature look with shallow depth of field, soft warm golden light, gentle shadows. Tiny clay figures are allowed only seen from behind, no faces. Absolutely no text, letters, numbers or signs with writing anywhere. No border, no frame, full-bleed square image. Scene: a leafy West Village street in New York in clay in autumn: red-brick brownstones with stoops and black zig-zag fire escapes, orange and gold round trees, a yellow taxi cab, a tiny figure seen from behind holding a coffee cup.
```

### crossing_barcelona
Aspect 1:1, reference: prop_camera, envelope_sealed

```
Use the attached images ONLY as a material and colour reference: the same soft matte plasticine clay, same pastel palette, same handmade feel. Do not include those objects. A handmade claymation miniature diorama, everything sculpted from soft matte plasticine modelling clay with visible thumbprints and tool marks, chunky rounded simplified shapes, cute and cosy. Palette: pastel sage green (#9FD9A8), sky blue (#8CC6FF), cream white, with warm accents of tangerine (#FF7A45) and soft butter yellow. Shot like a warm holiday snapshot taken inside this clay world: tilt-shift miniature look with shallow depth of field, soft warm golden light, gentle shadows. Tiny clay figures are allowed only seen from behind, no faces. Absolutely no text, letters, numbers or signs with writing anywhere. No border, no frame, full-bleed square image. Scene: Park Guell in Barcelona in clay: the curving bench covered in colourful little broken-tile mosaic pieces in the foreground, round palm trees, the city below and the tall spires of the Sagrada Familia in the distance, a sky-blue sea, bright sunshine, the bench empty, only two tiny figures far away seen from behind looking at the view.
```

### crossing_london
Aspect 1:1, reference: prop_camera, envelope_sealed

```
Use the attached images ONLY as a material and colour reference: the same soft matte plasticine clay, same pastel palette, same handmade feel. Do not include those objects. A handmade claymation miniature diorama, everything sculpted from soft matte plasticine modelling clay with visible thumbprints and tool marks, chunky rounded simplified shapes, cute and cosy. Palette: pastel sage green (#9FD9A8), sky blue (#8CC6FF), cream white, with warm accents of tangerine (#FF7A45) and soft butter yellow. Shot like a warm holiday snapshot taken inside this clay world: tilt-shift miniature look with shallow depth of field, soft warm golden light, gentle shadows. Tiny clay figures are allowed only seen from behind, no faces. Absolutely no text, letters, numbers or signs with writing anywhere. No border, no frame, full-bleed square image. Scene: Westminster Bridge in London in clay after rain: a red double-decker bus, a black cab, the tall clock tower with a plain clock face behind, shiny wet road reflecting warm golden light, a tiny figure with an umbrella seen from behind.
```

### crossing_bali
Aspect 1:1, reference: prop_camera, envelope_sealed

```
Use the attached images ONLY as a material and colour reference: the same soft matte plasticine clay, same pastel palette, same handmade feel. Do not include those objects. A handmade claymation miniature diorama, everything sculpted from soft matte plasticine modelling clay with visible thumbprints and tool marks, chunky rounded simplified shapes, cute and cosy. Palette: pastel sage green (#9FD9A8), sky blue (#8CC6FF), cream white, with warm accents of tangerine (#FF7A45) and soft butter yellow. Shot like a warm holiday snapshot taken inside this clay world: tilt-shift miniature look with shallow depth of field, soft warm golden light, gentle shadows. Tiny clay figures are allowed only seen from behind, no faces. Absolutely no text, letters, numbers or signs with writing anywhere. No border, no frame, full-bleed square image. Scene: lush green Bali rice terraces in clay in early morning: curving stepped paddies of sage-green clay with tiny shiny water, tall round coconut palms, soft mist, a tiny farmer in a conical hat far away.
```

### crossing_bali_friend
Aspect 1:1, reference: prop_camera, envelope_sealed

```
Use the attached images ONLY as a material and colour reference: the same soft matte plasticine clay, same pastel palette, same handmade feel. Do not include those objects. A handmade claymation miniature diorama, everything sculpted from soft matte plasticine modelling clay with visible thumbprints and tool marks, chunky rounded simplified shapes, cute and cosy. Palette: pastel sage green (#9FD9A8), sky blue (#8CC6FF), cream white, with warm accents of tangerine (#FF7A45) and soft butter yellow. Shot like a warm holiday snapshot taken inside this clay world: tilt-shift miniature look with shallow depth of field, soft warm golden light, gentle shadows. Tiny clay figures are allowed only seen from behind, no faces. Absolutely no text, letters, numbers or signs with writing anywhere. No border, no frame, full-bleed square image. Scene: a Bali beach at sunset in clay: a rope swing hanging from a leaning palm tree, calm turquoise water, a little wooden outrigger boat on the sand, a warm peach and tangerine sky, tiny footprints in the sand.
```

## Avatars (unused)

Friends now use the OnlyBills faces in `faces/`. The prompts below made the unused `avatars/` files.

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
