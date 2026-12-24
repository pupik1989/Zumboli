# Pattern Train

**Cognitive skill:** Pattern recognition ("what comes next?"), with thinking ahead and comparing across a row
**Status:** Built (fifth playable game, from the [Matific review](../matific-review.md), suggestion 6), with drag-or-tap answers, sound, spoken prompts, a first-play demo and a 10-level ladder. Still needs testing with children.

## Gameplay

A chunky toy train (a lime green engine at the left, facing left, and plain wooden wagons) drives in from the right along a track on the grass. The wagons all look the same on purpose: coloured ones would read as a second pattern. The whole train always fits on the screen. Its wagons carry big pictures in a repeating pattern, for example dog, car, dog, car, and one wagon is empty and shows **?**. Below, on the grass, there are 2 to 4 picture cards.

- **Drag the right card into the empty wagon, or just tap the card.** A card let go within 24 px of where it rests counts as a tap. The card hops into the wagon, then every wagon jumps in turn while its picture's note plays. Each picture of the pattern has its own note, so A B A B can be heard as well as seen. A chime plays and the train drives away to the left. The next train comes in.
- **Wrong card:** it wobbles back with a soft "boop", and the child tries again. After 2 wrong tries on the same train, the wagons that carry the right picture glow and pulse (the hint: "it was here before"). Every train ends up complete. There is no punishment.
- **Dropping a card in the open** (not on the empty wagon) just glides it back. Nothing is scored.
- There are no timeouts and no time pressure.

How a session works:
1. **First play only: "Show me how" demo.** A train comes in ("Look at the train. What comes next?"), a finger drags the right card into the empty wagon, the wagons sing, and the voice says "Your turn!". Nothing in the demo is recorded. The flag `pattern-train.demo-seen` is saved.
2. **Rounds:** a session is 3 rounds of 4 trains (Little: 2 rounds). Each round starts with "What comes next?".
3. A row of dots at the top fills as trains are finished. It shows how far along the session is, not a timer.
4. The summary says "You finished N trains!", with Play again and Home buttons. There is no score to beat.

**"?" button:** during play, it puts the current train away, plays the demo with a new train, then brings the same train back. If the train already had a wrong first try, that miss stays counted once.

**How a train is built** (`PatternPuzzle.make()`, pure and tested on its own):
- Each letter of the level's unit (A, B, C, D) gets a picture from a **different category** of the level's set, so the kinds are easy to tell apart.
- The train shows the unit repeated, starting at a random place in the unit (so the answer isn't always "A"). It has between unit length + 2 and `max_wagons` (6) wagons, so the pictures stay big enough to see.
- The empty wagon is the last one, or, at the top level, somewhere in the middle, always with at least one whole unit before it.
- The cards are the pattern's own pictures first (the right one is always among them), then pictures from other categories, shuffled.

**Pictures:** the Animal Sorting category sets (`colours` and `things`), so their painted cards and Twemoji are reused. The train is painted in three pieces: L-40c (engine), L-41c (wagon) and L-45 (the wheel, turned in code). `tools/build_train_pictures.py` builds the island map's train (C-62) and the game's icon (C-08) from the same pieces.

## Difficulty parameters

`PatternConfig` (`pattern_config.gd` / `.tres`) is a `RoundGameConfig` with a **ladder of 10 levels** (`unit`, `item_set`, `choices`, `gap_at_end`). Each level changes exactly one field from the level below (a smoke test checks this).

| Level | Unit | Pictures | Cards | Empty wagon | Changed |
|---|---|---|---|---|---|
| 1 | A B | colours | 2 | end | start |
| 2 | A B | things | 2 | end | pictures |
| 3 | A B | things | 3 | end | cards (one not in the pattern) |
| 4 | A A B | things | 3 | end | unit |
| 5 | A B B | things | 3 | end | unit |
| 6 | A B C | things | 3 | end | unit |
| 7 | A B C | things | 4 | end | cards |
| 8 | A A B B | things | 4 | end | unit |
| 9 | A B C D | things | 4 | end | unit |
| 10 | A B C D | things | 4 | middle | empty wagon |

Other fields:

| Field | Default | Meaning |
|---|---|---|
| `session_count` | 3 | Rounds per session (Little: 2) |
| `trials_per_round` | 3 | Trains in one round (the adaptation block) |
| `good_round_accuracy` / `hard_round_accuracy` | 0.75 / 0.5 | First-try share for a good / hard round |
| `up_after_good_rounds` / `down_after_hard_rounds` | 1 / 1 | Rounds in a row before the level moves |
| `hint_after_wrong` | 2 | Wrong tries on one train before the glow hint |
| `slow_rt_ms` | 0 (off) | Pace check: it needs at least 4 answers to judge, and a round has 3 |
| `max_rt_variation` | 0 (off) | Dragging times vary naturally |
| `max_wagons` | 6 | Most wagons on a train |
| `card_size` | 170 | Card size in px (smaller when 4 cards don't fit) |

Per age group (`GameCatalog`): levels 1–10, start 1 / 2 / 4, comfortable top 6 / 8 / 10 (Little / Middle / Big).

## Adaptation rule

Per round of 3 trains, using first tries only: all 3 right (75% or more) moves the level up; fewer than 2 right moves it down; 2 right keeps it. The `AbilityEngine` picks the start level across sessions, as in the other games.

## Metrics (GameResult fields)

| Metric | Field |
|---|---|
| Trains right / wrong on the first try | `correctAnswers` / `incorrectAnswers` (`totalTrials` = trains finished) |
| Time from the cards appearing to the first choice | `averageReactionTimeMs`, `reactionTimeSdMs` |
| "?" presses | `helpRequests` |
| Glow hints | `hintsShown` |
| Kinds of mistakes (every wrong try) | `errorTypes`: `repeatedLast` (the picture just before the empty wagon again), `wrongFromPattern` (another picture of the pattern), `notInPattern` (a picture not in the pattern) |

## Files
- `scenes/games/pattern_train/pattern_train.tscn` / `.gd`: the game.
- `pattern_puzzle.gd`: builds a train and names a mistake's kind (pure).
- `train_view.gd`: the drawn train (rail, locomotive, wagons, "?", hops, the glow hint, driving in and away).
- `pattern_config.gd` / `.tres`, `pattern_level.gd`: the ladder and the tunable numbers.
- Runs on `RoundGame`; a train is one trial, and "?" brings the same train back.
- Reuses `SortItemView` (cards), the sorting category sets and the meadow picture (`background_art`) from Animal Sorting.
- Home map: a little train on a cloud in the band of sky above the island (see [UX](../03-ux.md)).
