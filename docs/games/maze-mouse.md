# Maze Mouse
**Cognitive skill:** Planning a way
**Family:** Planning (balloon in the sky)
**Status:** Built (December 2026). Still needs testing with children.

## Gameplay
Draw the way from the mouse to the cheese with a finger, through the open paths. When the way reaches the cheese, the mouse runs it in one smooth go: around rounded corners, turned the way it runs, with a little hop per square. Squares off the way are counted, so it pays to look first.

A `columns` × `rows` maze (depth-first generated, one solution found by breadth-first search). The child drags (or taps cell by cell) a path from the mouse through open walls; when it reaches the cheese, the mouse walks it along a `Curve2D` through the squares' centres with rounded corners (`MazeView.rounded()`), eased in and out; the drawn trail uses the same curve. A trial is right when no more than `allow` squares off the solution were drawn.

A session is `session_count` rounds (at least `session_min` for shorter age groups) of `trials_per_round` trials, with a "Show me how" demo on first play and on "?". Built on `RoundGame` (see the [README](README.md#roundgame-the-shared-base-for-round-games)).

The look: pale, quiet ground and darker hedges, so the ways stand out. All the walls are drawn in code as one leafy hedge (`MazeGround`, once per maze), so corners and crossings join; the trail is a soft peach band with paw prints (L-24). The old grass and hedge pictures (L-22, L-23) are in `assets/art/_alternates/old_maze/`.

## Difficulty parameters (config Resource fields)
`maze_mouse_config.tres` (`RoundGameConfig`), one field changes per step:

| Level | columns | rows | allow |
|---|---|---|---|
| 1 | 3 | 3 | 1 |
| 2 | 3 | 4 | 1 |
| 3 | 4 | 4 | 1 |
| 4 | 4 | 5 | 1 |
| 5 | 5 | 5 | 2 |
| 6 | 5 | 6 | 2 |
| 7 | 6 | 6 | 2 |
| 8 | 6 | 7 | 3 |

## Adaptation rule
After each round, the Staircase moves one level up when the round's accuracy reaches `good_round_accuracy` (unless `PaceCheck` holds it for slow answers), and one down at `hard_round_accuracy` or below. Across sessions, the levels per age group are in `GameCatalog`.

## Metrics (GameResult fields)
Correct / incorrect trials, median reaction time, `helpRequests`, `hintsShown`, and error kinds: `deadEnd`.

## Files
`scenes/games/maze_mouse/maze_mouse.gd`, `.tscn`, `maze_mouse_config.tres`; parent text in `GameGuide`.
