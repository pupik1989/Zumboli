# Art prompts, round 7: Adventures (Quest and Garden Row)

Pictures for the new Adventures area on the home map and its two games ([design](../superpowers/specs/2026-12-15-adventures-quest-garden-row-design.md)).
The game already looks for each picture under its *Save as* name: **as soon as you save a picture there, the game uses it**.
**Status: all 18 are made and in the game (2026-12-15).** Twemoji and drawn shapes stay as fallbacks if a picture is missing.

| Section | What | Count |
|---|---|---|
| 1 | The Adventures castle (home map) | 1 |
| 2 | Garden Row | 7 |
| 3 | Quest: The Lost Friends hiding places | 5 |
| 4 | Quest: stars and treehouse parts | 5 |
| | **Total** | **18** |

Make the fox's three poses after the board and plants; each attaches the story fox so it is the same fox.
The hiding places are painted in **neutral greys on purpose**: the game tints each one red, blue, yellow or green for the colour clues.

## How to make one picture

1. Open ChatGPT (with image generation), **a new chat for each picture**.
2. **Attach** what the line *Attach* says.
3. **Copy the whole grey block** under *Paste this into ChatGPT* and send it.
4. **Check** it: the whole thing is in the picture, with a **real transparent background** (not a drawn checkerboard), and no text.
   If something is wrong, send: *"Try again: no text, the whole thing inside the picture, real transparent background."*
