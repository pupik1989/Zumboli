# Mini-games

The app has 20 independent mini-games in 6 **families**. Each spot on the home map is a family and opens a picker (`scenes/family_picker.tscn`) with that family's games; Free play lists them under family headers, and the Adventure path rotates families, then the forms within a family. Every game follows the same contract, so menus and sessions can launch any game without knowing how it works inside.

| Family | Game | Skill | Status |
|---|---|---|---|
| Attention (Space) | [Space Focus](space-focus.md) | Sustained and selective attention | Built |
| | [Odd One Out](odd-one-out.md) | Looking carefully | Built |
| | [Spot the Difference](spot-difference.md) | Comparing two pictures | Built |
| Stopping (Stop & Go) | [Stop & Go](stop-and-go.md) | Impulse control, response inhibition | Built |
| | [Freeze Animals](freeze-animals.md) | Stopping a quick tap | Built |
| | [Opposite Day](opposite-day.md) | Switching a rule | Built (middle+) |
| | [Sound Stop](sound-stop.md) | Listening and stopping | Built (middle+) |
| | [Hold & Let Go](hold-let-go.md) | Stopping an action | Built |
| Sorting (Animals) | [Animal Sorting](animal-sorting.md) | Classification, selective attention | Built |
| | [Switch Sort](switch-sort.md) | Switching between rules | Built (middle+) |
| Memory | [Memory Challenge](memory-challenge.md) | Working memory | Built |
| | [Backwards Memory](backwards-memory.md) | Remembering and turning around | Built (middle+) |
| | [Picture Pairs](picture-pairs.md) | Remembering where things are | Built |
| | [What's Missing?](whats-missing.md) | Remembering what you saw | Built |
| Patterns (train, sky) | [Pattern Train](pattern-train.md) | Pattern recognition ("what comes next?") | Built |
| | [Growing Pattern](growing-pattern.md) | Number patterns | Built |
| | [Mirror Picture](mirror-picture.md) | Symmetry and space | Built |
| Planning (balloon, sky) | [Maze Mouse](maze-mouse.md) | Planning a way | Built |
| | [Tower Stack](tower-stack.md) | Planning moves ahead | Built (middle+) |
| Adventures (castle by the bridge) | [Quest](quest.md) | Solving step by step (the picture stories) | Built |
| | [Garden Row](garden-row.md) | Thinking ahead (against a friendly fox) | Built |

"middle+" is the catalog's `min_group`: the game is hidden from the Little group's picker, Free play and path.

## The shared contract: `MiniGame`

`scripts/core/mini_game.gd`

```gdscript
class_name MiniGame
extends Control

signal finished(result: GameResult)   # emitted once when a session of the game ends
@export var game_id: String = ""      # stable id for saved results and levels, e.g. "memory-challenge"
```

Every game:
1. Extends `MiniGame` and sets a unique `game_id` in its scene.
2. Keeps its tunable numbers in a config **Resource** (`<game>_config.gd` + `.tres`) that extends `GameConfig` (`session_count` / `session_min` give the session length per age group; the sound and speech switches live there too). Its parent-facing text goes in `GameGuide`, and its levels per age group in `GameCatalog`.
3. Leaves the session lifecycle to `MiniGame`: it makes the session plan and the session (difficulty, `Staircase`, pace), runs the opening demo the first time, starts the clock when counted play begins, offers `_judge_round(...)` for judging a round or block (with `PaceCheck`, see [adaptive difficulty](../04-adaptive-difficulty.md)), saves the result through `GameState.record_session`, emits `finished`, and shows the summary (with `Confetti`) or, on the Adventure path (`in_playlist`), leaves it to the path. A game never copies this.
4. Fills in the hooks, in the order `MiniGame` runs them:
   - `_game_config()`: returns the game's config.
   - `_session_ladder()`: the game's own difficulty ladder (levels and how many good or hard rounds move it).
   - `_prepare_session()`: a coroutine that resets the game's counters, progress dots and layout (and its phase) for a new session.
   - `_before_counted_play(first_time)`: a coroutine for the opening demo and any rule demo; nothing in it is recorded.
   - `_play_session(token)`: counted play; calls `_judge_round(...)` after each round or block and ends with `_finish_session()`. A long-running loop stops once `token` is no longer `_session_token`.
   - `_end_play()`: stops timers and clears the trial and prompt on screen.
   - `_summary_text()`: the line under "You did it!" (no argument; `""` for none).
   - `_make_result()` and `_counted_trials()`: the result so far and the number of real (non-demo) trials. `MiniGame` then saves a game left part-way as "stopped early" by itself; see [data model](../05-data-model.md).
5. Counts how the child got there: calls `_count_help_request()` on a "?" press during play, `_count_hint_shown()` when it gives a hint by itself, and `_count_error("<kind>")` for each mistake, then `_add_process_counts(result)` in `_make_result()` (`MiniGame` resets the counts when a session starts). The keys are listed in the [data model](../05-data-model.md).
6. Follows the [UX rules](../03-ux.md): no visible timers, no scores to beat, gentle feedback, large controls.

## `RoundGame`: the shared base for round games

`scripts/core/round_game.gd` (`RoundGame extends MiniGame`) with `RoundGameConfig` (`round_game_config.gd`) runs the whole contract above for games built of rounds of trials: session plan, Staircase per round, `PaceCheck`, process counts, demo on first play and on "?", progress dots, summary and `in_playlist`. It builds its own UI in code (a `field` Control and a `prompt_label`). A game only overrides:
- `_begin_trial(params)` (a coroutine: build the trial from the level's dictionary and call `_answer(correct, quiet, rt_ms)` once),
- `_run_demo()`, `_rule_text()`, `_summary_text()`, and optionally `_cancel_trial()` / `_after_trial()`.

Helpers: `level_params()`, `_grid_cells()`, `_add_card()` (a `PictureCard`), `_clear_field()`, `_wait()`, `_say()`, `_play_note()`. Pictures come from `PicturePool` (Twemoji sets) and `ShapePainter`. Controls placed by `position` must set `layout_direction = LTR`, or the Hebrew RTL layout mirrors them off screen. The config's `levels` is an `Array[Dictionary]`, one field changing per step.

Forms of an existing game (Opposite Day, Sound Stop, Freeze Animals; Backwards Memory) reuse that game's script with a rule field in its config (`StopAndGoConfig.rule`, `MemoryConfig.reverse`) and their own `game_id` and `.tres`.

## Adding a new game

1. Create `scenes/games/<name>/` containing `<name>.tscn`, `<name>.gd` (extends `RoundGame` for a round game, `TrialStreamGame` for a trial-stream game, or else `MiniGame`), and its config `.gd`/`.tres`.
2. Add an entry to `GAMES` in `scripts/core/game_catalog.gd` (id, icon, titles, skill, scene path, color, level name, levels per age group, `family`, and `min_group` if younger children shouldn't get it). The picker, Free play, the path and the parent area all read it.
3. Add its parent text to `GameGuide`, its mistake words to `WeeklySummary.mistake_text()`, and every new string in English and Hebrew to `assets/i18n/strings.csv`.
4. Write its doc here from the template below, then update the table above.

## Template for a game doc

```markdown
# <Game name>
**Cognitive skill:** …
**Status:** Planned | In progress | Built

## Gameplay
## Difficulty parameters (config Resource fields)
## Adaptation rule
## Metrics (GameResult fields)
## Files
```

The Adventures family is not on the Adventure path (`"on_path": false` in `GameCatalog`; `GameCatalog.path_families()` drops it): its games are longer, story-like sessions chosen from the map.
