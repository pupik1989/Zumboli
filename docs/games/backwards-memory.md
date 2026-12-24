# Backwards Memory
**Cognitive skill:** Working memory: remembering and turning around
**Family:** Memory  ·  **Offered from:** the middle group up (`min_group`)
**Status:** Built (December 2026). Still needs testing with children.

## Gameplay
1. Six large tiles, each with its own colour, shape and musical note (a pentatonic scale, so any order sounds pleasant).
2. **First play only:** a demo. A length-2 sequence lights up, then a drawn finger taps it backwards. It is never recorded. "?" shows it again: during the child's turn the round is dropped uncounted; during feedback the demo comes before the next round.
3. **"Watch!":** tiles light up one after another, each with its note; never the same tile twice in a row. Taps are ignored.
4. **"Backwards!":** the child taps them back, the last one first.
5. "Great job!" or "Nice try!", and a progress dot per round.
6. **After a wrong round, "Look again!":** the same sequence once more, slower (`replay_slowdown` 1.3×). Not scored; skipped when "?" was pressed; `replay_after_miss` turns it off.
7. The summary says "You remembered N in a row!".

## Difficulty parameters (config Resource fields)
`MemoryConfig` (`memory_config.gd`), values in `backwards_memory_config.tres`:

| Field | Value | Meaning |
|---|---|---|
| `min_length` / `max_length` | 2 / 6 | Sequence length limits; start lengths and comfortable ranges per age group are in `GameCatalog` |
| `session_count` / `session_min` | 3 / 3 | Rounds per session |
| `tile_count` / `columns` | 6 / 3 | Board |
| `show_time` / `gap_time` | 0.7 s / 0.35 s | Time lit, and pause between tiles (times the age group's pace) |
| `up_after_correct` / `down_after_wrong` | 2 / 1 | Rounds in a row before the length changes |
| `slow_tap_ms` / `max_rt_variation` | 2500 ms / 0.6 | Pace check |
| `demo_length` | 2 | Sequence length in the demo |

## Adaptation rule
Sequence length is the level, driven by `Staircase`: +1 after 2 correct rounds in a row, −1 after a wrong one. The step up waits if the gaps between taps were slow or very uneven (see [adaptive difficulty](../04-adaptive-difficulty.md)).

## Metrics (GameResult fields)
`maxLevelReached`, `correctAnswers`, `incorrectAnswers`, `totalTrials`, `durationSeconds`, `averageReactionTimeMs` (time between taps). Error kinds: `wrongOrder`, `notInSequence`, `brokeAtStep<n>`.

## Files
In `scenes/games/memory/`: `backwards_memory.tscn` / `.gd`, `memory_config.gd`, `backwards_memory_config.tres`, `memory_tile.gd`.
