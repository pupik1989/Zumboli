# Switch Sort
**Cognitive skill:** Switching between rules
**Family:** Sorting (Animals)  ·  **Offered from:** the middle group up (`min_group`)
**Status:** Built (December 2026). Still needs testing with children.

## Gameplay
Each basket shows a card. A new card comes: in the colour game it goes to the basket with the same colour, in the shape game to the basket with the same shape. The picture above the card shows which game it is. Drag the card to its place, or tap the place; a card let go in the open goes back.

Cards (the painted shape cards `G-K-<colour>-<shape>`, the same as Animal Sorting's) go into woven baskets (G-02/G-03) that each hold one shape; without the pictures, shapes drawn by `ShapePainter`. `rule`: `color`, `shape`, `switch` (the rule changes every `every` cards: `(n / every) % 2`), or `mixed` (random rule per card). A rule cue above the card shows the current game. Wrong sorts are named by the rule the child actually used.

A session is `session_count` rounds (at least `session_min` for shorter age groups) of `trials_per_round` trials, with a "Show me how" demo on first play and on "?". Built on `RoundGame` (see the [README](README.md#roundgame-the-shared-base-for-round-games)).

## Difficulty parameters (config Resource fields)
`switch_sort_config.tres` (`RoundGameConfig`), one field changes per step:

| Level | rule | every | baskets |
|---|---|---|---|
| 1 | color | 0 | 2 |
| 2 | shape | 0 | 2 |
| 3 | switch | 3 | 2 |
| 4 | switch | 2 | 2 |
| 5 | mixed | 0 | 2 |
| 6 | mixed | 0 | 3 |

## Adaptation rule
After each round, the Staircase moves one level up when the round's accuracy reaches `good_round_accuracy` (unless `PaceCheck` holds it for slow answers), and one down at `hard_round_accuracy` or below. Across sessions, the levels per age group are in `GameCatalog`.

## Metrics (GameResult fields)
Correct / incorrect trials, median reaction time, `helpRequests`, `hintsShown`, and error kinds: `sortedByColor`, `sortedByShape`.

## Files
`scenes/games/switch_sort/switch_sort.gd`, `.tscn`, `switch_sort_config.tres`; parent text in `GameGuide`.
