# Sound Stop
**Cognitive skill:** Listening and stopping
**Family:** Stopping (Stop & Go)  ·  **Offered from:** the middle group up (`min_group`)
**Status:** Built (December 2026), a form of [Stop & Go](stop-and-go.md). Still needs testing with children.

## Gameplay
Each light rings as it appears: a bell means tap, a drum means don't tap. On the first levels the light also shows a bell or a drum.

It runs the Stop & Go script with its own `game_id` and config: `rule = SOUNDS`: each light plays a high bell (tap) or a low drum (don't tap), from `ToneBank.high_bell()` / `low_drum()`. Early levels also show a bell or drum picture; from the middle levels only the sound tells.

## Difficulty parameters (config Resource fields)
`scenes/games/sound_stop/sound_stop_config.tres`, a 10-level ladder in the Stop & Go format. Lights come sooner, there are more drums, the light stays for less time, and from the middle levels the pictures go away, so only the sound tells.

## Adaptation rule
As in [Stop & Go](stop-and-go.md#adaptation-rule).

## Metrics (GameResult fields)
As in Stop & Go; error kinds: `tapStop`.

## Files
`scenes/games/sound_stop/sound_stop.tscn`, `sound_stop_config.tres` (script `scenes/games/stop_and_go/stop_and_go.gd`).