5. **Save** it under the name in *Save as*, inside this project folder (make the folder if it isn't there yet).

## For the developer: where the code looks

- Castle: `scripts/ui/home_map.gd` (`C-72`, else 🏰 on a soft plate).
- Garden Row: `scenes/games/garden_row/garden_view.gd` (`res://assets/art/garden_row/`).
- Quest: `scenes/games/quest/puzzle_view.gd` (`res://assets/art/quest/`; hiding places are tinted in code).

---

## 1. The Adventures castle (home map)

### C-72 · The Adventures castle

- **Attach:** the style sheet (`docs/art/S-01_style_sheet.png`), and the home island `assets/art/menu/C-07b_home_island.png` (so it matches the island)
- **Save as:** `assets/art/menu/C-72_adventures_castle.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; no text, no letters, no numbers; not scary.

A small, friendly toy-like storybook castle for a children's island map: two round towers with pointed blue roofs and little waving flags (one red, one yellow), a cream stone wall, an arched wooden door, a tiny window or two. Cute and inviting, not a fortress; seen from slightly above, as on a map.

Square image, 1024x1024. Only this one castle, whole and centred, filling about 80% of the picture; nothing cut off at the edges. Transparent background with real PNG transparency (not a drawn checkerboard), no shadow, no ground, no frame.
```

---

## 2. Garden Row

### GR-board · The garden bed

- **Attach:** the style sheet (`docs/art/S-01_style_sheet.png`)
- **Save as:** `assets/art/garden_row/GR-board.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; no text, no letters, no numbers; not scary.

Seen straight from above: a square raised garden bed with a low wooden frame, filled with soft dark brown soil, a few tiny leaves and pebbles at the edges. The middle stays calm and even (the game draws a grid of planting spots on it).

Square image, 2048x2048, the bed filling the whole picture edge to edge. No plants in the soil, no characters, no text.
```

### GR-patch · One planting spot

- **Attach:** the style sheet (`docs/art/S-01_style_sheet.png`)
- **Save as:** `assets/art/garden_row/GR-patch.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; no text, no letters, no numbers; not scary.

Seen from above: one small round patch of freshly dug soil with a soft darker rim, ready for a plant.

Square image, 1024x1024. Only this one patch, whole and centred, filling about 80% of the picture; nothing cut off at the edges. Transparent background with real PNG transparency (not a drawn checkerboard), no shadow, no ground, no frame.
```

### GR-flower · The child's sunflower

- **Attach:** the style sheet (`docs/art/S-01_style_sheet.png`)
- **Save as:** `assets/art/garden_row/GR-flower.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; no text, no letters, no numbers; not scary.

Seen from slightly above: one bright, happy sunflower head with a short stem and two leaves, golden petals and a brown middle.

Square image, 1024x1024. Only this one flower, whole and centred, filling about 80% of the picture; nothing cut off at the edges. Transparent background with real PNG transparency (not a drawn checkerboard), no shadow, no ground, no frame.
```

### GR-mushroom · The fox's mushroom

- **Attach:** the style sheet (`docs/art/S-01_style_sheet.png`)
- **Save as:** `assets/art/garden_row/GR-mushroom.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; no text, no letters, no numbers; not scary.

Seen from slightly above: one cute red mushroom with white spots and a short cream stem, with a tiny tuft of grass at its foot.

Square image, 1024x1024. Only this one mushroom, whole and centred, filling about 80% of the picture; nothing cut off at the edges. Transparent background with real PNG transparency (not a drawn checkerboard), no shadow, no ground, no frame.
```

### GR-fox-think · The fox, thinking

- **Attach:** the style sheet (`docs/art/S-01_style_sheet.png`), and the fox `assets/art/stories/friends/SF-C-fox.png` (the same fox)
- **Save as:** `assets/art/garden_row/GR-fox-think.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; no text, no letters, no numbers; not scary.

The same friendly little fox from the attached picture, sitting, one paw on its chin, head tilted, looking thoughtful and playful (it is choosing where to plant). Friendly, never sly.

Square image, 1024x1024. Only this one character, whole and centred, filling about 80% of the picture; nothing cut off at the edges. Transparent background with real PNG transparency (not a drawn checkerboard), no shadow, no ground, no frame.
```

### GR-fox-cheer · The fox, cheering

- **Attach:** the style sheet (`docs/art/S-01_style_sheet.png`), and the fox `assets/art/stories/friends/SF-C-fox.png` (the same fox)
- **Save as:** `assets/art/garden_row/GR-fox-cheer.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; no text, no letters, no numbers; not scary.

The same friendly little fox from the attached picture, jumping a little with both paws up, cheerful and kind (it made a row, but it is happy for everyone).

Square image, 1024x1024. Only this one character, whole and centred, filling about 80% of the picture; nothing cut off at the edges. Transparent background with real PNG transparency (not a drawn checkerboard), no shadow, no ground, no frame.
```

### GR-fox-wave · The fox, waving

- **Attach:** the style sheet (`docs/art/S-01_style_sheet.png`), and the fox `assets/art/stories/friends/SF-C-fox.png` (the same fox)
- **Save as:** `assets/art/garden_row/GR-fox-wave.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; no text, no letters, no numbers; not scary.

The same friendly little fox from the attached picture, standing and waving one paw with a big warm smile (a good game, let's play again).

Square image, 1024x1024. Only this one character, whole and centred, filling about 80% of the picture; nothing cut off at the edges. Transparent background with real PNG transparency (not a drawn checkerboard), no shadow, no ground, no frame.
```

---

## 3. Quest: The Lost Friends hiding places

### Q-H-bush · Hiding place: bush

- **Attach:** the style sheet (`docs/art/S-01_style_sheet.png`)
- **Save as:** `assets/art/quest/Q-H-bush.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; no text, no letters, no numbers; not scary.

A hiding place for a friend in a children's hide-and-seek puzzle: a round leafy bush, big enough for a small animal to hide behind. Painted in soft light greys and warm off-white only, with shading, so the game can tint it any colour (red, blue, yellow, green).

Square image, 1024x1024. Only this one object, whole and centred, filling about 80% of the picture; nothing cut off at the edges. Transparent background with real PNG transparency (not a drawn checkerboard), no shadow, no ground, no frame.
```

### Q-H-rock · Hiding place: rock

- **Attach:** the style sheet (`docs/art/S-01_style_sheet.png`)
- **Save as:** `assets/art/quest/Q-H-rock.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; no text, no letters, no numbers; not scary.

A hiding place for a friend in a children's hide-and-seek puzzle: a smooth round rock, big enough for a small animal to hide behind. Painted in soft light greys and warm off-white only, with shading, so the game can tint it any colour (red, blue, yellow, green).

Square image, 1024x1024. Only this one object, whole and centred, filling about 80% of the picture; nothing cut off at the edges. Transparent background with real PNG transparency (not a drawn checkerboard), no shadow, no ground, no frame.
```

### Q-H-shell · Hiding place: shell

- **Attach:** the style sheet (`docs/art/S-01_style_sheet.png`)
- **Save as:** `assets/art/quest/Q-H-shell.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; no text, no letters, no numbers; not scary.

A hiding place for a friend in a children's hide-and-seek puzzle: a big spiral sea shell lying on its side, big enough for a small animal to hide behind. Painted in soft light greys and warm off-white only, with shading, so the game can tint it any colour (red, blue, yellow, green).

Square image, 1024x1024. Only this one object, whole and centred, filling about 80% of the picture; nothing cut off at the edges. Transparent background with real PNG transparency (not a drawn checkerboard), no shadow, no ground, no frame.
```

### Q-H-log · Hiding place: log

- **Attach:** the style sheet (`docs/art/S-01_style_sheet.png`)
- **Save as:** `assets/art/quest/Q-H-log.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; no text, no letters, no numbers; not scary.

A hiding place for a friend in a children's hide-and-seek puzzle: a short tree stump seen from the side, with a few rings on top, big enough for a small animal to hide behind. Painted in soft light greys and warm off-white only, with shading, so the game can tint it any colour (red, blue, yellow, green).

Square image, 1024x1024. Only this one object, whole and centred, filling about 80% of the picture; nothing cut off at the edges. Transparent background with real PNG transparency (not a drawn checkerboard), no shadow, no ground, no frame.
```

### Q-H-basket · Hiding place: basket

- **Attach:** the style sheet (`docs/art/S-01_style_sheet.png`)
- **Save as:** `assets/art/quest/Q-H-basket.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; no text, no letters, no numbers; not scary.

A hiding place for a friend in a children's hide-and-seek puzzle: a round woven basket, big enough for a small animal to hide behind. Painted in soft light greys and warm off-white only, with shading, so the game can tint it any colour (red, blue, yellow, green).

Square image, 1024x1024. Only this one object, whole and centred, filling about 80% of the picture; nothing cut off at the edges. Transparent background with real PNG transparency (not a drawn checkerboard), no shadow, no ground, no frame.
```

---

## 4. Quest: stars and treehouse parts

### Q-S-dot · A star to tap

- **Attach:** the style sheet (`docs/art/S-01_style_sheet.png`)
- **Save as:** `assets/art/quest/Q-S-dot.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; no text, no letters, no numbers; not scary.

One soft glowing golden star with five rounded points and a gentle glow around it, like a star in a night sky.

Square image, 1024x1024. Only this one star, whole and centred, filling about 80% of the picture; nothing cut off at the edges. Transparent background with real PNG transparency (not a drawn checkerboard), no shadow, no ground, no frame.
```

### Q-B-plank · Treehouse part: plank

- **Attach:** the style sheet (`docs/art/S-01_style_sheet.png`)
- **Save as:** `assets/art/quest/Q-B-plank.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; no text, no letters, no numbers; not scary.

A building part for a children's treehouse puzzle: a long flat wooden plank, lying flat, seen from the front. Simple and clear, so its shape is easy to recognise.

Square image, 1024x1024. Only this one object, whole and centred, filling about 80% of the picture; nothing cut off at the edges. Transparent background with real PNG transparency (not a drawn checkerboard), no shadow, no ground, no frame.
```

### Q-B-post · Treehouse part: post

- **Attach:** the style sheet (`docs/art/S-01_style_sheet.png`)
- **Save as:** `assets/art/quest/Q-B-post.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; no text, no letters, no numbers; not scary.

A building part for a children's treehouse puzzle: a wooden post standing upright, with a gently pointed top. Simple and clear, so its shape is easy to recognise.

Square image, 1024x1024. Only this one object, whole and centred, filling about 80% of the picture; nothing cut off at the edges. Transparent background with real PNG transparency (not a drawn checkerboard), no shadow, no ground, no frame.
```

### Q-B-roof · Treehouse part: roof

- **Attach:** the style sheet (`docs/art/S-01_style_sheet.png`)
- **Save as:** `assets/art/quest/Q-B-roof.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; no text, no letters, no numbers; not scary.

A building part for a children's treehouse puzzle: a little triangle roof of red wooden shingles, seen from the front. Simple and clear, so its shape is easy to recognise.

Square image, 1024x1024. Only this one object, whole and centred, filling about 80% of the picture; nothing cut off at the edges. Transparent background with real PNG transparency (not a drawn checkerboard), no shadow, no ground, no frame.
```

### Q-B-wheel · Treehouse part: wheel

- **Attach:** the style sheet (`docs/art/S-01_style_sheet.png`)
- **Save as:** `assets/art/quest/Q-B-wheel.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; no text, no letters, no numbers; not scary.

A building part for a children's treehouse puzzle: a round wooden wheel with spokes, seen from the front. Simple and clear, so its shape is easy to recognise.

Square image, 1024x1024. Only this one object, whole and centred, filling about 80% of the picture; nothing cut off at the edges. Transparent background with real PNG transparency (not a drawn checkerboard), no shadow, no ground, no frame.
```
