# Freeze Animals
**Cognitive skill:** Stopping a quick tap
**Family:** Stopping (Stop & Go)
**Status:** Built (December 2026), a form of [Stop & Go](stop-and-go.md). Still needs testing with children.

## Gameplay
Animals pop up all over the field: tap each one. One is asleep: leave it to sleep.

It runs the Stop & Go script with its own `game_id` and config: `rule = ANIMALS`: animals pop up at random places; one is asleep (a sleepy face, or on top levels the same animal dimmed). Tap the awake ones, leave the sleeping one.

## Difficulty parameters (config Resource fields)
`scenes/games/freeze_animals/freeze_animals_config.tres`, a 10-level ladder in the Stop & Go format. Animals come sooner and can be tapped for less time, more of them are asleep, and on the top levels the sleeping one is the same animal, only dimmed, instead of a sleepy face.

## Adaptation rule
As in [Stop & Go](stop-and-go.md#adaptation-rule).

## Metrics (GameResult fields)
As in Stop & Go; error kinds: `tapStop`.

## Files
`scenes/games/freeze_animals/freeze_animals.tscn`, `freeze_animals_config.tres` (script `scenes/games/stop_and_go/stop_and_go.gd`).
