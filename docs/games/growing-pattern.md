# Growing Pattern
**Cognitive skill:** Number patterns
**Family:** Patterns (train in the sky)
**Status:** Built (December 2026). Still needs testing with children.

## Gameplay
Flower plants grow (or shrink) by the same number of flowers: 1, 2, 3… Tap the plant that comes next. After two wrong tries, the right one glows.

`shown` flower plants growing from `start` by `step` flowers (negative steps shrink); the child picks the next plant from `choices`. After 2 wrong tries the right plant glows. Each plant is a stem drawn in code from the painted pot (L-43), with its painted flowers (L-44; Twemoji 🌸 if the picture is missing) left and right in turn so they can be counted; every plant uses the same height per flower, so a plant with more flowers is taller. Every plant, in the row and among the answers, stands on a cream card of the same size, so equal plants look equal; the lowest flower is always clear of the pot. The empty place is outlined in the area colour with a flat "?" (`Art.draw_question`, shared with the Pattern Train).

A session is `session_count` rounds (at least `session_min` for shorter age groups) of `trials_per_round` trials, with a "Show me how" demo on first play and on "?". Built on `RoundGame` (see the [README](README.md#roundgame-the-shared-base-for-round-games)).

## Difficulty parameters (config Resource fields)
`growing_pattern_config.tres` (`RoundGameConfig`), one field changes per step:

| Level | start | step | shown | choices |
|---|---|---|---|---|
| 1 | 1 | 1 | 3 | 3 |
| 2 | 2 | 1 | 3 | 3 |
| 3 | 5 | -1 | 3 | 3 |
| 4 | 1 | 2 | 3 | 3 |
| 5 | 2 | 2 | 3 | 4 |
| 6 | 9 | -2 | 3 | 4 |
| 7 | 1 | 3 | 3 | 4 |
| 8 | 10 | -3 | 3 | 4 |

## Adaptation rule
After each round, the Staircase moves one level up when the round's accuracy reaches `good_round_accuracy` (unless `PaceCheck` holds it for slow answers), and one down at `hard_round_accuracy` or below. Across sessions, the levels per age group are in `GameCatalog`.

## Metrics (GameResult fields)
Correct / incorrect trials, median reaction time, `helpRequests`, `hintsShown`, and error kinds: `sameAsLast`, `wrongStep`.

## Files
`scenes/games/growing_pattern/growing_pattern.gd`, `.tscn`, `growing_pattern_config.tres`; parent text in `GameGuide`.
