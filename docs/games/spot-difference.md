# Spot the Difference
**Cognitive skill:** Comparing two pictures
**Family:** Attention (Space)
**Status:** Built (December 2026). Still needs testing with children.

## Gameplay
Two pictures look the same, but a few things are different: something changed or is gone. Tap each difference in either picture. Each one found shows big in a magnifying glass for a moment. After three wrong taps in a row, one difference glows and the magnifying glass hovers over it.

Two panels with the same pictures; `diffs` of them are *gone* or *changed* in the right panel. A tap in either panel on a difference rings it in both. A trial is right when all differences are found with no more wrong taps than differences; after 3 wrong taps in a row one difference glows and the magnifier (L-12) hovers over it in the top panel until it is found. A found difference is shown big in the magnifier for 0.7 s. Without the picture, only the rings and the glow show.

Both pictures have the same plain scene, drawn in code (`Scenery`: sky, two pale hills, a cream frame), so the only differences are the ones to find. Each thing has its own space in the picture, as big as the number of things allows, and is moved about inside it, so things never overlap.

A session is `session_count` rounds (at least `session_min` for shorter age groups) of `trials_per_round` trials, with a "Show me how" demo on first play and on "?". Built on `RoundGame` (see the [README](README.md#roundgame-the-shared-base-for-round-games)).

## Difficulty parameters (config Resource fields)
`spot_difference_config.tres` (`RoundGameConfig`), one field changes per step:

| Level | items | diffs |
|---|---|---|
| 1 | 4 | 1 |
| 2 | 5 | 1 |
| 3 | 6 | 2 |
| 4 | 7 | 2 |
| 5 | 8 | 2 |
| 6 | 8 | 3 |
| 7 | 10 | 3 |

## Adaptation rule
After each round, the Staircase moves one level up when the round's accuracy reaches `good_round_accuracy` (unless `PaceCheck` holds it for slow answers), and one down at `hard_round_accuracy` or below. Across sessions, the levels per age group are in `GameCatalog`.

## Metrics (GameResult fields)
Correct / incorrect trials, median reaction time, `helpRequests`, `hintsShown`, and error kinds: `notDifferent`.

## Files
`scenes/games/spot_difference/spot_difference.gd`, `.tscn`, `spot_difference_config.tres`; parent text in `GameGuide`.
