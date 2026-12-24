# Art asset list (for ChatGPT Images 2.0)

Every picture the game shows today, grouped, with what to generate to replace it.

**Round 2:** the six-area home map (with a wide version for computers), the 16 newer games and what is still missing here are in [art-prompts-v2.md](art-prompts-v2.md).

**Status (December 2026): all groups are in the game.** The last gaps (round-game backgrounds R-01…R-06 with wide versions, 12 more picture cards, the L-13 "?" card, the B-05 break moon) were made from [art-prompts-v4-gaps.md](art-prompts-v4-gaps.md) and are in the game. **Round 5 (done):** after play-testing, Growing Pattern draws flower plants and the Pattern Train was relaid out; the L-44 flower head and the new L-40b/L-41b train from [art-prompts-v5-patterns.md](art-prompts-v5-patterns.md) are in the game (L-40/L-41 stay as fallbacks). **Round 6 (done):** the picture stories' 80 pictures from [art-prompts-v6-stories.md](art-prompts-v6-stories.md) are in the game (`assets/art/stories/`, `assets/art/ui/I-12_story_book.png`). ChatGPT made them 1254×1254 with descriptive names; they were renamed to the *Save as* names and brought to the planned sizes (backgrounds 2048×2048, characters and pieces 1024×1024 on real transparency, badges and the book 512×512; the two wide pieces padded to square). Painted checkerboards (8 friends, rocket, songbird, lanterns, treehouse, book) and the beaver's white background were removed in code. Worth remaking later: SS-K-songbird (a pale fill inside the lines) and I-12 (small holes in the light pages). The originals were in `art_temp/` (deleted in December 2026). Every other picture a child sees is now painted; Twemoji is only the fallback when a painting is missing, so its files and CC-BY credit stay. Retired, in `assets/art/_alternates/`: C-07 (old home map, replaced by C-07b/C-07w) and L-51 (purple-only tile; Mirror tints L-52 instead). **Round 7 (done):** the 18 Adventures pictures from [art-prompts-v7-adventures.md](art-prompts-v7-adventures.md) are in the game: the C-72 castle (`assets/art/menu/`), Garden Row's board, patch, flower, mushroom and three fox poses (`assets/art/garden_row/`), and the Quest's five neutral hiding places (tinted in code), star dot and four treehouse parts (`assets/art/quest/`). ChatGPT made them 1254×1254; they were renamed and brought to 1024×1024 on real transparency (the board 2048×2048, its white edge cleared). Painted checkerboards (castle, sunflower, the cheering and waving fox) and the thinking fox's white background were removed in code, and the eye whites the checker removal took were put back; specks were cleared from the wheel and the basket. The first post take (a white halo) was not used. The originals were in `art_temp/` (deleted in December 2026). Garden Row plants inside the painted frame (9% padding when the board picture is there). The I-12 story book is no longer shown (the book button was removed). **Round 8 (done):** a new, simpler train made with Seedream 5.5 on OpenArt (L-40c engine, L-41c wagon, L-45 wheel); the map train C-62 and the icon C-08 are built from these pieces by `tools/build_train_pictures.py`, the track is drawn in code, and the old train is in `_alternates/old_train/`. Retired the same day: the maze grass and hedge (L-22, L-23; the maze is drawn in code now), in `_alternates/old_maze/`. Also retired: the glossy hold button (L-01, L-02), in `_alternates/old_hold_button/`. The hand on that button and the game's icon (L-03, C-46) are one new, simpler cartoon hand (Seedream 5.5); the old ones are in the same folder. Also retired: the mirror strip and square (L-50, L-52; drawn in code now), in `_alternates/old_mirror/`. Touched up in code the same day (the earlier versions are in git): L-10 card back and C-49 icon turned teal (the memory area's colour), G-K-red-square rebuilt from the blue one and E-04 red star given a soft glow (both had ragged edges). Every picture is loaded by `scripts/ui/art.gd`, and each piece falls back to its old code drawing if its picture is missing. Pictures first needed while drawing are preloaded by `Art.warm()` (list `_DRAWN`), so they never show blank. Round 2 (home island, game icons, the 16 newer games, moving extras) is wired too; see [art-prompts-v2.md](art-prompts-v2.md#for-the-developer-where-each-group-goes-in-the-code). Spare takes are in `assets/art/_alternates/` (not imported). The ChatGPT originals, the unused options and the copies with checkerboards were kept in `art_temp/` until December 2026, when that folder was deleted; remake a picture from its prompt file. Import settings: mipmaps on; sprites capped at 512 px, strips 1024–1440 px, I-11 at 400 px (its round ends are drawn at texture size), full-screen backgrounds uncapped.

**Round 8 (done, December 2026): game backgrounds in the path's lands.** The ten game backgrounds were repainted with GPT Image 2.5 Flare (image-to-image, 2k, 9:16, 1296×2304), each with a path page as its style reference, so every game looks like a place on the Adventure path: E-01 space land (moon edge painted in, so E-02 is no longer drawn), F-01 sunny meadow park, G-01 farm meadow, B-02 forest glade, R-01 beach (Odd One Out, Spot the Difference), R-02 jungle (What's Missing, Picture Pairs), R-03 snow (Hold & Let Go), R-04 candy land (Switch Sort), R-05 desert oasis (Growing Pattern), R-06 forest lawn (Maze, Tower, and Mirror Picture, whose cream squares were lost on the sand). Detail stays at the edges; the middle is open and calm. Each has a new wide version too (16:9, 2304×1296, made from its tall picture as the reference, under the same `…w_…_wide.png` names). The old pictures and their wide versions are in `assets/art/_alternates/old_game_backgrounds/`. The backgrounds move gently with the path's shader (`Art.make_living`: swaying leaves, flowing water, cloud shadows, faint glitter), with no creatures crossing them.

