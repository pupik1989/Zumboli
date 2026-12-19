# Odd One Out
**Cognitive skill:** Looking carefully
**Family:** Attention (Space)
**Status:** Built (December 2026). Still needs testing with children.

## Gameplay
All the cards look the same except one. Tap the one that is different. After two wrong tries it glows.

`kind` goes colour → shape → picture (a look-alike from the same set) → mirror (the same picture flipped). First-try taps are scored; after 2 wrong tries the odd card glows and Googi, the guide monster (`HintGuide`), slides in beside it on the side with more room, points at it for a few seconds and slides away (sooner if the child taps it). Googi never blocks taps.

A session is `rounds_per_session` rounds (at least `min_rounds` for shorter age groups) of `trials_per_round` trials, with a "Show me how" demo on first play and on "?". Built on `RoundGame` (see the [README](README.md#roundgame-the-shared-base-for-round-games)).

## Difficulty parameters (config Resource fields)
`odd_one_out_config.tres` (`RoundGameConfig`), one field changes per step:

| Level | count | columns | kind |
|---|---|---|---|
| 1 | 4 | 2 | color |
| 2 | 6 | 3 | color |
| 3 | 6 | 3 | shape |
| 4 | 9 | 3 | shape |
| 5 | 9 | 3 | picture |
| 6 | 12 | 4 | picture |
| 7 | 9 | 3 | mirror |
| 8 | 12 | 4 | mirror |

## Adaptation rule
After each round, the Staircase moves one level up when the round's accuracy reaches `good_round_accuracy` (unless `PaceCheck` holds it for slow answers), and one down at `hard_round_accuracy` or below. Across sessions, the levels per age group are in `GameCatalog`.

## Metrics (GameResult fields)
Correct / incorrect trials, median reaction time, `helpRequests`, `hintsShown`, and error kinds: `sameAsOthers`.

## Files
`scenes/games/odd_one_out/odd_one_out.gd`, `.tscn`, `odd_one_out_config.tres`; parent text in `GameGuide`.
