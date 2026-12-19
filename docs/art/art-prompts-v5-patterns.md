# Art prompts, round 5: Pattern games

**Done (December 2026):** L-44, L-40b and L-41b are made and in the game. The L-40b locomotive came with a drawn checkerboard, which was removed; the original was in `art_temp/` (deleted in December 2026). Keep this file for remaking them.

After play-testing, Growing Pattern changed from towers of coloured blocks to **flower plants that grow**, and the
Pattern Train was laid out again: the whole train now fits on screen, and each wagon carries one big picture card.
The pictures below finish that work. The game already looks for each of them under its *Save as* name: **as soon
as you save a picture there, the game uses it**. Until then it shows what it shows today:
- the Twemoji cherry blossom 🌸 for the flowers;
- the current L-40 locomotive and L-41 wagon for the train.

| Section | What | Where it shows | Count |
|---|---|---|---|
| 1 | Flower head | Growing Pattern (every plant, the cards and the gap) | 1 (P2) |
| 2 | New locomotive and wagon (optional) | Pattern Train | 2 (P3) |

## How to make one picture

1. Open ChatGPT (with image generation), **a new chat for each picture**.
2. **Attach** what the line *Attach* says. "The style sheet" is `docs/art/S-01_style_sheet.png`.
3. **Copy the whole grey block** under *Paste this into ChatGPT* and send it.
4. **Check** it: no text, nothing cut off at the edges, a real transparent background (not a drawn checkerboard).
   If something is wrong, send: *"Try again: no text, the whole object inside the picture, real transparent background."*
5. **Save** it under the name in *Save as*, inside this project folder.

---

## 1. Flower head

### L-44 · Flower head (Growing Pattern) · P2

Each plant shows 1 to 10 of these along a stem the game draws, so the head must read clearly when it is small
(about 50 px). The child counts them, so all heads are the same flower.

- **Attach:** the style sheet and `assets/art/patterns/L-43_flower_pot.png` (for the style and colours)
- **Save as:** `assets/art/patterns/L-44_flower_head.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8), in the same style as the attached flower pot. Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); cheerful palette; simple and readable at small sizes.

One single flower head seen from the front: five round, soft petals in a warm coral-pink (#f08a8a) around a round golden-yellow centre (#f5c542). No stem, no leaves, no face, no other flowers. Clear simple shape that still reads when it is very small.

Square image, 1024x1024. Centred, filling about 85% of the picture. Transparent background, PNG, no shadow, no frame. Nothing cut off at the edges.
```

---

## 2. Pattern Train (optional)

The current train works. Make these only if you want a train that matches the rest of the art better. The
locomotive is at the **left** of the train, so it **faces left**. The wagons carry a picture card that sits
inside them, so a wagon needs **low sides** and an open top.

### L-40b · Locomotive · P3

- **Attach:** the style sheet and `assets/art/patterns/L-40_locomotive.png`
- **Save as:** `assets/art/patterns/L-40b_locomotive.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); cheerful palette; no text, no letters, no numbers.

A small, chunky toy steam locomotive seen exactly from the side, facing LEFT (the front and chimney on the left, the cab on the right). Red body with golden trim, round red wheels, a gentle smiling face on the front, a small puff of white steam from the chimney. Like the attached locomotive, but cleaner and simpler. The whole locomotive, wheels and steam are inside the picture; nothing is cut off.

Square image, 1024x1024. The locomotive fills about 85% of the width, standing on the bottom edge area. Transparent background, PNG, no rails, no ground, no shadow, no frame.
```

### L-41b · Wagon · P3

- **Attach:** the style sheet and `assets/art/patterns/L-41_wagon.png`
- **Save as:** `assets/art/patterns/L-41b_wagon.png`

**Paste this into ChatGPT:**

```text
Soft storybook illustration for a calm children's game (ages 4-8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); cheerful palette; no text, no letters, no numbers.

One small open toy train wagon seen exactly from the side: a wide, LOW wooden box (about a third as tall as it is wide) in warm honey wood with a blue rim, two round red-and-gold wheels, and a small golden coupling hook on each end. The wagon is empty, with an open top. Same style as the attached wagon, but lower and wider. The whole wagon is inside the picture; nothing is cut off.

Square image, 1024x1024. The wagon fills about 90% of the width, near the bottom. Transparent background, PNG, no rails, no ground, no shadow, no frame.
```

---

## For the developer

All of these are already wired; a missing file falls back to what the game shows today.

| Pictures | Code |
|---|---|
| L-44 | `growing_pattern.gd` `_flower_texture()` (fallback: Twemoji `1f338`) |
| L-40b, L-41b | `train_view.gd` `_first_art()` tries the `b` versions first, then L-40/L-41; drawn trimmed to their painted area (`Art.used_region`) |