**Round 8b (December 2026): the menus.** B-01 (behind Home, "Who's playing?" and each family's game list) was repainted in the path's style as a welcome view rather than a play field: from a flowery hilltop over the path's world (forest, river and bridge, beach, snowy mountains, a castle far away). The menus are livelier than the games: the living shader (water from 28% down), white clouds (C-70) drifting, a bird (D-90) flying past and a balloon (D-84) floating by. The dusk-only B-03 cloud and B-04 star are no longer used. White menu titles get a dark outline (`AppTheme.sky_label`). The old B-01 is in `assets/art/_alternates/old_game_backgrounds/`. Its wide version B-01w (16:9, made from the tall picture) is in too; a first take that painted two blank cards in the middle was not used.

**Round 8c (December 2026): the parent screens.** The parent area and the first-setup screen show the same painted home view (B-01/B-01w, gently living) under a see-through wash of the chosen palette's background (`AppTheme.dress_parent_backdrop`); cards and the Games tab's family rows are slightly see-through, rounder and softly shadowed, so the text reads as before. No new pictures.

**Style:** soft storybook. **Scope:** everything, including the 12 avatars, every Animal Sorting card, the colour and shape cards and the Memory tiles.

---

## 1. How to use this list

1. **Make the style reference first.** Generate the [style sheet](#master-style-prompt) (item `S-01`) and keep it. Attach it to every later request and say *"match the style of the attached reference exactly"*. This is the single biggest help for keeping 200+ images consistent.
2. **One asset per image.** Ask for one object, centred, with empty space around it. Variants of the same object (for example a light's *awake* and *sleepy* faces) are generated one after another in the same chat, saying *"same character, only change …"*.
3. **Transparent background** for everything except full-screen backgrounds: say *"transparent background, PNG, no shadow on the ground, no frame"*. If the result has a fake checkerboard or a white box, ask again or remove it afterwards.
4. **No text, letters or numbers in any image.** Most players can't read yet, and the app may be translated later. Signs and labels stay blank; the game adds text itself.
5. **Exact colours matter** where the game's rules depend on colour (stars, lights, colour cards, Memory tiles). The hex value is given with each of those items: put it in the prompt and check the result with a colour picker. If ChatGPT drifts, ask to *"make the main colour exactly #RRGGBB"*.
6. **Not scary, not busy.** Friendly faces, round shapes, calm colours. Backgrounds must stay quiet so the things the child taps stand out.
7. **Save** each file as `assets/art/<group folder>/<ID>.png` using the IDs below (for example `assets/art/space/E-03_star_blue.png`).
8. **Work in priority order:** **P1** is seen in every session, **P2** in most sessions, **P3** is optional polish.

### Master style prompt

Paste this before every item prompt (or attach the style sheet and paste it once per chat):

> Soft storybook illustration for a calm children's game (ages 4–8). Warm, rounded, friendly shapes; gentle hand-painted texture with soft gouache/watercolour shading; soft light from the top left; subtle darker outline in a deeper shade of the fill colour (no thick black lines); muted but cheerful palette; simple and readable at small sizes; no text, no letters, no numbers; not scary.

**S-01 — Style sheet (P1, make first).** 2048×2048. *"A style reference sheet in this style showing: a friendly puppy face, a red apple, a blue star, a small green hill with a tree, a wicker basket and a wooden sign, all on a plain cream background, evenly spaced."*

### Technical specs

| Asset type | Size to generate | Background | Notes |
|---|---|---|---|
| Full-screen background | 1440×2560 (portrait, 9:16) | Opaque | The game is 720×1280; 2× keeps it sharp. Keep the bottom third and the centre calm (buttons and play happen there). |
| Tileable path background | 1440×2560 | Opaque | Must repeat **top-to-bottom seamlessly** (the path scrolls upward forever). Ask: *"seamless vertical tile, top edge matches bottom edge"*. |
| Sprite / character / object | 1024×1024 | Transparent | Subject fills about 80% of the square, centred. |
| Card picture (Animal Sorting items, avatars) | 1024×1024 | Transparent | Same framing and scale for every card in a set. |
| Small UI piece (badges, dots, pieces) | 512×512 | Transparent | Simple, readable at 40 px. |
| App icon layers | 1024×1024 (scaled to 432 / 192 later) | See A-items | Android adaptive icon: the key subject inside the middle 66% circle. |

---

## 2. The asset groups

Each group lists: **ID**, what it is, variants/states, priority, where it is used today, and a short prompt (add it after the master style prompt).

### A. App identity (`assets/art/app/`)

Today: `assets/app/` (a ⭐ on pink, drawn from Twemoji).

| ID | Asset | Priority | Prompt |
|---|---|---|---|
| A-01 | App icon foreground | P1 | A cheerful golden star with a tiny friendly smile and small sparkles, centred, transparent background, fits inside a circle with generous margin. |
| A-02 | App icon background | P1 | Soft pink (#EB5485) to warm coral gradient with faint storybook paper texture, square, no objects. |
| A-03 | App icon monochrome | P2 | Same star silhouette as A-01, solid white shape on transparent background, no shading (used by Android themed icons). |
| A-04 | Legacy icon 192 | P2 | A-01 on A-02, rounded square (can be composed from A-01 + A-02, no new prompt needed). |
| A-05 | Splash picture | P1 | The A-01 star larger, with a soft glow, on transparent background (shown centred on the launch screen). |

### B. Shared backgrounds (`assets/art/backgrounds/`)

Today: `scripts/ui/soft_backdrop.gd` (dark blue gradient with faint drifting circles), behind Home, Free play, "Who's playing?" and Memory Challenge. The parent area keeps its plain dark style.

| ID | Asset | Priority | Prompt |
|---|---|---|---|
| B-01 | Home / menus background | P1 | Calm dusk sky over soft rolling hills, deep blue (#29365F) at the top fading to darker navy (#171C33) at the bottom, a few faint soft clouds and tiny stars, very quiet, nothing in the centre. Portrait 9:16. |
| B-02 | Memory Challenge background | P2 | A cosy, dim music room or soft night garden in deep blue tones, very calm and blurred, empty centre (six bright tiles sit in the middle). Portrait 9:16. |

### C. Home, menus & characters (`assets/art/menu/`, `assets/art/avatars/`)

Today: Twemoji on the big buttons (`scripts/main_menu.gd`, `scripts/free_play.gd`, `GameCatalog.GAMES` icons) and as avatars (`GameState.AVATARS`, `scripts/ui/avatar_view.gd`).

**Button pictures** (shown on coloured rounded buttons, so keep them simple with transparent background):

| ID | Asset | Button colour behind it | Priority | Prompt |
|---|---|---|---|---|
| C-01 | Adventure | Pink #EB5485 | P1 | A rolled-open treasure map with a dotted winding path and a little flag. |
| C-02 | Free play | Blue #4080F2 | P1 | Four colourful toy blocks or game pieces playfully stacked (one per game: star, traffic light, giraffe, music note). |
| C-03 | Space Focus badge | Blue #4080F2 | P1 | A small friendly rocket flying upward with a soft flame. |
| C-04 | Stop & Go badge | Green #33AD66 | P1 | A friendly traffic light with three round lights (red, yellow, green) and a smiling face. |
| C-05 | Animal Sorting badge | Orange #F28C33 | P1 | A happy giraffe peeking out of a wicker basket. |
| C-06 | Memory Challenge badge | Purple #A666F2 | P1 | Three bouncing music notes in blue tones. |
| C-07 | Home island map (done) | — | P1 | Portrait 9:16 storybook island with four areas divided by a river and bushes: Space corner (observatory, rocket on a launch pad, night sky) top left, traffic-light town top right, animal meadow (giraffe, three baskets) bottom left, music garden (xylophone, notes) bottom right; a trail start (checkered flag, blank wooden sign) in the centre. Calm sky across the top 12%, no text. Landmark positions are set in `scripts/ui/home_map.gd`; if the picture is regenerated, update them there. |

**Avatars** (children's profile pictures; animal face only, front view, shown inside a white circle at 70–124 px, so big simple features):

| ID | Animal | Priority |
|---|---|---|
| C-11 | Puppy | P1 |
| C-12 | Kitten | P1 |
| C-13 | Bunny | P1 |
| C-14 | Bear cub | P1 |
| C-15 | Lion cub | P1 |
| C-16 | Elephant | P1 |
| C-17 | Piglet | P1 |
| C-18 | Calf (cow) | P1 |
| C-19 | Whale | P1 |
| C-20 | Owl | P1 |
| C-21 | Butterfly | P1 |
| C-22 | Octopus | P1 |

Avatar prompt: *"Front-facing head of a cute [animal] child character, big friendly eyes, gentle smile, centred, transparent background, same head size and framing as the previous avatars."* Generate all 12 in one chat so they match.

| ID | Asset | Priority | Prompt |
|---|---|---|---|
| C-30 | Parent gate button | P3 | Small soft round grey-blue badge with a simple outline of an adult and child holding hands (the game draws the "hold" ring around it). |

### D. Adventure path (`assets/art/path/`)

Today: the child's path is painted pages (D-100…, `scenes/path/path_view.gd`). The tiled ground, transitions, trail strips, stop stones and decorations below are drawn only on the parent area's small path (`scenes/path/small_path.gd`, art ids in `PathScenery.LANDS`). Signs, treasures, flag, visitors and mist are on both (`scenes/path/path_pieces.gd`). There is no drawing for a missing picture: `tests/test_small_path.gd` checks that they all exist. The path is a winding dirt trail going up the screen; a new land starts every 10 stops.

**Land backgrounds** (tileable top-to-bottom, no trail painted in: the game draws the trail on top; keep a clear winding corridor down the middle 60% free of big objects):

| ID | Land | Colours today | Priority | Prompt |
|---|---|---|---|---|
| D-01 | Meadow | Greens #5CA854 → #78BF66 | P1 | Top-down storybook meadow ground: soft green grass with tiny flowers and clover patches, gentle texture, no big objects, seamless vertical tile. |
| D-02 | Forest | Greens #2E7342 → #408A4D | P1 | Top-down forest floor: deep green moss, fallen leaves and ferns at the edges, seamless vertical tile. |
| D-03 | Beach | Sand #EDD18C → sea #8CCCE6 | P1 | Top-down beach: warm sand on the sides with gentle turquoise water lapping at one edge, seamless vertical tile. |
| D-04 | Snow | Whites #D1E3F5 → #E6F0FF | P1 | Top-down snowy field: soft white snow with blue shadows and tiny sparkles, seamless vertical tile. |
| D-05 | Space | Deep purple #211F4D → #141233 | P1 | Deep purple space with soft nebula clouds and small twinkling stars, seamless vertical tile. |
| D-06 | Land transition strips | — | P3 | 4 soft horizontal blend strips (meadow→forest, forest→beach, beach→snow, snow→space; space→meadow too), 1440×600, edges fade. |

**Trail** (drawn along a curve, so it needs a texture strip that can stretch):

| ID | Asset | Priority | Prompt |
|---|---|---|---|
| D-10 | Trail strip, dirt (Meadow, Forest) | P1 | A straight horizontal strip of packed dirt path with darker edges and a few small pebbles, 2048×256, seamless left-to-right, transparent outside the path. |
| D-11 | Trail strip, sand (Beach) | P2 | Same as D-10 but light sand with footprints. |
| D-12 | Trail strip, snow (Snow) | P2 | Same as D-10 but trodden snow path, blue-grey. |
| D-13 | Trail strip, stardust (Space) | P2 | Same as D-10 but a glowing lilac (#8073CC) stardust path. |

**Stops** (circles on the trail, about 120–160 px; the game puts the game's picture inside):

| ID | Asset | Priority | Prompt |
|---|---|---|---|
| D-20 | Locked stop (future) | P1 | Round flat grey stepping stone seen from above, soft moss on one edge, empty centre. |
| D-21 | Current stop | P1 | Round white stone ring with a soft warm glow around it, empty centre (the game fills it with the game's colour). |
| D-22 | Finished stop | P1 | Round golden stone (#FFCC40) with a soft shine, empty centre. |
| D-23 | Done badge | P1 | Small green (#4DB866) round badge with a white tick mark. 512×512. |
| D-24 | Start flag | P2 | A small chequered start flag on a wooden pole. |

**Treasures** (every 5th stop):

| ID | Asset | Priority | Prompt |
|---|---|---|---|
| D-30 | Treasure, closed | P1 | A small wooden treasure chest with gold trim and a red ribbon, closed. |
| D-31 | Treasure, open | P1 | Same chest, lid open, golden glow and a few sparkles and coins inside. |
| D-32 | Sparkle | P2 | A single small four-point golden sparkle. 512×512. |

**Land signs** (a sign stands where each land begins; the game writes the name on it):

| ID | Asset | Priority | Prompt |
|---|---|---|---|
| D-40 | Blank wooden sign | P1 | A wooden signboard on a short post, blank board, front view. |
| D-41 | Meadow emblem | P2 | A white daisy. 512×512. |
| D-42 | Forest emblem | P2 | A small pine tree. 512×512. |
| D-43 | Beach emblem | P2 | A palm tree. 512×512. |
| D-44 | Snow emblem | P2 | A friendly snowman. 512×512. |
| D-45 | Space emblem | P2 | A ringed planet. 512×512. |

**Decorations beside the trail** (scattered, 60–100 px; seen slightly from above, simple):

| ID | Land | Items | Priority |
|---|---|---|---|
| D-50…54 | Meadow | daisy, pink blossom, round leafy tree, red-spotted mushroom, blue butterfly | P1 |
| D-55…59 | Forest | pine tree, round leafy tree (reuse D-52), brown mushroom, bear cub (sitting), owl on a stump | P1 |
| D-60…64 | Beach | palm tree, sea shell, crab, small wave splash, tropical fish in a rock pool | P2 |
| D-65…68 | Snow | snowman, snowflake, snowy pine tree, penguin | P2 |
| D-69…72 | Space | ringed planet, little star, small rocket, tiny Earth | P2 |

Decoration prompt: *"A small [item] for a storybook map, slightly from above, soft shadow beneath it, transparent background."*

| ID | Asset | Priority | Prompt |
|---|---|---|---|
| D-80 | Mist overlay | P2 | Soft white fog bank, fading to fully transparent at the bottom, 1440×800 (covers the far end of the path). |
| D-100 | Painted path page: Meadow A | P1 | Full painted level page (9:16, 1296×2304), the path enters bottom centre and leaves top centre, 5 empty round stone pads = stops 1–5. Pad centres/sizes are measured into `PathLayout.PAGES`. Later pages (D-101… Meadow B, Forest A/B, Beach, Snow, Space) use the same rules; until they exist the path above goes on with the tiles. |
| D-101 | Painted path page: Forest A | P1 | Made from D-100 (image-to-image, "repaint as forest"), so its path and pads match D-100 exactly (same pad list). |
| D-102–D-117 | Painted path pages, A shape | P1 | One more page per first land (Meadow B, Forest B, Beach A/B, Snow A/B, Space A/B) and 2 each for the new lands Volcano, Desert, Jungle, Candy. All made from D-100 (image-to-image), so they share its path and pad list (`_LAYOUT_A`). |
| D-118–D-135 | Painted path pages, shapes B–G | P1 | 2 more pages per land, each painted from a layout sketch alone (image-to-image from the sketch, a different land prompt each). The sketches put the 5 pads at fixed spots, so `PathLayout` uses the sketch spots (`_LAYOUT_B`…`_LAYOUT_G`): B wide zig-zag, C lake loop, D climb and cross, E hairpins, F big sweep, G snake left. Each land shows its A page, then a B–G page; next time round its other two, mirrored the other way. Where two pages meet, a join picture (S-…) continues the path and the scenery from one page into the next. New shape: draw the sketch (pads radius 0.115 W, path 0.13 W, enter and leave at the centre), paint from it, add its pad list. |
| S-<lower>-<upper> | Join pictures (36) | P1 | One per pair of pages that meet on the map (`PathLayout.seam_art`). Made by putting the upper page's bottom 36% on top and the lower page's top 36% below, with a rough band between (`tools/build_seam_input.gd`: cross-fade + the path in the centre), and asking the painter to repaint only the band so the scenes flow into each other (the path goes on, a land turns into the next). The game draws the middle 28% between the two pages, blending 7% into each; a join is mirrored with its lower page (painted with the upper page turned to match). New page: add a join for every page it can meet. Until every join exists the pages overlap and fade instead. |
| D-82–D-89 | Page visitors | P2 | Painted creatures that cross the painted pages (`PageLife` (`scenes/path/page_life.gd`)): D-82 seagull (beach), D-83 parrot (jungle), D-84 hot-air balloon (meadow), D-85 tumbleweed (desert, rolls), D-86 robin (snow), D-87 baby dragon (volcano), D-88 astronaut (space, floats), D-89 bee (candy). Flyers face right (flipped in code to fly left). Painted 1024×1024 on flat magenta (#FF00FF) and cut out with `tools/key_magenta.gd` (IN, OUT, SIZE=512); imported at 512 px. With D-90 bird, D-91 leaf, D-92 jumping fish (at each page's "water" spots), D-93 shooting star, D-66 snowflake and D-71 rocket. |
| — | Page life | — | No extra pictures: `scenes/path/living_page.gdshader` moves water and leaves by their colours; chimneys, windows/lamps and sunbeam corners are marked per page in `PathLayout.PAGES` ("smoke", "lights", "beams"). New pages: mark these spots too. |
| D-81 | Avatar walking pose | P3 | Optional: a small round "token" base the avatar picture stands on (a soft shadow disc with a gold rim). |

### E. Space Focus (`assets/art/space/`)

Today: `space_backdrop.gd`, `space_star.gd`, `space_ship.gd`, `rule_hint.gd`. Tap the blue stars, not the red (or purple) ones; yellow stars count only while the rocket glows.

| ID | Asset | Exact colour | Priority | Prompt |
|---|---|---|---|---|
| E-01 | Night sky background | Deep blue-black | P1 | Calm night sky with a soft milky way and faint tiny stars, darker at the bottom, nothing bright in the middle (the stars to tap must stand out). Portrait 9:16. |
| E-02 | Ground strip | — | P3 | A gentle moon surface edge along the bottom (transparent above), 1440×400. |
| E-03 | Target star | **#4D9EFF** blue | P1 | A big plump five-point star with rounded tips and a soft friendly face, main colour exactly #4D9EFF. |
| E-04 | Distractor star | **#F24D4D** red | P1 | Same star, main colour exactly #F24D4D, neutral face (not angry). |
| E-05 | Similar distractor star | **#9E6BFA** purple | P1 | Same star, main colour exactly #9E6BFA, neutral face. |
| E-06 | Yellow (conditional) star | **#FFD633** yellow | P1 | Same star, main colour exactly #FFD633, curious face. |
| E-07 | Caught sparkle | — | P2 | A burst of small blue sparkles and a soft ring. |
| E-08 | Declined puff | — | P2 | A small soft grey puff of cloud (shown when a red star floats away). |
| E-10 | Rocket | — | P1 | A small round friendly rocket seen from the side, pointing up, white with blue and red trim, a porthole window, soft flame. |
| E-11 | Rocket, glowing | Gold glow | P1 | Same rocket surrounded by a soft golden glow (#FFD633). |
| E-12 | Catch beam | — | P2 | A soft vertical beam of pale blue light, fading at both ends, 256×1024. |
| E-20 | Rule badge "yes" | — | P1 | Round green badge with a white tick. 512×512. (Can share I-04.) |
| E-21 | Rule badge "no" | — | P1 | Round soft red badge with a white cross. 512×512. (Can share I-05.) |

### F. Stop & Go (`assets/art/stopgo/`)

Today: `stop_go_backdrop.gd`, `stop_go_light.gd`, `stop_go_rule_hint.gd`. One big friendly light at a time: tap green, don't tap red; sleepy lights must wake up first. The colours and the octagon shape are part of the rules.

| ID | Asset | Exact colour | Priority | Prompt |
|---|---|---|---|---|
| F-01 | Evening park background | Teal dusk | P1 | Calm evening park: soft teal-blue hills (#29544D, #33545F) along the bottom, a gentle dusk sky, a few distant trees, nothing in the middle. Portrait 9:16. |
| F-10 | Green light, happy | **#40D16B** | P1 | A big round glowing light character with a happy open smile and bright eyes, main colour exactly #40D16B. |
| F-11 | Green light, cheering | **#40D16B** | P2 | Same character, eyes closed with joy, little bounce lines. |
| F-12 | Red light, circle | **#F04D4D** | P1 | Same round light character, main colour exactly #F04D4D, calm "stop" face with a flat mouth and one raised hand-like glow (not angry). |
| F-13 | Red light, octagon | **#F04D4D** | P1 | Same face on an eight-sided stop-sign shaped light, main colour exactly #F04D4D (used on the easy levels: shape helps). |
| F-14 | Red light, wobble | **#F04D4D** | P2 | F-12 with a gentle "oops" face (shown when it was tapped). |
| F-15 | Sleepy light | **#4D8061** dim green | P1 | Same round light character, dim green exactly #4D8061, eyes closed, sleepy smile, a small nightcap optional. |
| F-16 | "Z" letters | — | P2 | Three soft white floating "z" shapes in a row, getting bigger (the only letters allowed: they mean sleep). |
| F-17 | Waking light | **#40D16B** | P2 | Same character as F-10, stretching and yawning, eyes half open. |
| F-18 | Yawning light (tapped too early) | **#4D8061** | P3 | Sleepy light with a big yawn. |
| F-20/21 | Rule badges | — | P1 | Use I-04 / I-05. |

### G. Animal Sorting (`assets/art/sorting/`)

Today: the meadow (`background_art` in the two games' configs), `sort_basket.gd`, `sort_item_view.gd`, and the card sets in `scenes/games/animal_sorting/sets/*.tres`. The child drags a card into the right basket; each basket has a sign picture.

**Scene pieces:**

| ID | Asset | Priority | Prompt |
|---|---|---|---|
| G-01 | Meadow background | P1 | Still meadow: soft sky and two grassy hills along the bottom where baskets stand. **No sun, no round shapes in the sky** (they would look like a card). Portrait 9:16. |
| G-02 | Basket, back | P1 | A wide, round-bellied wicker basket seen from the front, back half only (the inside rim), wicker colour #C78C4D. |
| G-03 | Basket, front | P1 | The front half of the same basket (cards drop between G-02 and G-03). |
| G-04 | Basket sign board | P1 | A round cream sign (#FFFFFF at 90%) on a little stick, blank (the category picture goes on it). |
| G-05 | Card frame | P2 | A soft rounded white card with a thin warm border and a gentle shadow, empty, 1024×1024. |
| G-06 | Hint wiggle sparkles | P3 | Small yellow sparkle marks around nothing (shown around the right basket as a hint). |

**Category signs** (one picture per basket; same style as the cards; shown on G-04):

| Set (file) | Baskets → sign picture |
|---|---|
| Things (`things.tres`) | animals → puppy · vehicles → car · food → apple · clothes → t-shirt |
| Food (`food.tres`) | fruit → apple · vegetables → carrot · sweets → lollipop |
| Habitats (`habitats.tres`) | land animals → green tree · sea animals → blue wave · flying animals → white cloud |
| Colours (`colours.tres`) | red · blue · yellow · green → a paint splash in that colour (hex below) |
| Shapes (`shapes.tres`) | circles · squares · triangles · stars → the outline shape in cream #EBF0FF |

IDs: G-10…G-13 (things), G-14…G-16 (food), G-17…G-19 (habitats), G-20…G-23 (colour splashes), G-24…G-27 (shape signs). Signs that are the same object as a card (puppy → dog card, car, apple, carrot, lollipop, t-shirt) **reuse the card art**, so 12 new images. Priority P1.

**Picture cards** (one object each, 1024×1024, transparent, same scale and angle for all; side or 3/4 view; P2 unless noted):

| Set | Category | Cards |
|---|---|---|
| Things | animals (9) | dog, cat, cow, pig, horse, rabbit, bear, elephant, lion |
| Things | vehicles (10) | car, bus, bike, train, plane, rocket, tractor, ambulance, fire engine, taxi |
| Things | food (9) | apple, banana, bread, cheese, pizza, carrot, grapes, egg, strawberry |
| Things | clothes (9) | t-shirt, jeans, dress, socks, cap, shoe, gloves, scarf, hat |
| Food | fruit (9) | apple, banana, grapes, strawberry, pear, orange, watermelon, cherries, pineapple |
| Food | vegetables (9) | carrot, broccoli, corn, cucumber, potato, onion, pepper, lettuce, garlic |
| Food | sweets (9) | lollipop, cake, candy, doughnut, cookie, cupcake, chocolate, ice cream, birthday cake |
| Habitats | land animals (8) | cow, lion, elephant, rabbit, giraffe, bear, pig, horse |
| Habitats | sea animals (8) | fish, whale, octopus, crab, dolphin, shark, tropical fish, squid |
| Habitats | flying animals (8) | bird, eagle, owl, bee, butterfly, parrot, dove, bat |

Cards that appear in more than one set are **made once** (apple, banana, grapes, strawberry, carrot, cow, pig, horse, rabbit, bear, elephant, lion): 88 cards, **76 unique images**. Card file IDs: `G-C-<name>`, e.g. `G-C-fire-engine.png`.

Card prompt: *"A single [object] for a children's picture card, simple and instantly recognisable, 3/4 view, centred, transparent background, same size and style as the previous cards."* For animals: *"full body, friendly, standing"* (these are different from the avatar faces in group C). Keep sea animals clearly sea-like and flying animals clearly flying, so the sorting stays fair.

**Colour cards** (Colours set: sort by colour; 16 cards). Each shape is a soft rounded "toy" shape (like a painted wooden block). The colour must be exact:

| Colour | Hex | Cards |
|---|---|---|
| Red | **#EE4D4D** | circle, square, triangle, star |
| Blue | **#4D8CF2** | circle, square, triangle, star |
| Yellow | **#FFD633** | circle, square, triangle, star |
| Green | **#4DCC66** | circle, square, triangle, star |

IDs: `G-K-<colour>-<shape>.png`. Priority P1 (this is the first Animal Sorting set young children see).

**Shape cards** (Shapes set: sort by shape while colours are mixed; 20 cards + 4 signs above):

| Shape | Colours (hex) |
|---|---|
| circle, square, triangle, star | red #EE4D4D · blue #4D8CF2 · yellow #FFD633 · green #4DCC66 · purple #A673F2 |

16 of these are the same as the colour cards: only the **4 purple** ones are new. IDs: `G-K-purple-<shape>.png`. Priority P2.

Colour/shape prompt: *"A single soft rounded [shape] like a painted wooden toy, solid colour exactly [#hex], gentle shading, transparent background, same size as the previous shapes."* Keep every shape the same size and outline thickness; only colour or shape may change between cards.

### H. Memory Challenge (`assets/art/memory/`)

Today: `memory_tile.gd` draws 6 tiles, each a coloured rounded square with a white-ish shape; a tile **lights up** (shape turns white, tile glows) when shown or tapped, and each plays its own note. Colours and shapes must stay distinct. The tile colours are the game's one set of rule colours (the same as the sorting colour cards; `ShapePainter.COLORS` in code).

| ID | Tile colour (exact) | Shape | Priority |
|---|---|---|---|
| H-01 | Red **#EE4D4D** | circle | P1 |
| H-02 | Blue **#4D8CF2** | square | P1 |
| H-03 | Yellow **#FFD633** | triangle | P1 |
| H-04 | Green **#4DCC66** | diamond | P1 |
| H-05 | Purple **#A673F2** | star | P1 |
| H-06 | Orange **#FA8C33** | hexagon | P1 |

Each tile in **two states**: `H-0n_normal.png` and `H-0n_lit.png` (12 images). Prompt: *"A square rounded tile like a soft glossy button, colour exactly [#hex], with a lighter raised [shape] in the middle, front view, transparent background."* Lit: *"the same tile glowing brightly, the [shape] now bright white, soft halo around the tile."*

| ID | Asset | Priority |
|---|---|---|
| H-10 | Progress dot, empty / correct (gold #FFD140) / tried (soft blue #B3CCFF) | P3 |

### I. Shared UI & effects (`assets/art/ui/`)

Today: `scripts/ui/demo_pointer.gd`, `scripts/ui/confetti.gd`, the rule hints, the games' top bars and summary panels.

| ID | Asset | Priority | Prompt |
|---|---|---|---|
| I-01 | Demo finger, pointing | P1 | A friendly cartoon hand with the index finger pointing up-left, soft skin tone, white cuff, transparent background. |
| I-02 | Demo finger, tapping | P1 | Same hand pressing down, with small tap rings under the fingertip. |
| I-03 | Demo finger, "no" shake | P2 | Same hand with the finger raised, gentle motion lines (used to show "don't tap this"). |
| I-04 | Yes badge | P1 | Round green (#4DB866) badge with a white tick. |
| I-05 | No badge | P1 | Round soft red (#E06060) badge with a white cross. |
| I-06 | Help "?" button face | P2 | Round soft white button with a friendly question-mark shape (the only symbol allowed). |
| I-07 | Home button face | P2 | Round soft white button with a little house. |
| I-08 | Progress bar | P3 | A thin rounded gold (#FABD2E) bar with a soft shine, plus an empty track version, 1024×64. *No longer used: every game now shows the H-10 progress dots.* |
| I-09 | Confetti pieces | P2 | A sheet of 8 separate small confetti pieces (ribbons, dots, stars) in gold, blue, green, orange and lilac, transparent background. |
| I-10 | Summary panel | P3 | A soft rounded cream panel with a subtle storybook paper texture (shown behind "You did it!"), 1024×768, stretchable edges. |
| I-11 | Big button skin | P3 | A soft rounded pill-shaped button with gentle bevel, light grey (the game tints it per colour), 1024×384. |

### J. Parent area

The parent screens are for adults and stay plain (text, cards, charts). Nothing is required here.

| ID | Asset | Priority | Prompt |
|---|---|---|---|
| J-01 | Header illustration (optional) | P3 | A small calm illustration of a parent and child looking at a picture book together, 1440×400, soft colours, transparent background. |

---

## 3. Summary

| Group | What | Images | P1 |
|---|---|---|---|
| S | Style sheet | 1 | 1 |
| A | App icon and splash | 5 | 3 |
| B | Shared backgrounds | 2 | 1 |
| C | Menu pictures, game badges, avatars, parent gate | 19 | 18 |
| D | Adventure path (5 lands, trails, stops, treasures, signs, decorations, mist) | 52 | 22 |
| E | Space Focus | 13 | 9 |
| F | Stop & Go | 10 | 5 |
| G | Animal Sorting (6 scene pieces, 12 new signs, 76 picture cards, 20 colour/shape cards) | 114 | 32 |
| H | Memory Challenge tiles (normal + lit) and dots | 13 | 12 |
| I | Shared UI and effects | 11 | 4 |
| J | Parent area | 1 | 0 |
| | **Total** | **241** | **107** |

Suggested order: S-01 → C (badges, avatars) → D (path) → E, F, H (game sprites and backgrounds) → G colour cards and scene → G picture cards → the rest.

---

## After the art

Generating the images doesn't change the game by itself: each group then needs a small code change so the game loads the PNGs instead of drawing shapes or using Twemoji. Where each group plugs in:

| Group | Where it is used |
|---|---|
| A | `assets/app/` (launcher icons, adaptive icon layers, splash), built from A-01…A-05 by `tools/build_app_icons.gd`; the splash glow is drawn by that script, and the pale band left from the checkerboard is cleared there; the old icons were deleted with `art_temp/` (December 2026) |
| B | `scripts/ui/soft_backdrop.gd`: B-01 behind the menus (Who's playing, family picker, free play) with B-03 clouds drifting and B-04 stars twinkling (`sky_life`); B-02 behind the Memory games (still); on screens wider than tall, `Art.background()` uses the wide versions E-01w, F-01w, G-01w and B-02w |
| C | `GameCatalog.GAMES` `"icon"`, `GameState.AVATARS`, `scripts/ui/home_map.gd`, `AvatarView.texture_for()` / `_ART` |
| D | `scenes/path/path_view.gd` (painted pages), `scenes/path/small_path.gd` (tiled lands, trail, stops, decorations and their idle movement), `scenes/path/path_pieces.gd` (signs, treasures, mist, D-90…D-93 visitors in `_draw_visitors()`), `scenes/path/path_map.gd` (D-81 stand under the child's picture, `_add_stand()`) |
| E | `space_backdrop.gd`, `space_star.gd`, `space_ship.gd`, `rule_hint.gd` |
| F | `stop_go_backdrop.gd`, `stop_go_light.gd`, `stop_go_rule_hint.gd` |
| G | the meadow (`background_art` in the two games' configs), `sort_basket.gd`, `sort_item_view.gd` (`art_for()`), `scripts/ui/picture_pool.gd` (painted cards for the picture games) |
| H | `scenes/games/memory/memory_tile.gd`; H-10 dots in `scripts/ui/progress_dots.gd` (`ProgressDots`, every game's top bar; `_cut_art()`: the picture is cut in three: not done, done/right, tried) |
| Guide | `assets/art/guide/googi_pointing.png`, `googi_thinking.png`, `googi_cheering.png` (redone so it has two arms), `googi_sleepy.png`: Googi, the blue one-eyed guide monster (flat glossy 2D, made in OpenArt with Seedream 5.5, saved there as the character "Googi"; the other moods are in `character-examples/generated/`). Used by `scripts/ui/hint_guide.gd` (`HintGuide`, fingertip in `_TIP`), through `MiniGame._guide_point()` when a game's hint marks one place (all hint games except Memory's replay and Spot the Difference, which has its own magnifier); thinking: `HintGuide.think()`, peeking up from the corner when Quest says a hiding clue again; cheering: on the "You did it!" panel of Attention and Adventures games (`BigButton.dress_summary()`, hops in `Juice.summary_in()`). Googi's friends, one per skill area (`HintGuide.BUDDIES`, also saved as OpenArt characters), cheer on their own area's panel instead: `trilli_cheering.png` (Memory, three eyes), `zori_cheering.png` (Stopping, traffic light), `kisi_cheering.png` (Sorting, belly pocket), `nuki_cheering.png` (Patterns, dots), `boni_cheering.png` (Planning, builder's hat); their white-background main pictures are `character-examples/generated/buddy-*-main.png`; the same cheering pictures stand under the progress bars in the games (`scripts/ui/game_buddy.gd`); sleepy: not used now (monsters are only in the games); `guide/anim/<monster>_waiting.webp`, `_happy.webp`, `_puzzled.webp`: each monster's animations (12 frames a second, 256 px cells, 7 in a row), played by `MonsterClips` (`scripts/ui/monster_clips.gd`) under the progress bars and in Garden Row. Made in OpenArt with Vivix W1 image-to-video (first and last frame the same standing picture, from `tools/build_monster_frame.gd`), cut out with `tools/cut_out_subject.swift` and packed with `tools/build_monster_sheets.gd`; the still pictures remain for the "You did it!" panel and as the fallback |
| Loading star | `assets/art/ui/star_loading.webp` (44 frames, 320 px cells, 7 in a row), played by `LoadingStar` (`scripts/ui/loading_star.gd`) on slow page changes. Made from the app's star (A-01) in OpenArt with Vivix W1 image-to-video (first and last frame the same star on plain cream), cut out with `tools/cut_out_subject.swift`, holes in the shine filled with `tools/fill_cut_out_holes.gd`, packed with `tools/build_monster_sheets.gd` (`CELL=320`, frames 53-61 then 1-35). The clip's own spin smeared the face, so the game turns the first and last frames instead |
| I | `scripts/ui/demo_pointer.gd` (I-01 pointing, I-02 tapping, I-03 "no"; `_POSES` holds each fingertip), `scripts/ui/confetti.gd` (I-09 cut into its separate pieces), `Art.dress_summary_panel()` (I-10 "You did it!" panel), called from `BigButton.dress_summary()` for every game; I-04…I-07 and I-11 in `scripts/ui/big_button.gd` |

Import PNGs with mipmaps on (like the Twemoji SVGs, see [Animal Sorting](../games/animal-sorting.md)). Twemoji is still used (as the fallback for every painted picture, and for the pictures that have no painted version yet), so its CC-BY credit in `assets/twemoji/ATTRIBUTION.md` and Parents → About must stay. It can come out only once no Twemoji picture is left in the game.

After adding or renaming art, run `tools/list_screen_pictures.sh`: it lists the pictures each page opens with, so page changes load them in the background and stay smooth.

Check generated images before shipping: no text or watermarks, nothing that resembles an existing brand or character, and colours matching the hex values above.
