# Calm storybook style, round 1: shared parts and Animal Sorting

Date: 2026-12-20. Status: draft for approval.
Mock-ups: the "Style options for the training game" canvas (option A and A1, "spots on the ground").

## Why

The game looks cheap, like "AI slop". Every screen mixes four or five art styles: busy, saturated AI-painted backgrounds; clip-art objects; candy-gloss tiles; generic code-drawn rings and pills; and the flat glossy monsters. Nothing shares light or ground, the controls look like defaults, and the eye reads the whole as generated. (The visible glitches were fixed separately, in commit bc411f7.)

The user picked **option A, "calm storybook"**: keep today's painted art, but push it back and put one calm, consistent layer of controls and play pieces on top. In Animal Sorting the baskets become **spots on the ground** (A1).

## Goals

- The background reads as a quiet setting, not the thing to look at: softer, lighter, less saturated.
- One look for game controls on every game: the "?" and Home buttons are flat cream circles with the area's colour, and progress is a row of slim bars in the area's colour.
- Animal Sorting, redone fully as the example the other games will follow:
  - the card to sort sits on a cream "stage" card, with no orange frame;
  - each category is a spot on the ground: a cream circle with a thick ring in the area colour and the category's sign picture inside, over a soft oval shadow.
- The user tries it on the tablet before the other games get their own pass.

## Non-goals (this round)

- Home screen, player picker, Games island, Adventure path, parents' area: unchanged.
- Other games' own play pieces (Memory tiles, Pattern train, maze, and so on): unchanged. They only get the shared parts.
- No new generated art and no OpenArt credits.
- Physics and the bouncing monsters: parked.

## Anti-goals (would be a failure even if it works)

- Anything glossy, framed or rimmed. The user rejected those for buttons (they asked for flat buttons with a darker lip).
- Red for mistakes.
- More motion behind a focus task. Softening must not add movement.
- The tablet getting slower or hotter because of the softening.
- Text or the buddies becoming hard to see against the new background.

## Constraints

- Godot 4.7, GDScript, 2D. Hebrew first, and every word goes through `Loc.t`.
- The user's save is never touched by tests (tests use the ctg_art_test user folder).
- The existing test suite (235 tests) must keep passing. Tests that check painted pieces (for example the basket, the dots or the painted round buttons) change with the code.
- Colours come from `AppTheme` and `GameCatalog`: the area colour is the game family's `color` (Sorting `#8450c0`), and cream is `AppTheme.CREAM` (`#fff8eb`).

## Approaches considered

1. **Calm storybook (A), picked.** Keep the painted art, soften it, and unify everything on top. This is the cheapest option and is mostly code.
2. Flat shapes (B): new flat art everywhere to match the monsters. This needs almost all the art redone.
3. Paper cut-out (C): torn-paper backgrounds with sticker-edged objects. This needs new backgrounds.

For the basket: spots on the ground (A1, picked) over flat boxes (A2) and Kisi-style pockets (A3). A1 is the calmest, and one spot works for every sorting rule (kind, colour, shape).

Rollout: shared parts across all games plus Animal Sorting first (picked), over the whole app at once.

## What changes

### 1. Softer game backgrounds (shared)

This covers every game background: `SoftBackdrop` when used behind a game, `MeadowBackdrop`, `StopGoBackdrop`, `SpaceBackdrop`, and the backdrops in the Memory and Pattern Train scenes.

- The picture is shown softly blurred, less saturated and lifted toward cream, as in mock A. Mock values: blur about 6 px at phone size, saturation about 55 %, a cream veil at about 45 %. Tune these on the tablet. Space keeps its night and is only dimmed and desaturated, with no cream veil, so it stays dark.
- My call: the backgrounds stop being "living". The swaying leaves, glints and cloud shadows go, because under a blur they only read as flicker, and a still background is calmer behind a task. The Adventure pages keep their life.
- How the blur is done is the builder's call, under one rule: it must stay cheap on a tablet. Pre-blurred copies of the pictures are fine, and so is a one-off blur into a texture. A per-frame multi-tap blur is not.
- The menus' `SoftBackdrop` (home, player picker) is not softened in this round.

### 2. Top bar (shared, all games)

- `BigButton.dress_top_bar` gives "?" and Home a flat look instead of the painted I-06/I-07 faces:
  - a cream circle (`AppTheme.CREAM`) with a slightly darker lip in the area colour at low opacity, as in mock A;
  - inside, a "?" glyph and a simple house drawn as a line icon, both in the area colour.
- The same size and corners as today, and the same behaviour: press bounce, disabled look and tooltip.
- `BigButton.home()` and `dress_round` as used by the menus stay as they are.

### 3. Progress (shared, all games)

- `ProgressDots` draws slim rounded bars, about 28 × 8 px at phone size and scaled the way the dots scale today. Each bar shows its step's state:

  | State | Look |
  |---|---|
  | empty | the area colour at about 22 % |
  | done | the full area colour |
  | tried (Memory) | the area colour at about 55 % (my call) |

- The fill pop and sparkle ring become a small, quick grow of the bar, with no gold. The class keeps its name and API (`setup`, `show_fraction`, `mark`, `steps_for`), so the games don't change.
- The bars need the game's area colour. The builder picks how it reaches them, for example set from the game's catalogue entry at setup.

### 4. Animal Sorting

- **The card** (`SortItemView`): a cream rounded square with a soft drop shadow and no frame, in place of G-05. The item's picture sits inside, as today. Dragging, grab scale and drop behave as today.
- **The spots** (`SortBasket`, which keeps its class name and signal for now):
  - a cream circle with a ring in the area colour about 6 px thick at phone size, the category's sign picture inside (`SortItemView.draw_item`, as today), and a soft oval shadow under it;
  - no sign board, no basket back or front and no wicker;
  - tapping a spot still sends the card there.
- **Landing:** a card dropped on the right spot flies to its centre, shrinks into it and is gone. The spot gives a small happy squash, so there's no pile to manage. A wrong spot sends the card gently back, as today.
- **Hint:** the hint sparkles (G-06) become a soft glow ring around the spot in `AppTheme.GLOW`, pulsing, to match the "no gloss" rule.
- **Kisi:** placed by the builder where it doesn't cover the card or the spots (the mock has Kisi beside the card).
- The code-drawn fallback without art follows the same look, so tests without the pictures still see cream spots.
- The G-02, G-03, G-04, G-05 and G-06 pictures stay in the repo for now; removing them can come later.

## Left to the builder

- How the blur is made and cached, within the cost rule above.
- Exact sizes, line widths and alphas, starting from the mock and then tuned.
- How the area colour reaches the progress bar and the top bar.
- Which tests to update and what new ones to add. At least: the spots draw without basket art, the bars use the area colour, and the top bar has no painted faces.

## Done when

- Every game shows the soft background, the flat top bar and the bars, with no layout regressions in tall or wide screens, in Hebrew or English.
- Animal Sorting plays fully with cards and spots, by drag and by tap, at every level.
- The test suite passes.
- Screenshots of all games are reviewed, and the user has tried it on the tablet.
