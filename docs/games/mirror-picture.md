# Mirror Picture
**Cognitive skill:** Symmetry and space
**Family:** Patterns (train in the sky)
**Status:** Built (December 2026). Still needs testing with children.

## Gameplay
A grid has a mirror line down the middle. Colour the squares on the right so the picture is the same as the left, as in a mirror. After two wrong taps, a right square glows.

A grid of `rows` rows and `half` columns per side, split by a mirror line. `cells` squares are filled on the left; the child taps the mirrored squares on the right. A wrong tap wobbles; after 2 wrong taps one right square glows. A picture counts as right only with no wrong taps. Every square is the same flat rounded tile on a darker lip, drawn in code: cream when empty, the round's colour when filled (`_tile()` in `mirror_picture.gd`; the filled state is the card's `filled` meta). The mirror line down the middle is a round-ended line in the area's colour (`MirrorLine`). The old painted tile and mirror strip (L-52, L-50) are in `assets/art/_alternates/old_mirror/`.

A session is `session_count` rounds (at least `session_min` for shorter age groups) of `trials_per_round` trials, with a "Show me how" demo on first play and on "?". Built on `RoundGame` (see the [README](README.md#roundgame-the-shared-base-for-round-games)).

## Difficulty parameters (config Resource fields)
`mirror_picture_config.tres` (`RoundGameConfig`), one field changes per step:

| Level | rows | half | cells |
|---|---|---|---|
| 1 | 2 | 1 | 1 |
| 2 | 2 | 2 | 2 |
| 3 | 3 | 2 | 2 |
| 4 | 3 | 2 | 3 |
| 5 | 3 | 3 | 3 |
| 6 | 4 | 3 | 4 |
| 7 | 4 | 3 | 5 |
| 8 | 4 | 4 | 6 |

## Adaptation rule
After each round, the Staircase moves one level up when the round's accuracy reaches `good_round_accuracy` (unless `PaceCheck` holds it for slow answers), and one down at `hard_round_accuracy` or below. Across sessions, the levels per age group are in `GameCatalog`.

## Metrics (GameResult fields)
Correct / incorrect trials, median reaction time, `helpRequests`, `hintsShown`, and error kinds: `notMirrored`.

## Files
`scenes/games/mirror_picture/mirror_picture.gd`, `.tscn`, `mirror_picture_config.tres`; parent text in `GameGuide`.
