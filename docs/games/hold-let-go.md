# Hold & Let Go
**Cognitive skill:** Stopping an action
**Family:** Stopping (Stop & Go)
**Status:** Built (December 2026). Still needs testing with children.

## Gameplay
Press and hold the big button: it glows green. When it turns red, let go. On higher levels it may flash yellow first: keep holding.

Hold the pad (green). After a random wait between `hold_min` and `hold_max` seconds it turns red; letting go within `window` seconds is right. With chance `fake` it flashes yellow first, which must be held through. The reaction time is measured from red.

The button is flat and drawn in code (`HoldPad`): a round face on a lip it sinks into while held. At rest it is cream with a rim in the area's orange, never solid orange, which would sit between the yellow and red signals; green, yellow and red are the only full colours it shows. Each signal also has a symbol, so it never depends on colour alone: arrow down (green, keep pressing), three dots (yellow, wait), arrow up on a stop-sign shape (red, let go). It sits on the top edge, where the finger holding the button does not cover it. The old glossy button (L-01, L-02) is in `assets/art/_alternates/old_hold_button/`.

A session is `session_count` rounds (at least `session_min` for shorter age groups) of `trials_per_round` trials, with a "Show me how" demo on first play and on "?". Built on `RoundGame` (see the [README](README.md#roundgame-the-shared-base-for-round-games)).

## Difficulty parameters (config Resource fields)
`hold_let_go_config.tres` (`RoundGameConfig`), one field changes per step:

| Level | window | hold_min | hold_max | fake |
|---|---|---|---|---|
| 1 | 1.8 | 1.5 | 3.0 | 0.0 |
| 2 | 1.6 | 1.5 | 3.0 | 0.0 |
| 3 | 1.6 | 1.5 | 4.0 | 0.0 |
| 4 | 1.4 | 1.5 | 4.0 | 0.0 |
| 5 | 1.4 | 1.5 | 4.0 | 0.25 |
| 6 | 1.2 | 1.5 | 4.0 | 0.25 |
| 7 | 1.2 | 1.0 | 4.0 | 0.25 |
| 8 | 1.2 | 1.0 | 4.0 | 0.4 |
| 9 | 1.0 | 1.0 | 4.0 | 0.4 |
| 10 | 0.85 | 1.0 | 4.0 | 0.4 |

## Adaptation rule
After each round, the Staircase moves one level up when the round's accuracy reaches `good_round_accuracy` (unless `PaceCheck` holds it for slow answers), and one down at `hard_round_accuracy` or below. Across sessions, the levels per age group are in `GameCatalog`.

## Metrics (GameResult fields)
Correct / incorrect trials, median reaction time, `helpRequests`, `hintsShown`, and error kinds: `letGoEarly`, `letGoOnYellow`, `heldTooLong`.

## Files
`scenes/games/hold_let_go/hold_let_go.gd`, `.tscn`, `hold_let_go_config.tres`; parent text in `GameGuide`.
