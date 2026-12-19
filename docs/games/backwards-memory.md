# Backwards Memory
**Cognitive skill:** Remembering and turning around
**Family:** Memory  ·  **Offered from:** the middle group up (`min_group`)
**Status:** Built (December 2026), a form of [Memory Challenge](memory-challenge.md). Still needs testing with children.

## Gameplay
Tiles light up one after another, as in Memory Challenge. Then the child taps them backwards: the last one first.

It runs the Memory Challenge script with its own `game_id` and config: `reverse = true`: the tiles light up as usual, then are tapped last first. Sequence length 2 to `max_length` 6.

## Difficulty parameters (config Resource fields)
`scenes/games/backwards_memory/backwards_memory_config.tres`, a 10-level ladder in the Memory Challenge format. The sequence gets one tile longer, from 2 up to 6.

## Adaptation rule
As in [Memory Challenge](memory-challenge.md#adaptation-rule).

## Metrics (GameResult fields)
As in Memory Challenge; error kinds: `wrongOrder`, `notInSequence`.

## Files
`scenes/games/backwards_memory/backwards_memory.tscn`, `backwards_memory_config.tres` (script `scenes/games/memory/memory_challenge.gd`).
