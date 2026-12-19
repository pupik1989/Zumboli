# Garden Row
**Cognitive skill:** Thinking ahead
**Family:** Adventures (castle by the bridge)
**Status:** Built (December 2026). Still needs testing with children.

## Gameplay
The child and a friendly fox take turns planting in a garden bed: the child plants sunflowers, the fox plants mushrooms. Whoever first gets `row` in a line (across, down or diagonal) wins; a full bed is a draw. Who starts changes every game. The fox thinks for a moment (it tilts its head), cheers when it makes a row and waves after every game. On the lower levels, when the fox could make a row next, the patch that blocks it glows at once ("Look! The fox could make a row."); higher up the glow waits 4 seconds.

`GardenBoard` holds the rules (`side`×`side` cells, `winner`, `winning_moves`); `GardenFox.choose()` picks the fox's move by its `skill` (1 random; 2 takes a win; 3 also blocks; 4 also makes forks; 5 also stops the child's forks). The fox misses a key move 1 time in 5, and plays a friendly move (centre, or next to its own plants) otherwise, so it stays beatable: at the top level a simple win-or-block player still wins or draws about a quarter of games. A game counts as right when the child wins or draws.

A session is `rounds_per_session` games (at least `min_rounds` for shorter age groups), one per round, with a "Show me how" demo on first play and on "?". Built on `RoundGame` (see the [README](README.md#roundgame-the-shared-base-for-round-games)).

## Difficulty parameters (config Resource fields)
`garden_row_config.tres` (`RoundGameConfig`):

| Level | side | row | skill |
|---|---|---|---|
| 1 | 3 | 3 | 1 |
| 2 | 3 | 3 | 2 |
| 3 | 3 | 3 | 3 |
| 4 | 4 | 3 | 3 |
| 5 | 4 | 3 | 4 |
| 6 | 5 | 4 | 4 |
| 7 | 5 | 4 | 5 |

## Adaptation rule
The Staircase moves after each game, as in the other round games. Across sessions, the levels per age group are in `GameCatalog` (start 1/2/3, comfortable top 4/6/7).

## Metrics (GameResult fields)
Correct (won or drew) / incorrect games, `hintsShown`, error kind `missedBlock` (the fox could have been blocked and was not), and `extra`: `{wins, draws, losses, blocks}`.

## Files
`scenes/games/garden_row/garden_row.gd`, `.tscn`, `garden_row_config.tres`, `garden_board.gd`, `garden_fox.gd`, `garden_view.gd`; pictures in `assets/art/garden_row/` ([prompts](../art/art-prompts-v7-adventures.md)); parent text in `GameGuide`.
