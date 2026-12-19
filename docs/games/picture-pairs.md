# Picture Pairs
**Cognitive skill:** Remembering where things are
**Family:** Memory
**Status:** Built (December 2026). Still needs testing with children.

## Gameplay
Cards lie face down. Turn two: if they match, they stay up; if not, they turn back. Find all the pairs. On the first levels the child may peek at all the cards first.

One board per trial: `pairs` pairs face down in `columns` columns; on early levels all cards are shown for `peek` seconds first. A board counts as right when the misses are no more than the number of pairs.

A session is `rounds_per_session` rounds (at least `min_rounds` for shorter age groups) of `trials_per_round` trials, with a "Show me how" demo on first play and on "?". Built on `RoundGame` (see the [README](README.md#roundgame-the-shared-base-for-round-games)).

## Difficulty parameters (config Resource fields)
`picture_pairs_config.tres` (`RoundGameConfig`), one field changes per step:

| Level | pairs | columns | peek |
|---|---|---|---|
| 1 | 2 | 2 | 2.0 |
| 2 | 3 | 3 | 2.0 |
| 3 | 3 | 3 | 0.0 |
| 4 | 4 | 4 | 0.0 |
| 5 | 5 | 4 | 0.0 |
| 6 | 6 | 4 | 0.0 |
| 7 | 8 | 4 | 0.0 |

## Adaptation rule
After each round, the Staircase moves one level up when the round's accuracy reaches `good_round_accuracy` (unless `PaceCheck` holds it for slow answers), and one down at `hard_round_accuracy` or below. Across sessions, the levels per age group are in `GameCatalog`.

## Metrics (GameResult fields)
Correct / incorrect trials, median reaction time, `helpRequests`, `hintsShown`, and error kinds: `noMatch`.

## Files
`scenes/games/picture_pairs/picture_pairs.gd`, `.tscn`, `picture_pairs_config.tres`; parent text in `GameGuide`.
