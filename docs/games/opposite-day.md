# Opposite Day
**Cognitive skill:** Switching a rule
**Family:** Stopping (Stop & Go)  ·  **Offered from:** the middle group up (`min_group`)
**Status:** Built (December 2026), a form of [Stop & Go](stop-and-go.md). Still needs testing with children.

## Gameplay
It's silly day: a red light means tap and a green light means stop. The picture above the lights shows the rule.

It runs the Stop & Go script with its own `game_id` and config: `rule = OPPOSITE`: red means tap, green means stop. The rule hint shows the silly-day icon.

## Difficulty parameters (config Resource fields)
`scenes/games/opposite_day/opposite_day_config.tres`, a 10-level ladder in the Stop & Go format. Lights come sooner and stay for less time, and more of them are green (don't tap).

## Adaptation rule
As in [Stop & Go](stop-and-go.md#adaptation-rule).

## Metrics (GameResult fields)
As in Stop & Go; error kinds: `tapStop`.

## Files
`scenes/games/opposite_day/opposite_day.tscn`, `opposite_day_config.tres` (script `scenes/games/stop_and_go/stop_and_go.gd`).
