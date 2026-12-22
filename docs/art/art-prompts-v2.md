# Art prompts, round 2: copy, paste, save

Every picture the game still needs, one block per picture. Round 1 is [art-asset-list.md](art-asset-list.md).

## How to make one picture

1. Open ChatGPT (with image generation).
2. **Attach** what the line *Attach* says. "The style sheet" is `docs/art/S-01_style_sheet.png` (it keeps every picture in the same style).
3. **Copy the whole grey block** under *Paste this into ChatGPT* (in most viewers there is a copy button at its top right) and send it.
4. **Save** the picture under the name in *Save as*, inside this project folder. (The folders `assets/art/app/`, `assets/art/planning/` and `assets/art/patterns/` are new: create them if they are not there yet.)
5. If the picture has text, a fake checkerboard, a white box behind it, or the wrong colour, say: *"Try again: no text, real transparent background, main colour exactly #…"*.

Tell me when a section is done, and I'll put the pictures into the game. Until a picture exists, the game keeps showing what it shows today.

**Priority:** P1 = seen every time you play (do these first), P2 = often, P3 = polish.

**Order:** section 1, then 1b, then 2, then I-01/I-02 and B-01 (section 5), then the rest.

**Animation:** the game animates pictures with code (moving, bobbing, hopping, spinning, fading), so each moving thing only needs to be its own picture: no animation frames are needed. A background is painted without the things that will move, and each of them is made as its own picture.

### What moves where

