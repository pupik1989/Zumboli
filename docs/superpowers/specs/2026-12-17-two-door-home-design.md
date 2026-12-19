# Two-door home screen — design (short)

## Why
The home island mixes two ways to play on one screen: the game areas ("pick a game yourself") and the
trail flag in the middle ("follow the Adventure path"). The owner wants the two side by side as equal,
clearly separate choices, with the child picking one.

## Goals / non-goals
- Goal: the home screen offers exactly two choices, **Adventure** (the path) and **Games** (the island).
- Goal: pre-readers can choose alone: big pictures, a short word under each (home-page text stays).
- Non-goal: changing the path, the games, the island art, or the old free-play list (stays unreached).
- Anti-goal: hiding either way behind the other, or any extra step beyond one tap per door.

## Approaches (picked: 1)
1. **Two-door home** (picked): a new home with two huge picture doors; Games opens today's island
   without the trail flag. Clearest for pre-readers and reuses the island; costs one extra tap.
2. Island stays home, flag replaced by a separate Adventure button on the bottom edge: no extra tap,
   but still one busy, mixed screen.
3. Two doors with a plain game list instead of the island: simplest, but loses the island and is
   harder for non-readers.

## Design
- **Home (doors) screen** = what `main_menu` does today (first-setup redirect, "Who's playing?",
  avatar button top-left, Parents hold-gate top-right, the "Time for a break!" cover), but its body is
  two big picture buttons side by side (stacked on a tall phone if they don't fit):
  - Adventure: `assets/art/menu/C-01_adventure_map.png` (scroll map), word "Adventure" → path.
  - Games: `assets/art/menu/C-02_free_play_blocks.png` (toy blocks), word "Games" → island.
  - Each door breathes gently (Juice) and bounces on press; no speech on tap.
- **Island (games) screen**: today's `HomeMap`, with the `ADVENTURE` area removed. The painted
  flag/sign stays as scenery; a tap on it does nothing (it is not handed to the nearest area). Top bar:
  the round Home button (back to the doors). Family areas and the Adventures castle work as today.
- **Going back**: a game's Home returns to the screen it came from (island for family games, path for
  path games, as today). Path Home → doors. Island Home → doors. Android Back: island/path → doors;
  doors → close the app.
- Hebrew: the doors row follows the app's language (Adventure on the right in Hebrew).

## Left to the builder
- Whether the doors screen is the existing `main_menu.tscn` reworked and the island moves to a new
  `scenes/games_island.tscn`, or the reverse (keep `return_scene` paths consistent either way).
- Door sizes and spacing; update `docs/03-ux.md` (Home screen, Free play, Back) to match.
- Tests: doors open the right scenes; the island has no Adventure area; Back/Home routes above.
