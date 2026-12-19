# What's Missing?
**Cognitive skill:** Remembering what you saw
**Family:** Memory
**Status:** Built (December 2026). Still needs testing with children.

## Gameplay
Look at the pictures. The cards turn over and one picture goes away. Which one? Tap it among the cards below. After one wrong try, the right card glows.

`items` pictures are shown for `look` seconds, turn over, and one is taken away; the child picks it from `choices` cards. Only the first try is scored; after one wrong try the right card glows.

A session is `rounds_per_session` rounds (at least `min_rounds` for shorter age groups) of `trials_per_round` trials, with a "Show me how" demo on first play and on "?". Built on `RoundGame` (see the [README](README.md#roundgame-the-shared-base-for-round-games)).

## Difficulty parameters (config Resource fields)
`whats_missing_config.tres` (`RoundGameConfig`), one field changes per step:

| Level | items | look | choices |
|---|---|---|---|
| 1 | 3 | 4.0 | 3 |
| 2 | 4 | 4.0 | 3 |
| 3 | 4 | 3.0 | 3 |
| 4 | 5 | 3.0 | 3 |
| 5 | 5 | 3.0 | 4 |
| 6 | 6 | 3.0 | 4 |
| 7 | 6 | 2.5 | 4 |
| 8 | 7 | 2.5 | 4 |

## Adaptation rule
After each round, the Staircase moves one level up when the round's accuracy reaches `good_round_accuracy` (unless `PaceCheck` holds it for slow answers), and one down at `hard_round_accuracy` or below. Across sessions, the levels per age group are in `GameCatalog`.

## Metrics (GameResult fields)
Correct / incorrect trials, median reaction time, `helpRequests`, `hintsShown`, and error kinds: `wrongPicture`, `wrongAgain`.

## Files
`scenes/games/whats_missing/whats_missing.gd`, `.tscn`, `whats_missing_config.tres`; parent text in `GameGuide`.
