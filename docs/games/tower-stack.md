# Tower Stack
**Cognitive skill:** Planning moves ahead
**Family:** Planning (balloon in the sky)  ·  **Offered from:** the middle group up (`min_group`)
**Status:** Built (December 2026). Still needs testing with children.

## Gameplay
Make the balls on the poles look like the little picture. Tap a pole to lift its top ball, then tap another pole to put it there. The poles hold 3, 2 and 1 balls. After a few extra moves, the pole to move from glows.

Tower of London: three poles holding 3, 2 and 1 balls. A goal picture is chosen by breadth-first search at exactly `moves` moves from the start. Tap a pole to lift its top ball, then another to drop it. Right when solved within `moves + slack` moves; after a few extra moves the pole to move from glows.

A session is `rounds_per_session` rounds (at least `min_rounds` for shorter age groups) of `trials_per_round` trials, with a "Show me how" demo on first play and on "?". Built on `RoundGame` (see the [README](README.md#roundgame-the-shared-base-for-round-games)).

## Difficulty parameters (config Resource fields)
`tower_stack_config.tres` (`RoundGameConfig`), one field changes per step:

| Level | moves | slack |
|---|---|---|
| 1 | 1 | 1 |
| 2 | 2 | 1 |
| 3 | 2 | 0 |
| 4 | 3 | 1 |
| 5 | 3 | 0 |
| 6 | 4 | 1 |
| 7 | 4 | 0 |
| 8 | 5 | 1 |

## Adaptation rule
After each round, the Staircase moves one level up when the round's accuracy reaches `good_round_accuracy` (unless `PaceCheck` holds it for slow answers), and one down at `hard_round_accuracy` or below. Across sessions, the levels per age group are in `GameCatalog`.

## Metrics (GameResult fields)
Correct / incorrect trials, median reaction time, `helpRequests`, `hintsShown`, and error kinds: `extraMove`, `poleFull`.

## Files
`scenes/games/tower_stack/tower_stack.gd`, `.tscn`, `tower_stack_config.tres`; parent text in `GameGuide`.