| Screen | What moves | New pictures needed |
|---|---|---|
| Home map | rocket, train, balloon, music notes, giraffe, car, butterfly, clouds, boat; the tapped area does a big move (rocket blasts off...) | yes: the island without them (section 1) + the moving parts (section 1b) |
| Menus (Who's playing?, family picker, Free play) | drifting clouds and twinkling stars behind; pictures and buttons pop in and bounce when tapped | B-01 without clouds/stars + B-03, B-04 (sections 5, 5b) |
| Adventure path | butterflies flutter, crabs walk, snowflakes fall, the rocket and planet float; plus a bird, leaf, fish and shooting star | only D-90...D-93 (section 5b); the rest already exists |
| Game button pictures | a small bounce when tapped | no |
| Inside the games | only the game pieces, as feedback: hop, wobble, fly into the basket, cards flip, the train drives in. Backgrounds stay still on purpose: these games practise attention and stopping, and anything moving behind would compete with the task | no |
| "You did it!" | confetti, stars bursting | I-09 confetti (section 5) |

---

## 1. Home map: the island (background)

The home screen island. It is only the **background**: everything that moves (rocket, train, balloon, notes, giraffe, car, clouds) is left out here and made as its own picture in section 1b, so the game can animate it. Make C-07b first, then C-07w with C-07b attached.

### C-07b · Home island with six areas (phones and tablets) · P1

- **Attach:** the style sheet
- **Save as:** `assets/art/menu/C-07b_home_island.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A storybook island seen slightly from above, divided by a gentle river and bushes into six areas around a centre: a Space corner (a small observatory, an EMPTY round launch pad with no rocket on it, a patch of starry night sky) top left; a traffic-light town (a friendly traffic light with a smiling face, little houses, a curving road with NO cars on it) top right; a Pattern station (a small station and a curved toy train track with NO train on it) middle left; a Planning hill (a hilltop with a small wooden mooring post and a loose rope, NO balloon, and a small maze hedge garden) middle right; an animal meadow (three wicker baskets and a small empty grassy spot where an animal will stand, NO animals) bottom left; a music garden (a xylophone with two mallets, NO music notes in the air) bottom right. In the exact centre a trail start: a checkered flag and a blank wooden sign. Each area clearly separate, with a calm empty patch of ground in it. Calm open sky across the top 12% of the picture with NO clouds, and a strip of sea at the bottom. No text, nothing written on the sign.

Portrait image, 1440x2560 (9:16). Full picture, opaque background (not transparent).
```

### C-07w · Home island, wide (computers) · P1

- **Attach:** the style sheet AND your C-07b picture
- **Save as:** `assets/art/menu/C-07w_home_island_wide.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

The same island as the attached island picture, with the same six areas, unchanged, and still with no rocket, no train, no balloon, no cars, no animals, no music notes and no clouds. Make the picture wide: the island in the centre takes about the middle 55% of the width and almost the full height. On both sides add calm scenery that frames it: open sea with small waves, a sandy shore with a few palm trees and rocks, and a soft empty sky. Nothing on the sides should look like something to tap (no buildings, no boats, no characters). No text.

Wide image, 2560x1440 (16:9). Full picture, opaque background (not transparent).
```

---

## 1b. Home map: moving parts

Each moving thing on the island, as its own picture. The game places them on the island and animates them (what each one does is in its title). Make these after C-07b and attach it, so they match the island.

### C-60 · Rocket (hovers on its pad, now and then flies up and lands) · P1

- **Attach:** the style sheet AND your C-07b island picture
- **Save as:** `assets/art/menu/C-60_map_rocket.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A friendly rocket standing upright, white and red with a round blue window, no flame. Same painting style, angle (seen slightly from above) and light as the attached island picture; it will be placed on that island, so it must look like part of it.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### C-61 · Rocket flame (flickers under the rocket) · P1

- **Attach:** the style sheet AND your C-07b island picture + your C-60 rocket
- **Save as:** `assets/art/menu/C-61_map_rocket_flame.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A soft cartoon rocket flame pointing down, warm yellow in the middle and orange at the edges, sized to fit under the attached rocket. Same painting style, angle (seen slightly from above) and light as the attached island picture; it will be placed on that island, so it must look like part of it.

Square image, 512x512. One object, centred. Transparent background, PNG, no shadow on the ground, no frame.
```

### C-62 · Train (drives along the track and stops at the station) · P1

- **Attach:** the style sheet AND your C-07b island picture
- **Save as:** `assets/art/menu/C-62_map_train.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A little toy train seen from the side: a friendly steam locomotive with a smiling face facing left, pulling two colourful wagons. Same painting style, angle (seen slightly from above) and light as the attached island picture; it will be placed on that island, so it must look like part of it.

Image 1440x720. Transparent background, PNG, no shadow on the ground, no frame.
```

### C-63 · Steam puff (rises from the train and fades) · P2

- **Attach:** the style sheet AND your C-07b island picture
- **Save as:** `assets/art/menu/C-63_map_steam.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

One soft round white puff of steam. Same painting style, angle (seen slightly from above) and light as the attached island picture; it will be placed on that island, so it must look like part of it.

Square image, 512x512. One object, centred. Transparent background, PNG, no shadow on the ground, no frame.
```

### C-64 · Hot-air balloon (bobs gently on its rope) · P1

- **Attach:** the style sheet AND your C-07b island picture
- **Save as:** `assets/art/menu/C-64_map_balloon.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A hot-air balloon with teal and yellow stripes and a small wicker basket, no rope. Same painting style, angle (seen slightly from above) and light as the attached island picture; it will be placed on that island, so it must look like part of it.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### C-65 · Music note 1 (notes float up from the xylophone and fade) · P1

- **Attach:** the style sheet AND your C-07b island picture
- **Save as:** `assets/art/menu/C-65_map_note_a.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

One single music note (a quaver), soft blue, with a gentle glow. Same painting style, angle (seen slightly from above) and light as the attached island picture; it will be placed on that island, so it must look like part of it.

Square image, 512x512. One object, centred. Transparent background, PNG, no shadow on the ground, no frame.
```

### C-66 · Music note 2 · P2

- **Attach:** the style sheet AND your C-07b island picture + your C-65 note
- **Save as:** `assets/art/menu/C-66_map_note_b.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

One double music note (two joined quavers), soft purple, same style and size as the attached note. Same painting style, angle (seen slightly from above) and light as the attached island picture; it will be placed on that island, so it must look like part of it.

Square image, 512x512. One object, centred. Transparent background, PNG, no shadow on the ground, no frame.
```

### C-67 · Giraffe (bobs its head, now and then peeks into a basket) · P1

- **Attach:** the style sheet AND your C-07b island picture
- **Save as:** `assets/art/menu/C-67_map_giraffe.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A happy giraffe standing, seen from the front at a slight angle, looking friendly. Same painting style, angle (seen slightly from above) and light as the attached island picture; it will be placed on that island, so it must look like part of it.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### C-68 · Toy car (drives along the road in town) · P2

- **Attach:** the style sheet AND your C-07b island picture
- **Save as:** `assets/art/menu/C-68_map_car.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A small round toy car seen from the side, facing right, soft blue with a smiling front. Same painting style, angle (seen slightly from above) and light as the attached island picture; it will be placed on that island, so it must look like part of it.

Square image, 512x512. One object, centred. Transparent background, PNG, no shadow on the ground, no frame.
```

### C-69 · Butterfly (flutters around the meadow) · P3

- **Attach:** the style sheet AND your C-07b island picture
- **Save as:** `assets/art/menu/C-69_map_butterfly.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A small butterfly with pink and yellow wings, wings open, seen from above. Same painting style, angle (seen slightly from above) and light as the attached island picture; it will be placed on that island, so it must look like part of it.

Square image, 512x512. One object, centred. Transparent background, PNG, no shadow on the ground, no frame.
```

### C-70 · Cloud (drifts slowly across the sky) · P2

- **Attach:** the style sheet AND your C-07b island picture
- **Save as:** `assets/art/menu/C-70_map_cloud.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

One soft fluffy white cloud with a gentle shadow underneath. Same painting style, angle (seen slightly from above) and light as the attached island picture; it will be placed on that island, so it must look like part of it.

Image 1024x512. Transparent background, PNG, no shadow on the ground, no frame.
```

### C-71 · Sailboat (rocks on the waves; wide screens) · P3

- **Attach:** the style sheet AND your C-07w wide island picture
- **Save as:** `assets/art/menu/C-71_map_boat.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A small sailboat with a white sail and a red hull, seen from the side. Same painting style, angle and light as the attached island picture; it will float on its sea.

Square image, 512x512. One object, centred. Transparent background, PNG, no shadow on the ground, no frame.
```

---

## 2. Game button pictures

One picture for each game's big button. Attach the style sheet and, if you can, one finished badge (for example `assets/art/menu/C-04_stop_go_light.png`) so they match.

### C-08 · Patterns (family and Pattern Train) · P1

- **Attach:** the style sheet + one finished badge
- **Save as:** `assets/art/menu/C-08_patterns_train.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A friendly little toy steam locomotive with a smiling face pulling one colourful wagon, side view, facing left. It sits on a rounded button coloured #E6618C, so do not use that colour for the main shape.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### C-09 · Planning (family) · P1

- **Attach:** the style sheet + one finished badge
- **Save as:** `assets/art/menu/C-09_planning_compass.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A round wooden compass with a friendly face and a bright needle. It sits on a rounded button coloured #269EA8, so do not use that colour for the main shape.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### C-41 · Odd One Out · P1

- **Attach:** the style sheet + one finished badge
- **Save as:** `assets/art/menu/C-41_odd_one_out.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A magnifying glass with a wooden handle looking at a small golden star. It sits on a rounded button coloured #4C6BE6, so do not use that colour for the main shape.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### C-42 · Spot the Difference · P1

- **Attach:** the style sheet + one finished badge
- **Save as:** `assets/art/menu/C-42_spot_difference.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

Two small framed pictures side by side showing the same flower, but in one of them one petal has a different colour. It sits on a rounded button coloured #338CD9, so do not use that colour for the main shape.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### C-43 · Freeze Animals · P1

- **Attach:** the style sheet + one finished badge
- **Save as:** `assets/art/menu/C-43_freeze_animals.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A sleepy bear cub curled up with its eyes closed and a small soft puff cloud above it. It sits on a rounded button coloured #4C9E4C, so do not use that colour for the main shape.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### C-44 · Opposite Day · P1

- **Attach:** the style sheet + one finished badge
- **Save as:** `assets/art/menu/C-44_opposite_day.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A playful upside-down smiling face on a round yellow ball. It sits on a rounded button coloured #D96159, so do not use that colour for the main shape.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### C-45 · Sound Stop · P1

- **Attach:** the style sheet + one finished badge
- **Save as:** `assets/art/menu/C-45_sound_stop.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A shiny golden hand bell ringing, with soft sound waves. It sits on a rounded button coloured #338C80, so do not use that colour for the main shape.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### C-46 · Hold & Let Go · P1

- **Attach:** the style sheet + one finished badge
- **Save as:** `assets/art/menu/C-46_hold_let_go.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A friendly open child's hand, palm forward, soft skin tone. It sits on a rounded button coloured #38997A, so do not use that colour for the main shape.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### C-47 · Switch Sort · P1

- **Attach:** the style sheet + one finished badge
- **Save as:** `assets/art/menu/C-47_switch_sort.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

Two soft rounded curved arrows chasing each other in a circle, one blue and one yellow. It sits on a rounded button coloured #E07338, so do not use that colour for the main shape.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### C-48 · Sound Memory · P1

- **Attach:** the style sheet + one finished badge
- **Save as:** `assets/art/menu/C-48_sound_memory.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A cute cartoon ear with three small musical notes floating into it. It sits on a rounded button coloured #806BD9, so do not use that colour for the main shape.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### C-49 · Picture Pairs · P1

- **Attach:** the style sheet + one finished badge
- **Save as:** `assets/art/menu/C-49_picture_pairs.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

Two playing cards: one face down with a pattern of small stars on its back, one face up showing a red apple. It sits on a rounded button coloured #8C59E6, so do not use that colour for the main shape.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### C-50 · What's Missing? · P1

- **Attach:** the style sheet + one finished badge
- **Save as:** `assets/art/menu/C-50_whats_missing.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A row of three small cards: a cat, an apple, and an empty dotted outline where the third picture is missing. It sits on a rounded button coloured #9973E0, so do not use that colour for the main shape.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### C-51 · Backwards Memory · P1

- **Attach:** the style sheet + one finished badge
- **Save as:** `assets/art/menu/C-51_backwards_memory.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

Three glossy round buttons in a row (red, yellow, green) with a curved arrow going back from the last one to the first. It sits on a rounded button coloured #BF61D1, so do not use that colour for the main shape.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### C-52 · Growing Pattern · P1

- **Attach:** the style sheet + one finished badge
- **Save as:** `assets/art/menu/C-52_growing_pattern.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A small sprout growing in three steps side by side: a seed, then two leaves, then a little plant. It sits on a rounded button coloured #D16B99, so do not use that colour for the main shape.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### C-53 · Mirror Picture · P1

- **Attach:** the style sheet + one finished badge
- **Save as:** `assets/art/menu/C-53_mirror_picture.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A round hand mirror with a wooden frame, reflecting a small heart. It sits on a rounded button coloured #BF59B2, so do not use that colour for the main shape.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### C-54 · Maze Mouse · P1

- **Attach:** the style sheet + one finished badge
- **Save as:** `assets/art/menu/C-54_maze_mouse.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A cute grey mouse peeking around a hedge corner, with a wedge of cheese nearby. It sits on a rounded button coloured #269EA8, so do not use that colour for the main shape.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### C-55 · Tower Stack · P1

- **Attach:** the style sheet + one finished badge
- **Save as:** `assets/art/menu/C-55_tower_stack.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

Three wooden poles on a wooden base with three coloured balls (red, green, blue) stacked on them. It sits on a rounded button coloured #33809E, so do not use that colour for the main shape.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

---

## 3. Freeze Animals

15 animals, each **awake** and then **asleep**. Do each pair in the same chat: first the awake block, then the asleep block.

### F-30 · Puppy, awake · P1

- **Attach:** the style sheet
- **Save as:** `assets/art/stopgo/F-30_puppy.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

Front-facing head and shoulders of a cute puppy, big friendly open eyes, happy smile, centred. Same framing and size as the other animals in this set.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### F-30s · Puppy, asleep · P1

- **Attach:** nothing new - send this right after the awake one, in the same chat
- **Save as:** `assets/art/stopgo/F-30s_puppy_asleep.png`

**Paste this into ChatGPT:**

```text
Same puppy character, same framing and size as the picture you just made. Only change: eyes gently closed, a peaceful sleeping smile, and a tiny soft puff cloud near the head. Transparent background, PNG.
```

### F-31 · Kitten, awake · P1

- **Attach:** the style sheet + your F-30 puppy (awake) so all animals match
- **Save as:** `assets/art/stopgo/F-31_kitten.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

Front-facing head and shoulders of a cute kitten, big friendly open eyes, happy smile, centred. Same framing and size as the other animals in this set.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### F-31s · Kitten, asleep · P1

- **Attach:** nothing new - send this right after the awake one, in the same chat
- **Save as:** `assets/art/stopgo/F-31s_kitten_asleep.png`

**Paste this into ChatGPT:**

```text
Same kitten character, same framing and size as the picture you just made. Only change: eyes gently closed, a peaceful sleeping smile, and a tiny soft puff cloud near the head. Transparent background, PNG.
```

### F-32 · Bunny, awake · P1

- **Attach:** the style sheet + your F-30 puppy (awake) so all animals match
- **Save as:** `assets/art/stopgo/F-32_bunny.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

Front-facing head and shoulders of a cute bunny, big friendly open eyes, happy smile, centred. Same framing and size as the other animals in this set.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### F-32s · Bunny, asleep · P1

- **Attach:** nothing new - send this right after the awake one, in the same chat
- **Save as:** `assets/art/stopgo/F-32s_bunny_asleep.png`

**Paste this into ChatGPT:**

```text
Same bunny character, same framing and size as the picture you just made. Only change: eyes gently closed, a peaceful sleeping smile, and a tiny soft puff cloud near the head. Transparent background, PNG.
```

### F-33 · Bear cub, awake · P1

- **Attach:** the style sheet + your F-30 puppy (awake) so all animals match
- **Save as:** `assets/art/stopgo/F-33_bear_cub.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

Front-facing head and shoulders of a cute bear cub, big friendly open eyes, happy smile, centred. Same framing and size as the other animals in this set.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### F-33s · Bear cub, asleep · P1

- **Attach:** nothing new - send this right after the awake one, in the same chat
- **Save as:** `assets/art/stopgo/F-33s_bear_cub_asleep.png`

**Paste this into ChatGPT:**

```text
Same bear cub character, same framing and size as the picture you just made. Only change: eyes gently closed, a peaceful sleeping smile, and a tiny soft puff cloud near the head. Transparent background, PNG.
```

### F-34 · Panda cub, awake · P1

- **Attach:** the style sheet + your F-30 puppy (awake) so all animals match
- **Save as:** `assets/art/stopgo/F-34_panda_cub.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

Front-facing head and shoulders of a cute panda cub, big friendly open eyes, happy smile, centred. Same framing and size as the other animals in this set.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### F-34s · Panda cub, asleep · P1

- **Attach:** nothing new - send this right after the awake one, in the same chat
- **Save as:** `assets/art/stopgo/F-34s_panda_cub_asleep.png`

**Paste this into ChatGPT:**

```text
Same panda cub character, same framing and size as the picture you just made. Only change: eyes gently closed, a peaceful sleeping smile, and a tiny soft puff cloud near the head. Transparent background, PNG.
```

### F-35 · Koala, awake · P2

- **Attach:** the style sheet + your F-30 puppy (awake) so all animals match
- **Save as:** `assets/art/stopgo/F-35_koala.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

Front-facing head and shoulders of a cute koala, big friendly open eyes, happy smile, centred. Same framing and size as the other animals in this set.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### F-35s · Koala, asleep · P2

- **Attach:** nothing new - send this right after the awake one, in the same chat
- **Save as:** `assets/art/stopgo/F-35s_koala_asleep.png`

**Paste this into ChatGPT:**

```text
Same koala character, same framing and size as the picture you just made. Only change: eyes gently closed, a peaceful sleeping smile, and a tiny soft puff cloud near the head. Transparent background, PNG.
```

### F-36 · Fox cub, awake · P2

- **Attach:** the style sheet + your F-30 puppy (awake) so all animals match
- **Save as:** `assets/art/stopgo/F-36_fox_cub.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

Front-facing head and shoulders of a cute fox cub, big friendly open eyes, happy smile, centred. Same framing and size as the other animals in this set.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### F-36s · Fox cub, asleep · P2

- **Attach:** nothing new - send this right after the awake one, in the same chat
- **Save as:** `assets/art/stopgo/F-36s_fox_cub_asleep.png`

**Paste this into ChatGPT:**

```text
Same fox cub character, same framing and size as the picture you just made. Only change: eyes gently closed, a peaceful sleeping smile, and a tiny soft puff cloud near the head. Transparent background, PNG.
```

### F-37 · Lion cub, awake · P2

- **Attach:** the style sheet + your F-30 puppy (awake) so all animals match
- **Save as:** `assets/art/stopgo/F-37_lion_cub.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

Front-facing head and shoulders of a cute lion cub, big friendly open eyes, happy smile, centred. Same framing and size as the other animals in this set.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### F-37s · Lion cub, asleep · P2

- **Attach:** nothing new - send this right after the awake one, in the same chat
- **Save as:** `assets/art/stopgo/F-37s_lion_cub_asleep.png`

**Paste this into ChatGPT:**

```text
Same lion cub character, same framing and size as the picture you just made. Only change: eyes gently closed, a peaceful sleeping smile, and a tiny soft puff cloud near the head. Transparent background, PNG.
```

### F-38 · Tiger cub, awake · P2

- **Attach:** the style sheet + your F-30 puppy (awake) so all animals match
- **Save as:** `assets/art/stopgo/F-38_tiger_cub.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

Front-facing head and shoulders of a cute tiger cub, big friendly open eyes, happy smile, centred. Same framing and size as the other animals in this set.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### F-38s · Tiger cub, asleep · P2

- **Attach:** nothing new - send this right after the awake one, in the same chat
- **Save as:** `assets/art/stopgo/F-38s_tiger_cub_asleep.png`

**Paste this into ChatGPT:**

```text
Same tiger cub character, same framing and size as the picture you just made. Only change: eyes gently closed, a peaceful sleeping smile, and a tiny soft puff cloud near the head. Transparent background, PNG.
```

### F-39 · Monkey, awake · P2

- **Attach:** the style sheet + your F-30 puppy (awake) so all animals match
- **Save as:** `assets/art/stopgo/F-39_monkey.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

Front-facing head and shoulders of a cute monkey, big friendly open eyes, happy smile, centred. Same framing and size as the other animals in this set.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### F-39s · Monkey, asleep · P2

- **Attach:** nothing new - send this right after the awake one, in the same chat
- **Save as:** `assets/art/stopgo/F-39s_monkey_asleep.png`

**Paste this into ChatGPT:**

```text
Same monkey character, same framing and size as the picture you just made. Only change: eyes gently closed, a peaceful sleeping smile, and a tiny soft puff cloud near the head. Transparent background, PNG.
```

### F-40 · Frog, awake · P2

- **Attach:** the style sheet + your F-30 puppy (awake) so all animals match
- **Save as:** `assets/art/stopgo/F-40_frog.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

Front-facing head and shoulders of a cute frog, big friendly open eyes, happy smile, centred. Same framing and size as the other animals in this set.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### F-40s · Frog, asleep · P2

- **Attach:** nothing new - send this right after the awake one, in the same chat
- **Save as:** `assets/art/stopgo/F-40s_frog_asleep.png`

**Paste this into ChatGPT:**

```text
Same frog character, same framing and size as the picture you just made. Only change: eyes gently closed, a peaceful sleeping smile, and a tiny soft puff cloud near the head. Transparent background, PNG.
```

### F-41 · Piglet, awake · P2

- **Attach:** the style sheet + your F-30 puppy (awake) so all animals match
- **Save as:** `assets/art/stopgo/F-41_piglet.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

Front-facing head and shoulders of a cute piglet, big friendly open eyes, happy smile, centred. Same framing and size as the other animals in this set.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### F-41s · Piglet, asleep · P2

- **Attach:** nothing new - send this right after the awake one, in the same chat
- **Save as:** `assets/art/stopgo/F-41s_piglet_asleep.png`

**Paste this into ChatGPT:**

```text
Same piglet character, same framing and size as the picture you just made. Only change: eyes gently closed, a peaceful sleeping smile, and a tiny soft puff cloud near the head. Transparent background, PNG.
```

### F-42 · Calf, awake · P3

- **Attach:** the style sheet + your F-30 puppy (awake) so all animals match
- **Save as:** `assets/art/stopgo/F-42_calf.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

Front-facing head and shoulders of a cute calf, big friendly open eyes, happy smile, centred. Same framing and size as the other animals in this set.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### F-42s · Calf, asleep · P3

- **Attach:** nothing new - send this right after the awake one, in the same chat
- **Save as:** `assets/art/stopgo/F-42s_calf_asleep.png`

**Paste this into ChatGPT:**

```text
Same calf character, same framing and size as the picture you just made. Only change: eyes gently closed, a peaceful sleeping smile, and a tiny soft puff cloud near the head. Transparent background, PNG.
```

### F-43 · Hamster, awake · P3

- **Attach:** the style sheet + your F-30 puppy (awake) so all animals match
- **Save as:** `assets/art/stopgo/F-43_hamster.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

Front-facing head and shoulders of a cute hamster, big friendly open eyes, happy smile, centred. Same framing and size as the other animals in this set.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### F-43s · Hamster, asleep · P3

- **Attach:** nothing new - send this right after the awake one, in the same chat
- **Save as:** `assets/art/stopgo/F-43s_hamster_asleep.png`

**Paste this into ChatGPT:**

```text
Same hamster character, same framing and size as the picture you just made. Only change: eyes gently closed, a peaceful sleeping smile, and a tiny soft puff cloud near the head. Transparent background, PNG.
```

### F-44 · Mouse, awake · P3

- **Attach:** the style sheet + your F-30 puppy (awake) so all animals match
- **Save as:** `assets/art/stopgo/F-44_mouse.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

Front-facing head and shoulders of a cute mouse, big friendly open eyes, happy smile, centred. Same framing and size as the other animals in this set.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### F-44s · Mouse, asleep · P3

- **Attach:** nothing new - send this right after the awake one, in the same chat
- **Save as:** `assets/art/stopgo/F-44s_mouse_asleep.png`

**Paste this into ChatGPT:**

```text
Same mouse character, same framing and size as the picture you just made. Only change: eyes gently closed, a peaceful sleeping smile, and a tiny soft puff cloud near the head. Transparent background, PNG.
```

---

## 4. Pieces inside the other new games

Attach the style sheet to each.

### F-50 · Sound Stop: bell · P1

- **Attach:** the style sheet
- **Save as:** `assets/art/stopgo/F-50_bell.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A shiny golden hand bell with a wooden handle, ringing, with soft sound waves.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### F-51 · Sound Stop: drum · P1

- **Attach:** the style sheet
- **Save as:** `assets/art/stopgo/F-51_drum.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A small round toy drum with red sides, a cream top and a gold rim, with two wooden sticks resting on it.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### F-55 · Opposite Day: silly-day badge · P2

- **Attach:** the style sheet
- **Save as:** `assets/art/stopgo/F-55_silly_day.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A round badge with a playful upside-down smiling sun and small swirls around it.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### L-01 · Hold & Let Go: big button · P1

- **Attach:** the style sheet
- **Save as:** `assets/art/ui/L-01_round_button.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A big glossy round toy button seen from the front, soft teal colour exactly #38997A, a gentle highlight at the top left, a raised rim.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### L-02 · Hold & Let Go: big button, pressed · P1

- **Attach:** nothing new - send right after L-01, in the same chat
- **Save as:** `assets/art/ui/L-02_round_button_pressed.png`

**Paste this into ChatGPT:**

```text
The same button, pushed in: flatter, slightly darker, with a smaller highlight. Same size and framing. Transparent background, PNG.
```

### L-03 · Hold & Let Go: hand · P2

- **Attach:** the style sheet
- **Save as:** `assets/art/ui/L-03_hand.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A friendly open child's hand, palm forward, soft skin tone.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### G-C-panda · Picture card: panda · P2

- **Attach:** the style sheet + one card, e.g. assets/art/sorting/G-C-cat.png
- **Save as:** `assets/art/sorting/G-C-panda.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A panda, in the same framing, scale and angle as the attached card picture.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### G-C-tiger · Picture card: tiger · P2

- **Attach:** the style sheet + one card, e.g. assets/art/sorting/G-C-cat.png
- **Save as:** `assets/art/sorting/G-C-tiger.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A tiger, in the same framing, scale and angle as the attached card picture.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### G-C-mouse · Picture card: mouse · P2

- **Attach:** the style sheet + one card, e.g. assets/art/sorting/G-C-cat.png
- **Save as:** `assets/art/sorting/G-C-mouse.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A mouse, in the same framing, scale and angle as the attached card picture.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### L-10 · Card back (Picture Pairs, What's Missing) · P1

- **Attach:** the style sheet
- **Save as:** `assets/art/ui/L-10_card_back.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

The back of a playing card for children, front view: rounded corners, soft purple colour exactly #8C59E6, a gentle pattern of small cream stars, a thin cream border.

Square image, 1024x1024. Transparent background around the card, PNG.
```

### L-11 · Empty card · P2

- **Attach:** the style sheet
- **Save as:** `assets/art/ui/L-11_empty_card.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A blank cream card with rounded corners and a dashed outline inside, as if a picture is missing from it.

Square image, 1024x1024. Transparent background around the card, PNG.
```

### L-12 · Magnifying glass · P3

- **Attach:** the style sheet
- **Save as:** `assets/art/ui/L-12_magnifier.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A wooden-handled magnifying glass, slightly tilted, with a soft shine on the lens.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### G-60 · Switch Sort: 'same colour' sign · P1

- **Attach:** the style sheet
- **Save as:** `assets/art/sorting/G-60_rule_colour.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A painter's palette with four bright paint blobs: red, blue, yellow and green.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### G-61 · Switch Sort: 'same shape' sign · P1

- **Attach:** the style sheet
- **Save as:** `assets/art/sorting/G-61_rule_shape.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

Three wooden toy shapes in natural wood colour: a circle, a triangle and a square.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### L-20 · Maze Mouse: mouse · P1

- **Attach:** the style sheet
- **Save as:** `assets/art/planning/L-20_mouse.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A cute grey mouse seen from above: round body, pink ears, curly tail, looking up.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### L-21 · Maze Mouse: cheese · P1

- **Attach:** the style sheet
- **Save as:** `assets/art/planning/L-21_cheese.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A wedge of yellow cheese with round holes, seen slightly from above.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### L-22 · Maze Mouse: ground tile · P2

- **Attach:** the style sheet
- **Save as:** `assets/art/planning/L-22_maze_ground.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

Soft green grass seen from straight above, very calm, no objects.

Square image, 1024x1024, opaque (not transparent). It must repeat seamlessly on all four sides.
```

### L-23 · Maze Mouse: hedge wall · P2

- **Attach:** the style sheet
- **Save as:** `assets/art/planning/L-23_hedge.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A short straight piece of neatly trimmed green hedge seen from above, with rounded ends.

Image 1024x256. Transparent background, PNG, no shadow on the ground, no frame.
```

### L-24 · Maze Mouse: paw print · P3

- **Attach:** the style sheet
- **Save as:** `assets/art/planning/L-24_paw.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A small soft golden paw print, seen from above.

Square image, 512x512. One object, centred. Transparent background, PNG, no shadow on the ground, no frame.
```

### L-30 · Tower Stack: base with poles · P1

- **Attach:** the style sheet
- **Save as:** `assets/art/planning/L-30_tower_base.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A wooden base board with three round wooden poles of different heights (tall, middle, short), front view.

Image 1440x1024. Transparent background, PNG, no shadow on the ground, no frame.
```

### L-31 · Tower Stack: red ball · P1

- **Attach:** the style sheet
- **Save as:** `assets/art/planning/L-31_ball_red.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A glossy wooden ball, colour exactly #E05050, soft highlight, front view.

Square image, 512x512. One object, centred. Transparent background, PNG, no shadow on the ground, no frame.
```

### L-32 · Tower Stack: green ball · P1

- **Attach:** the style sheet + your L-31 ball
- **Save as:** `assets/art/planning/L-32_ball_green.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

The same ball as the attached one, only the colour changes to exactly #4DB866.

Square image, 512x512. One object, centred. Transparent background, PNG, no shadow on the ground, no frame.
```

### L-33 · Tower Stack: blue ball · P1

- **Attach:** the style sheet + your L-31 ball
- **Save as:** `assets/art/planning/L-33_ball_blue.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

The same ball as the attached one, only the colour changes to exactly #4080F2.

Square image, 512x512. One object, centred. Transparent background, PNG, no shadow on the ground, no frame.
```

### L-34 · Tower Stack: goal frame · P2

- **Attach:** the style sheet
- **Save as:** `assets/art/planning/L-34_goal_frame.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A small wooden picture frame with an empty cream inside, front view.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### L-40 · Pattern Train: locomotive · P1

- **Attach:** the style sheet
- **Save as:** `assets/art/patterns/L-40_locomotive.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A friendly toy steam locomotive with a smiling face, side view, facing left, red and gold, with a small puff of steam.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### L-41 · Pattern Train: wagon · P1

- **Attach:** the style sheet + your L-40 locomotive
- **Save as:** `assets/art/patterns/L-41_wagon.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A small open toy wagon that matches the attached locomotive, side view, wooden with blue trim, empty, four round wheels.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### L-42 · Pattern Train: rail · P2

- **Attach:** the style sheet
- **Save as:** `assets/art/patterns/L-42_rail.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A straight piece of toy train track, side view, that repeats seamlessly from left to right.

Image 1440x160. Transparent background, PNG, no shadow on the ground, no frame.
```

### L-43 · Growing Pattern: flower pot · P2

- **Attach:** the style sheet
- **Save as:** `assets/art/patterns/L-43_flower_pot.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A small empty terracotta flower pot, front view.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### L-50 · Mirror Picture: mirror strip · P2

- **Attach:** the style sheet
- **Save as:** `assets/art/patterns/L-50_mirror_line.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A tall thin silver mirror strip with a soft shine and a few small sparkles, front view.

Image 256x1440. Transparent background, PNG, no shadow on the ground, no frame.
```

### L-51 · Mirror Picture: filled square · P2

- **Attach:** the style sheet
- **Save as:** `assets/art/patterns/L-51_square_filled.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A soft rounded square tile, glossy, colour exactly #BF59B2, front view.

Square image, 512x512. One object, centred. Transparent background, PNG, no shadow on the ground, no frame.
```

### L-52 · Mirror Picture: empty square · P2

- **Attach:** the style sheet + your L-51 square
- **Save as:** `assets/art/patterns/L-52_square_empty.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

The same rounded square tile as the attached one, but empty: light cream with a faint inner shadow.

Square image, 512x512. One object, centred. Transparent background, PNG, no shadow on the ground, no frame.
```

---

## 5. Still missing from round 1

### A-01 · App icon: star · P1

- **Attach:** the style sheet
- **Save as:** `assets/art/app/A-01_icon_star.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A cheerful golden star with a tiny friendly smile and small sparkles, centred, with a generous empty margin around it (it must fit inside a circle).

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### A-02 · App icon: background · P1

- **Attach:** the style sheet
- **Save as:** `assets/art/app/A-02_icon_background.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A soft pink (#EB5485) to warm coral gradient with a faint storybook paper texture. No objects.

Square image, 1024x1024, opaque.
```

### A-03 · App icon: one-colour version · P2

- **Attach:** your A-01 star
- **Save as:** `assets/art/app/A-03_icon_mono.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

The same star shape as the attached star, as a solid flat white silhouette, no shading, no face details.

Square image, 1024x1024. Transparent background, PNG.
```

### A-05 · Splash (launch screen) · P1

- **Attach:** the style sheet + your A-01 star
- **Save as:** `assets/art/app/A-05_splash.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

The attached star, larger, with a soft warm glow around it.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### B-01 · Menus background (clouds and stars are added by the game, see B-03) · P1

- **Attach:** the style sheet
- **Save as:** `assets/art/backgrounds/B-01_dusk_hills.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A calm dusk sky over soft rolling hills, deep blue (#29365F) at the top fading to darker navy (#171C33) at the bottom. NO clouds and NO stars (the game adds slowly drifting clouds and twinkling stars on top). Very quiet, nothing in the centre.

Portrait image, 1440x2560 (9:16). Full picture, opaque background (not transparent).
```

### I-01 · Demo finger, pointing · P1

- **Attach:** the style sheet
- **Save as:** `assets/art/ui/I-01_finger_point.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A friendly cartoon child's hand with the index finger pointing up-left, soft skin tone, a white cuff.

Square image, 1024x1024. One object, centred, filling about 80% of the picture. Transparent background, PNG, no shadow on the ground, no frame.
```

### I-02 · Demo finger, tapping · P1

- **Attach:** nothing new - send right after I-01, in the same chat
- **Save as:** `assets/art/ui/I-02_finger_tap.png`

**Paste this into ChatGPT:**

```text
The same hand, pressing down, with small tap rings under the fingertip. Same size and framing. Transparent background, PNG.
```

### I-03 · Demo finger, 'no' · P2

- **Attach:** nothing new - send right after I-02, in the same chat
- **Save as:** `assets/art/ui/I-03_finger_no.png`

**Paste this into ChatGPT:**

```text
The same hand with the index finger raised and gentle motion lines, as if gently saying 'no, not this one'. Same size and framing. Transparent background, PNG.
```

### I-08 · Progress bar · P3

- **Attach:** the style sheet
- **Save as:** `assets/art/ui/I-08_progress_bar.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A thin rounded gold (#FABD2E) bar with a soft shine.

Image 1024x64. Transparent background, PNG, no shadow on the ground, no frame.
```

### I-09 · Confetti pieces · P2

- **Attach:** the style sheet
- **Save as:** `assets/art/ui/I-09_confetti.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

Eight separate small confetti pieces spread out with space between them (ribbons, dots and stars) in gold, blue, green, orange and lilac.

Square image, 1024x1024. Transparent background, PNG.
```

### I-10 · 'You did it!' panel · P3

- **Attach:** the style sheet
- **Save as:** `assets/art/ui/I-10_summary_panel.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A soft rounded cream panel with a subtle storybook paper texture, plain edges that can stretch, nothing on it.

Image 1024x768. Transparent background, PNG, no shadow on the ground, no frame.
```

### H-10 · Memory progress dots · P3

- **Attach:** the style sheet
- **Save as:** `assets/art/memory/H-10_dots.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

Three small round dots in a row with space between them: one empty (light grey outline), one gold (#FFD140), one soft blue (#B3CCFF).

Image 1024x384. Transparent background, PNG.
```

### D-81 · Avatar stand on the path · P3

- **Attach:** the style sheet
- **Save as:** `assets/art/path/D-81_token.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A small round soft shadow disc with a gold rim, seen slightly from above (a child's picture stands on it).

Square image, 512x512. One object, centred. Transparent background, PNG, no shadow on the ground, no frame.
```

---

## 5b. Moving extras for the menus and the Adventure path

Small pictures the game moves across the menus and the Adventure path (never inside a game). The path's existing decorations (butterfly, crab, snowflake, penguin, rocket, planet...) are already separate pictures, so they get animated without new art; these are the few extras that are missing.

### B-03 · Menus: cloud (drifts slowly across the dusk sky) · P2

- **Attach:** the style sheet + your B-01 background
- **Save as:** `assets/art/backgrounds/B-03_menu_cloud.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

One soft fluffy dusk cloud, lit softly in pale lilac and blue, matching the attached dusk sky.

Image 1024x512. Transparent background, PNG, no shadow on the ground, no frame.
```

### B-04 · Menus: star (twinkles) · P2

- **Attach:** the style sheet + your B-01 background
- **Save as:** `assets/art/backgrounds/B-04_menu_star.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

One tiny soft four-pointed star with a gentle glow, pale warm yellow.

Square image, 512x512. One object, centred. Transparent background, PNG, no shadow on the ground, no frame.
```

### D-90 · Path, meadow and forest: bird (flies across now and then) · P2

- **Attach:** the style sheet + one path decoration, e.g. assets/art/path/D-54_butterfly.png
- **Save as:** `assets/art/path/D-90_bird.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A small friendly bird flying, wings up, seen from the side, facing right, soft blue and cream, seen slightly from above like the attached decoration.

Square image, 512x512. One object, centred. Transparent background, PNG, no shadow on the ground, no frame.
```

### D-91 · Path, forest: falling leaf (drifts down and spins) · P3

- **Attach:** the style sheet + one path decoration, e.g. assets/art/path/D-54_butterfly.png
- **Save as:** `assets/art/path/D-91_leaf.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

One small autumn leaf, warm orange, with a soft vein pattern.

Square image, 512x512. One object, centred. Transparent background, PNG, no shadow on the ground, no frame.
```

### D-92 · Path, beach: fish (jumps out of the water and back) · P3

- **Attach:** the style sheet + one path decoration, e.g. assets/art/path/D-54_butterfly.png
- **Save as:** `assets/art/path/D-92_fish_jump.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A small friendly orange fish leaping in an arc with a few water drops, seen from the side, facing right.

Square image, 512x512. One object, centred. Transparent background, PNG, no shadow on the ground, no frame.
```

### D-93 · Path, space: shooting star (streaks across) · P3

- **Attach:** the style sheet + one path decoration, e.g. assets/art/path/D-54_butterfly.png
- **Save as:** `assets/art/path/D-93_shooting_star.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

A small shooting star: a bright soft yellow star on the right with a long fading sparkly tail to the left.

Image 1024x256. Transparent background, PNG, no shadow on the ground, no frame.
```

---

## 6. Wide game backgrounds (computers, optional)

**Use [art-prompts-v3-wide.md](art-prompts-v3-wide.md) instead:** its prompts describe each scene in words. The short prompts below only work when the tall picture is attached; without it ChatGPT invents a different scene.

Attach the style sheet AND the portrait picture named in each block.

### E-01w · Space Focus, wide · P3

- **Attach:** the style sheet + assets/art/space/E-01_night_sky.png
- **Save as:** `assets/art/space/E-01w_night_sky_wide.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

The same scene as the attached picture in a wide picture: the centre unchanged, more of the same scenery added on both sides. Keep the middle calm.

Wide image, 2560x1440 (16:9). Full picture, opaque background (not transparent).
```

### F-01w · Stop & Go, wide · P3

- **Attach:** the style sheet + assets/art/stopgo/F-01_evening_park.png
- **Save as:** `assets/art/stopgo/F-01w_evening_park_wide.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

The same scene as the attached picture in a wide picture: the centre unchanged, more of the same scenery added on both sides. Keep the middle calm.

Wide image, 2560x1440 (16:9). Full picture, opaque background (not transparent).
```

### G-01w · Animal Sorting, wide · P3

- **Attach:** the style sheet + assets/art/sorting/G-01_meadow.png
- **Save as:** `assets/art/sorting/G-01w_meadow_wide.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

The same scene as the attached picture in a wide picture: the centre unchanged, more of the same scenery added on both sides. Keep the middle calm.

Wide image, 2560x1440 (16:9). Full picture, opaque background (not transparent).
```

### B-02w · Memory garden, wide · P3

- **Attach:** the style sheet + assets/art/backgrounds/B-02_memory_garden.png
- **Save as:** `assets/art/backgrounds/B-02w_memory_garden_wide.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

The same scene as the attached picture in a wide picture: the centre unchanged, more of the same scenery added on both sides. Keep the middle calm.

Wide image, 2560x1440 (16:9). Full picture, opaque background (not transparent).
```

---

**Total: 115 pictures, 56 of them P1.**

## For the developer: where each group goes in the code

All of these are in the game (December 2026). Each falls back to the old drawing when its picture is missing.

| Group | Code |
|---|---|
| C-07b, C-07w, C-60…C-71 | `scripts/ui/home_map.gd`: `_LAYOUTS` "tall" (C-07b) and "wide" (C-07w, used when the screen is wider than tall), each with its areas and the spots for the moving parts; rocket flight and blast-off, car on the road, train with steam, balloon over the lake, notes, giraffe, butterfly, clouds, boat (wide only); the tapped area plays a bigger animation |
| C-08, C-09, C-41…C-55 | `scripts/core/game_catalog.gd` icons, `scripts/ui/avatar_view.gd` `_ART` |
| F-30…F-55 | `scenes/games/stop_and_go/stop_go_light.gd` (`ANIMALS`, awake and asleep pictures, F-50 bell, F-51 drum, F-55 "opposite" badge) |
| L-01…L-03 | `scenes/games/hold_let_go/hold_let_go.gd` (painted button up/down, hand) |
| G-C cards, L-10, L-11 | `scripts/ui/picture_pool.gd` (painted card for each picture), `scripts/ui/picture_card.gd` (L-10 card back, L-11 empty slot), `whats_missing.gd` |
| L-12 | `scenes/games/spot_difference/spot_difference.gd` (`RingOverlay`): the magnifier hovers over the difference for the hint, and shows a found difference big in its lens |
| G-60, G-61 | `scenes/games/switch_sort/switch_sort.gd` (`RuleCue`) |
| L-20…L-24 | `scenes/games/maze_mouse/maze_mouse.gd` (mouse, cheese, grass, hedges, paw prints) |
| L-30…L-34 | `scenes/games/tower_stack/tower_stack.gd` (board with its pole positions, balls, goal frame) |
| L-40…L-43 | `scenes/games/pattern_train/train_view.gd` (engine, wagons, rail), `growing_pattern.gd` (L-43 pot) |
| L-50…L-52 | `scenes/games/mirror_picture/mirror_picture.gd` (mirror line, tiles) |
| B-03, B-04 | `scripts/ui/soft_backdrop.gd` with `sky_life` on (the menus) |
| D-90…D-93 | `scenes/path/path_pieces.gd` `_draw_visitors()` (bird, leaves, fish, shooting star) |
| A, B, I, H-10, D-81, wide backgrounds | see [art-asset-list.md § After the art](art-asset-list.md#after-the-art) |

The wide game backgrounds **E-01w, F-01w, G-01w, B-02w** (made from [art-prompts-v3-wide.md](art-prompts-v3-wide.md)) are used on screens wider than tall, through `Art.background()`.

Retired (moved to `assets/art/_alternates/`): L-51 (Mirror tints L-52 in each round's colour instead).

The last gaps (round-game backgrounds, 12 picture cards, the "?" card, the break picture) were made from [art-prompts-v4-gaps.md](art-prompts-v4-gaps.md) and are in the game.

Twemoji is still the fallback for every painted picture, so its CC-BY credit in Parents › About stays.
