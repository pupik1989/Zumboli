# Adventures (Quest + Garden Row) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** a 7th home-map area, "Adventures", with two new games: **Quest**, a puzzle adventure through the 3
picture stories, and **Garden Row**, a row game against a friendly fox. The stories leave the Adventure path.

**Architecture:** both games are `RoundGame`s, with one trial per round. Garden Row's trial is one game; the
Quest's trial is one story moment. The rules live in small pure classes (`GardenBoard`, `GardenFox`,
`QuestPuzzles`) so they can be tested without a scene. A new family, `adventures`, carries `"on_path": false`,
so `PathPlanner` leaves it out. The story code (`StoryStage`, `StoryScenePlayer`, `CollectionView`,
`StoryProgress`) is reused; its path, home and Settings hooks are removed.

**Tech Stack:** Godot 4.7.2, static-typed GDScript (no `:=`, tabs), and the project's own test runner
(`tests/test_runner.tscn`).

**Spec:** `docs/superpowers/specs/2026-12-15-adventures-quest-garden-row-design.md`

## Global Constraints

- Static typing everywhere, no `:=`, tabs for indentation, and a `_` prefix for private members.
- **All text the child or parent sees** goes through `Loc.t("<English>")`, with a row in
  `assets/i18n/strings.csv` (`keys,en,he`), Hebrew first and in neutral forms toward the child.
- **Controls placed by `position`** set `layout_direction = LTR`; otherwise Hebrew RTL mirrors them off screen.
- **No timers, no scores to beat, no "you lose" screen.** A loss is "Good game! Again?".
- **The fox stays beatable:** at every level it misses its best move about 1 time in 5.
- **Tests:**
  - run only in the `ctg_art_test` user dir (override.cfg); **never touch the real `user://save.json`**;
  - a test never changes scene.
- **Test command (the suite):** `/private/tmp/claude-501/s/247419299130/scratchpad/stories/run_tests.sh 60`
  - It writes override.cfg, imports, runs `res://tests/test_runner.tscn`, removes override.cfg, and prints
    `ALL PASSED (n)` or `FAILED k`.
  - It takes about 2 minutes, so run it in the background.
  - A script error in a test counts as FAIL.
- **Not a git repo:** there are no commit steps. The ledger at
  `.superpowers/sdd/2026-12-15-adventures/progress.md` records each finished task.
- **Missing art never breaks a game:** every picture falls back to a Twemoji or a drawn shape.
- The stand-in Twemoji codes:

  | Use | Code |
  |---|---|
  | landmark | `1f3f0` |
  | flower | `1f33b` |
  | mushroom | `1f344` |
  | fox | `1f98a` |
  | bush | `1f33f` |
  | rock | `1faa8` |
  | shell | `1f41a` |
  | log | `1fab5` |
  | basket | `1f9fa` |
  | star dot | `2b50` |

## Review Focus

1. **Every Quest story is finished.**
   - Expected: the picker still lets the child play: tapping a finished story replays its moments 1→10
     without changing saved progress.
   - Owner: Task 5, test `test_finished_story_replays`.
2. **The child leaves the Quest during a scene.**
   - Expected: that moment stays solved, because it is saved before the scene plays.
   - Owner: Task 5, test `test_moment_saved_before_scene`.
3. **The child taps while the fox is thinking, or taps an already planted patch.**
   - Expected: nothing happens.
   - Owner: Task 3, test `test_taps_ignored_on_fox_turn`.
4. **An old save** has `story.active` set and a story part-way through.
   - Expected: the Quest picker shows that story's progress, and nothing crashes on the unused `active` field.
   - Owner: Task 6, test `test_old_save_progress_kept`.
5. **Hebrew (RTL).**
   - Expected: the Garden Row board, the Quest hiding places and the star dots stay on screen and in the
     right places.
   - Owner: Tasks 3 and 5; `_board_rect()` and the puzzle layouts must sit inside the field with
     `layout_direction = LTR`, checked by `test_board_inside_field` and `test_puzzle_inside_field`, both run
     with `TranslationServer.set_locale("he")`.

## Rulings made while planning

- **Ruling: one level ladder for the whole Quest, instead of a Staircase per puzzle kind.**
  - Each level row holds every kind's settings.
  - Why: `RoundGame` and `GameState.session_plan` keep one level per game id, and per-kind levels would need
    three ids and split reports.
  - Cost if wrong: a child who switches stories carries over a level fitted to another puzzle kind; the
    Staircase corrects it within a round or two.
- **Ruling: in Garden Row, a draw counts as "correct" for the Staircase** (the child kept the fox from a row).
  It is reported separately as a draw.
  - Cost if wrong: the level rises a little faster for a child who draws a lot.
- **Ruling: the Quest picker reuses `CollectionView` as each story card's picture, and `StoryHome` is
  retired.**
  - The spec's "reuse StoryHome" is met by its core view; the separate screen and its home button no longer
    have a way in.
  - Cost if wrong: the full-screen collection view is gone, and its scenes can still be replayed by playing.

---

### Task 1: The Adventures family and both catalog entries

**Files:**
- Modify: `scripts/core/game_catalog.gd` (FAMILIES, GAMES, new `path_families`)
- Modify: `scripts/core/path_planner.gd:69` (use `path_families`)
- Modify: `scripts/core/game_guide.gd` (two entries), `scripts/analytics/weekly_summary.gd` (error kinds)
- Create: placeholder scenes `scenes/games/quest/quest.tscn` and `scenes/games/garden_row/garden_row.tscn`. Each
  is an `extends RoundGame` script with one level, so the catalog's scene paths load; later tasks replace them.
- Test: `tests/test_adventures_catalog.gd`

**Interfaces:**
- Produces:
  - `GameCatalog.find_family("adventures")`, which has `"on_path": false`;
  - `static func path_families(group: String = "") -> Array[Dictionary]`: like `families_for`, without the
    families where `on_path == false`;
  - game ids `"quest"` and `"garden-row"`, both with `family "adventures"`, no `min_group`, and
    `level_name "Level"`.
- Catalog values:

  | Id | icon | title | full_title | skill | levels |
  |---|---|---|---|---|---|
  | `quest` | `1f5fa` | Quest | Quest | Solving step by step | min 1, max 8, start [1,2,3], comfort_max [5,7,8] |
  | `garden-row` | `1f33b` | Garden Row | Garden Row | Thinking ahead | min 1, max 7, start [1,2,3], comfort_max [4,6,7] |

  The family is `{"id": "adventures", "icon": "1f3f0", "title": "Adventures", "skill": "Thinking ahead",
  "color": Color(0.85, 0.6, 0.15), "on_path": false}`.
- Weekly-summary error kinds:
  - `quest`, kind `"wrongTry"`: "Reading the clue before tapping";
  - `garden-row`, kind `"missedBlock"`: "Watching the fox's rows".

- [ ] **Step 1: Write the failing test** `tests/test_adventures_catalog.gd` (same shape as the other test
  files: `failures`, `check`). Tests:
  - `test_family_exists`: `GameCatalog.find_family("adventures")["on_path"] == false`, and
    `GameCatalog.family_games("adventures").map(func(g): return g["id"]) == ["quest", "garden-row"]`.
  - `test_games_for_every_age`: for each group in `AgeGroups` (the 3 ids), both games are in
    `family_games("adventures", group)`.
  - `test_not_on_path`: `GameCatalog.path_families("older")` has no `"adventures"`, and
    `families_for("older")` has it. A `PathPlanner` plan for an older child (use the planner's public build
    function, as the existing path tests do) has no stop whose game is `quest` or `garden-row` across 50
    stops.
  - `test_scenes_load`: `load(game["scene"])` is a non-null `PackedScene` for both games.
  - `test_guide_entries`: `GameGuide` has an entry with non-empty "how" for both ids.
- [ ] **Step 2: Run the suite.** Expected: FAIL in `test_adventures_catalog` (no family).
- [ ] **Step 3: Implement** the values above, `path_families`, the planner change, the guide entries (written for
  parents in the style of the maze-mouse entry), the weekly-summary kinds, and the placeholder scenes. Add the
  new strings (titles, skills, guide text, error kinds) to strings.csv.
- [ ] **Step 4: Run the suite.** Expected: `ALL PASSED`.
- [ ] **Step 5: Ledger** `Task 1: complete`.

### Task 2: Garden Row rules: board and fox

**Files:**
- Create: `scenes/games/garden_row/garden_board.gd` (`class_name GardenBoard extends RefCounted`)
- Create: `scenes/games/garden_row/garden_fox.gd` (`class_name GardenFox extends RefCounted`)
- Test: `tests/test_garden_rules.gd`

**Interfaces:**
- `GardenBoard`:
  - `const EMPTY: int = 0`, `const CHILD: int = 1`, `const FOX: int = 2`
  - `func _init(side: int, row: int)` and `var side: int`, `var row: int`
  - `func at(cell: Vector2i) -> int`
  - `func place(cell: Vector2i, who: int) -> bool`: false if the cell is outside the board or taken
  - `func free_cells() -> Array[Vector2i]`
  - `func winner() -> int`: EMPTY if there is none; rows across, down and both slants
  - `func is_full() -> bool`
  - `func winning_moves(who: int) -> Array[Vector2i]`: cells where `who` would make a row now
  - `func copy() -> GardenBoard`
- `GardenFox`:
  - `static func skill_for(level: int) -> int`: 1 random, 2 takes wins, 3 also blocks, 4 also makes two
    threats, 5 looks two moves ahead
  - `func choose(board: GardenBoard, skill: int, rng: RandomNumberGenerator) -> Vector2i`

  The level table from the spec:

  | Level | side | row | skill |
  |---|---|---|---|
  | 1 | 3 | 3 | 1 |
  | 2 | 3 | 3 | 2 |
  | 3 | 3 | 3 | 3 |
  | 4 | 4 | 3 | 3 |
  | 5 | 4 | 3 | 4 |
  | 6 | 5 | 4 | 4 |
  | 7 | 5 | 4 | 5 |

- How `choose` works, in order (each skill includes the ones below it):
  1. **`MISS_CHANCE = 0.2`**: with this chance, return a random free cell that is not a winning move for the
     fox. If every free cell is one, play normally.
  2. **Skill ≥ 2:** take a fox winning move.
  3. **Skill ≥ 3:** block a child winning move.
  4. **Skill ≥ 4:** a cell after which the fox has 2 or more winning moves.
  5. **Skill 5:** a cell after which the child has no reply that leaves them 2 or more winning moves.
     Depth-2 search over the free cells; boards are at most 5×5.
  6. **Otherwise:** prefer the centre, then cells next to the fox's own pieces, then random.

- [ ] **Step 1: Write the failing tests** `tests/test_garden_rules.gd`:
  - `test_rows_found`: on a 3×3 board (row 3), check that a row across, a row down, and both slants each give
    `winner() == CHILD`. On a 5×5 board (row 4), 3 in a row gives `winner() == EMPTY`.
  - `test_place_rejects_taken_and_outside`: `place` returns false for a taken cell and for `Vector2i(5, 0)` on
    a 3×3 board.
  - `test_full_board_draw`: fill a 3×3 board in a drawn pattern; then `is_full()` is true and `winner()` is
    EMPTY.
  - `test_fox_takes_win`: skill 2, fox at (0,0) and (1,0); then `choose` returns (2,0) in at least 70 of 100
    seeded rngs (the 0.2 miss allows the rest).
  - `test_fox_blocks`: skill 3, child at (0,0) and (0,1); then `choose` returns (0,2) in at least 70 of 100.
  - `test_fox_skill1_never_blocks_on_purpose`: skill 1, same board as the block test; then (0,2) is chosen in
    fewer than 40 of 100 seeds.
  - `test_fox_beatable`: over 200 seeded games at level 7, a child "player" that takes wins, blocks, and
    otherwise plays randomly wins or draws at least 20% of them.
  - `test_level_table`: `skill_for` returns 1,2,3,3,4,4,5 for levels 1..7.
- [ ] **Step 2: Run the suite.** Expected: FAIL (`test_garden_rules` did not load).
- [ ] **Step 3: Implement** `GardenBoard` and `GardenFox` to the interfaces above.
- [ ] **Step 4: Run the suite.** Expected: `ALL PASSED`.
- [ ] **Step 5: Ledger.**

### Task 3: The Garden Row game

**Files:**
- Modify: `scenes/games/garden_row/garden_row.gd` (`extends RoundGame`) and `.tscn` (`game_id = "garden-row"`)
- Create: `scenes/games/garden_row/garden_row_config.tres`
  - `levels` are the 7 rows above, as `{"side", "row", "skill"}`;
  - `rounds_per_session = 4`, `min_rounds = 2`, `trials_per_round = 1`;
  - `slow_rt_ms = 0` (a game has no answer time).
- Create: `scenes/games/garden_row/garden_view.gd` (`class_name GardenView extends Control`): draws the board
  and the pieces, and emits `cell_tapped(cell: Vector2i)`.
- Test: `tests/test_garden_row.gd`

**Interfaces:**
- Consumes: `GardenBoard` and `GardenFox` (Task 2), and `RoundGame` (`_begin_trial`, `_answer`, `_say`,
  `_wait`, `_count_hint_shown`, `_count_error`, `field`, `level_params`).
- Produces, for tests:
  - `func board() -> GardenBoard`
  - `func tap(cell: Vector2i) -> void`: the same path as a real tap
  - `func is_child_turn() -> bool`
  - `func board_rect() -> Rect2`
  - `var wins: int`, `var draws: int`, `var losses: int`, `var blocks: int`
- **One trial is one game.**
  - Who starts alternates per trial, beginning with the child.
  - The fox's move waits `0.8 × pace` seconds with a "hmm" bob.
  - At the end the trial calls `_answer(child_won or draw, true, rt_ms)`, where `rt_ms` is the game's length.
- **Child wins:** a cheer and the line "You made a row!". **Draw:** "A draw! You stopped the fox."
  **Fox wins:** "Good game! Again?". Each line is spoken.
- **Block hint:** when it is the child's turn and the fox has a winning move:
  - glow that cell, at once at levels 1–3 and after 4 s with no tap at levels 4+, and call
    `_count_hint_shown()`;
  - if the child then does not play it, call `_count_error("missedBlock")`;
  - if the child plays a cell that was a fox winning move, add 1 to `blocks`.
- `_make_result` adds `wins`, `draws`, `losses` and `blocks` to the result's extra fields, the way other games
  add their counts.
- `_rule_text()` is "Plant flowers in a row before the fox does!". `_run_demo()` shows a 3×3 game in which the
  pointer makes a row.

- [ ] **Step 1: Write the failing tests** `tests/test_garden_row.gd`. Instantiate the scene under the host at
  `Vector2(720, 1280)` and set the demo flag so the demo is skipped (as `test_story_player` does with its
  setup). Tests:
  - `test_taps_ignored_on_fox_turn`: while `not is_child_turn()`, `tap(free_cell)` leaves `board().at(cell)`
    EMPTY. A tap on a taken cell changes nothing.
  - `test_child_row_ends_trial_as_win`: force level 1, then play the child's taps to a row across while the
    fox's moves come in. Afterwards `wins == 1` and the progress dots moved.
  - `test_block_counted`: set up a board where the fox threatens; the child taps the threatened cell; then
    `blocks == 1`.
  - `test_board_inside_field`: with the locale `he`, `field.get_global_rect().encloses(board_rect())` at both
    720×1280 and 1600×900. Restore the locale afterwards.
- [ ] **Step 2: Run the suite.** Expected: FAIL.
- [ ] **Step 3: Implement** the game, the view, the config and the strings.
- [ ] **Step 4: Run the suite.** Expected: `ALL PASSED`.
- [ ] **Step 5: Screenshots** at phone size (he) and PC size (en, `1600x900`) of a game in progress, using the
  shots harness (`scratchpad/stories/shots_runner.sh`). Check the board fits, the fox is visible, and the hint
  glow shows.
- [ ] **Step 6: Ledger.**

### Task 4: Quest puzzles (pure rules)

**Files:**
- Create: `scenes/games/quest/quest_puzzles.gd` (`class_name QuestPuzzles extends RefCounted`)
- Test: `tests/test_quest_puzzles.gd`

**Interfaces:**
- `static func kind_for(story_id: String) -> String`: friends → `"hide"`, stars → `"stars"`, village →
  `"build"`.
- `static func make(kind: String, level: Dictionary, rng: RandomNumberGenerator) -> Dictionary`. The keys per
  kind:
  - **`"hide"`:**
    - `"places"`: `Array[Dictionary]`, each `{"kind": "bush"|"rock"|"shell"|"log"|"basket",
      "color": "red"|"blue"|"yellow"|"green", "big": bool}`
    - `"answer": int`
    - `"clues": Array[String]`: English text keys for Loc.t, with `{color}` and `{kind}` filled from
      translated words
    - The clues pick out exactly one place.
  - **`"stars"`:**
    - `"points": Array[Vector2]` (0..1 of the sky area) and `"order": Array[int]`
    - `"labels"`: `"numbers"`, `"dots"` or `"none"`
    - `"preview": bool`: the picture is shown first, then hidden
  - **`"build"`:**
    - `"slots": Array[Dictionary]`, each `{"shape": "plank"|"post"|"roof"|"wheel", "turn": 0|90}`
    - `"choices": Array[Dictionary]`, the same shape: the right parts plus look-alikes, shuffled
- `static func solves(kind: String, puzzle: Dictionary, answer: Variant) -> bool`:
  - hide: the int index;
  - stars: an `Array[int]` tap order;
  - build: an `Array[int]` of choice indexes, one per slot, in slot order, each with matching shape and turn.
- **The Quest level table** (config, Task 5). One row per level, with every kind's settings:

  | Level | hide places | hide clues | stars count | stars labels | build slots | build look-alikes | build turns |
  |---|---|---|---|---|---|---|---|
  | 1 | 2 | 1 simple | 3 | numbers | 2 | 1 | no |
  | 2 | 3 | 1 simple | 4 | numbers | 2 | 2 | no |
  | 3 | 3 | 2 to combine | 5 | numbers | 3 | 2 | no |
  | 4 | 4 | 2 to combine | 5 | dots | 3 | 2 | yes |
  | 5 | 4 | 1 with "not" | 6 | dots | 3 | 3 | yes |
  | 6 | 5 | 2, one with "not" | 6 | none, preview | 4 | 3 | yes |
  | 7 | 5 | 2, one with "not" | 7 | none, preview | 4 | 4 | yes |
  | 8 | 5 | 2, one with "not" | 8 | none, preview | 4 | 4 | yes |

  Clue kinds:
  - **simple:** "It is behind something {color}." or "It is in the {kind}."
  - **combine:** two simple clues that together fit only one place.
  - **not:** "It is not in a {kind}."

- [ ] **Step 1: Write the failing tests** `tests/test_quest_puzzles.gd`:
  - `test_hide_clues_unique`: for every level and 50 seeds, exactly one place fits all clues, and
    `solves("hide", p, p["answer"])` is true.
  - `test_hide_counts`: `places.size()` matches the table for levels 1 and 8.
  - `test_stars_order`: `solves("stars", p, p["order"])` is true and a reversed order is false. Points stay
    inside 0.08..0.92, and no two are closer than 0.12.
  - `test_build_solvable`: for every level, there is an answer built from `choices` that solves it, and a
    look-alike in a slot fails.
  - `test_kind_for`: the three story ids map to `"hide"`, `"stars"` and `"build"`.
- [ ] **Step 2: Run the suite.** Expected: FAIL.
- [ ] **Step 3: Implement.** Generate a "hide" puzzle by drawing places at random until the clues single one
  out, trying up to 50 times, then fall back to a unique colour per place.
- [ ] **Step 4: Run the suite.** Expected: `ALL PASSED`.
- [ ] **Step 5: Ledger.**

### Task 5: The Quest game

**Files:**
- Modify: `scenes/games/quest/quest.gd` (`extends RoundGame`) and `.tscn` (`game_id = "quest"`)
- Create: `scenes/games/quest/quest_config.tres`
  - `levels` are the Task 4 table, as `{"hide_places", "hide_clue", "stars", "stars_labels", "build_slots",
    "build_alike", "build_turn"}`;
  - `rounds_per_session = 3`, `min_rounds = 2`, `trials_per_round = 1`, `slow_rt_ms = 0`.
- Create: `scenes/games/quest/quest_picker.gd` (`class_name QuestPicker extends Control`)
- Create: `scenes/games/quest/puzzle_view.gd` (`class_name PuzzleView extends Control`; draws each kind over a
  `StoryStage` background)
- Modify: `scripts/core/story_progress.gd` (add `advance`), `scripts/autoload/game_state.gd` (add
  `advance_story`, `mark_story_intro_seen`)
- Test: `tests/test_quest.gd`

**Interfaces:**
- Consumes:
  - `QuestPuzzles` (Task 4);
  - `StoryStage` (`setup`, `background_rect`);
  - `StoryScenePlayer.show_over(parent, story_id, index, avatar_code)` (awaitable);
  - `CollectionView.setup(story_id, reached)`;
  - `StoryProgress.reached`, `is_done`, `is_started`, `restart`;
  - `GameState.story()`, `GameState.restart_story(player_id, id)`.
- Produces:
  - `static func advance(story: Dictionary, id: String) -> int` in `StoryProgress`: moves story `id` on one
    moment (it also marks the intro seen) and returns the new moment (1..10), or -1 when done.
  - `func advance_story(id: String) -> int` in `GameState`: calls `advance` for the active player and saves.
  - `func mark_story_intro_seen(id: String) -> void` in `GameState`.
  - `QuestPicker`:
    - `signal chosen(story_id: String)`, `signal restart_asked(story_id: String)`
    - `func setup(story: Dictionary) -> void`
    - `func card_count() -> int`
    - `func choose(story_id: String) -> void`: the same path as a tap
  - Quest, for tests:
    - `func current_story() -> String`
    - `func current_moment() -> int`: the moment the puzzle on screen unlocks
    - `func solve_current() -> void`: answers the puzzle on screen correctly, through the same path as taps
    - `func is_replay() -> bool`
    - `func puzzle_rect() -> Rect2`
- **Each trial:**
  1. If there is no current story, or it was finished during this session, show the picker in `field` and
     await `chosen`.
  2. A finished story picked from the picker starts a **replay**: a session-local moment counter from 1,
     which saves nothing.
  3. If the story has no intro seen, play scene 0 (`show_over`) and call `mark_story_intro_seen`.
  4. Make the puzzle for `kind_for(story)` from `level_params()`, and show `PuzzleView` over the moment's
     background (`StoryStage.setup(story, moment, avatar)`).
  5. Say the task line, then the clues (hide), "Tap the stars in order" (stars), or "Build the {piece}"
     (build). The piece name is the moment's built piece, from the `StoryVillage` layer art name.
- **Wrong tries and hints:**
  - each wrong try calls `_count_error("wrongTry")`;
  - after 1 wrong try or 8 s quiet: the clue again (hide), the next star glows (stars), or one slot glows
    (build); `_count_hint_shown()`;
  - after 2: a stronger hint;
  - after 3: the answer glows and the child taps it. The trial counts as not correct.
- **On solving:**
  1. **First** call `GameState.advance_story(story)`, unless replaying (Review Focus 2).
  2. **Then** `await StoryScenePlayer.show_over(field, story, moment, avatar)`.
  3. **Then** `_answer(correct, true, rt_ms)`, where `rt_ms` is the time to the solve, not counting the
     scene.
- `"Again"` in the picker: a `HoldButton` on a finished story's card emits `restart_asked`; the quest calls
  `GameState.restart_story(active player id, id)` and refreshes the picker.
- `_make_result` adds `"story": id`, `"moments": solved count` and `"replay": bool`.
- `_rule_text()` is "Pick a story, then solve each puzzle to go on!". `_run_demo()` shows the pointer solving a
  level-1 hide puzzle.

- [ ] **Step 1: Write the failing tests** `tests/test_quest.gd`, in the `ctg_art_test` dir only. Back up the
  test save with `GameState`'s own data and reset the test player's story in `setup`.
  - `test_advance_story`: `StoryProgress.advance` on an empty story gives 1, then 2. It gives -1 after
    `MOMENTS`. The intro is marked seen.
  - `test_picker_shows_three`: `QuestPicker.setup(GameState.story())` gives `card_count() == 3`.
  - `test_solve_moves_story`: start a quest, then `choose("friends")` and `solve_current()`. Afterwards
    `StoryProgress.reached(GameState.story(), "friends")` went up by 1.
  - `test_moment_saved_before_scene`: as above, but check the reached count right after `solve_current()`,
    before the scene player closes. It has already gone up.
  - `test_finished_story_replays`: set friends to reached 10, then `choose("friends")` and `solve_current()`.
    Afterwards `is_replay()` is true and reached is still 10.
  - `test_puzzle_inside_field`: with the locale `he`, for each kind, `field.get_global_rect()` encloses
    `puzzle_rect()` at 720×1280 and 1600×900.
- [ ] **Step 2: Run the suite.** Expected: FAIL.
- [ ] **Step 3: Implement** the quest, the picker, the puzzle view, the progress functions and the strings
  (task lines, clue templates, colour and place words, in he and en).
- [ ] **Step 4: Run the suite.** Expected: `ALL PASSED`.
- [ ] **Step 5: Screenshots** of the picker and of one puzzle per kind, at phone (he) and PC (en) size. Check
  that the hiding places sit on the ground of the scene, and the star dots in the sky.
- [ ] **Step 6: Ledger.**

### Task 6: The stories leave the path, the home page and Settings

**Files:**
- Modify: `scenes/path/path_map.gd`: remove the intro before Go!, the present → moment code and the followers;
  a present shows the plain treasure again.
- Delete: `scenes/path/path_followers.gd` and its `.uid`.
- Delete: `scenes/story/story_home.gd`, `story_home.tscn` and `story_thumb.gd` (plus their `.uid` files), if
  nothing else uses them (grep first).
- Modify: `scripts/main_menu.gd`: remove `_add_story_button` and `_STORY_SCENE`.
- Modify: `scenes/parent/parent_area.gd`: remove `_build_story_card`, `_story_confirm` and their strings. The
  privacy text keeps "picture stories" now that the Quest holds them.
- Modify: `scripts/autoload/game_state.gd`: remove `set_active_story`, `open_story_present` and the no-argument
  `mark_intro_seen`, once nothing calls them. Keep the `"story"` save key and `StoryProgress.clean` unchanged.
- Delete: tests `test_path_story.gd`, `test_settings_story.gd` and `test_story_home.gd` (they test removed
  hooks). Keep `test_story_progress.gd`, but drop its tests of `open_present`, `needs_intro` and
  `mark_intro_seen` if those functions are removed.
- Test: `tests/test_stories_moved.gd`

**Interfaces:**
- Consumes: `GameState.advance_story` (Task 5).
- Produces: none. Later tasks depend on nothing here.

- [ ] **Step 1: Write the failing tests** `tests/test_stories_moved.gd`:
  - `test_old_save_progress_kept`: `StoryProgress.clean({"active": "stars", "stories": {"stars": {"reached":
    4, "introSeen": true}}})`, then `reached(…, "stars") == 4`. A `QuestPicker` set up with it shows 3 cards
    and no error.
  - `test_no_story_button`: instantiate `res://scenes/main_menu.tscn` under the host, without changing scene,
    with friends started in the test save. There is no node named `StoryButton`.
  - `test_path_has_no_followers`: `ResourceLoader.exists("res://scenes/path/path_followers.gd")` is false, and
    `scenes/path/path_map.gd`'s source text has no `StoryScenePlayer`.
- [ ] **Step 2: Run the suite.** Expected: FAIL.
- [ ] **Step 3: Implement** the removals. Run `grep -rn "path_followers\|StoryHome\|open_story_present\|
  set_active_story\|_build_story_card" scripts scenes tests` and expect no hits.
- [ ] **Step 4: Run the suite.** Expected: `ALL PASSED`.
- [ ] **Step 5: Screenshots:** the path with a present opened (plain treasure), the home top bar (no book), and
  Settings (no story card).
- [ ] **Step 6: Ledger.**

### Task 7: The Adventures area on the home map

**Files:**
- Modify: `scripts/ui/home_map.gd`:
  - an `adventures` area in the `"tall"` and `"wide"` layouts;
  - a landmark drawn on top (`C-72_adventures_castle.png` from `res://assets/art/menu/`, else the `1f3f0`
    Twemoji on a soft round plate);
  - its idle move (the flag waves: a small rotation) and its chosen move (a sparkle burst).
- Test: `tests/test_home_adventures.gd`

**Interfaces:**
- Consumes: `GameCatalog.find_family("adventures")` (Task 1).
- Produces, for tests:
  - `func area_ids() -> Array[String]`
  - `func area_center(id: String) -> Vector2`, in HomeMap local pixels

- [ ] **Step 1: Find the spot.** Lay a 5% grid over C-07b and C-07w (`scratchpad/grid.gd`, as for the village).
  Choose a landmark centre on free ground between Sorting and Memory, below the trail start. Record the values
  in the ledger.
- [ ] **Step 2: Write the failing tests** `tests/test_home_adventures.gd`:
  - `test_area_in_both_layouts`: a HomeMap sized 720×1280 and one sized 1600×900 each have `"adventures"` in
    `area_ids()`.
  - `test_area_apart_from_trail`: in both, `area_center("adventures").distance_to(area_center("adventure"))`
    is more than 12% of the map width.
  - `test_tap_chooses_adventures`: a tap event at `area_center("adventures")` emits `area_chosen` with
    `"adventures"`. Wait for the emit, as the map waits for the name to be said; use a 6 s timeout.
- [ ] **Step 3: Run the suite.** Expected: FAIL.
- [ ] **Step 4: Implement.** Add the area to both layouts (`radius` about 0.12, `pull` 0.8), plus the landmark
  drawing, the moves, and the "Adventures" name tag string.
- [ ] **Step 5: Run the suite.** Expected: `ALL PASSED`.
- [ ] **Step 6: Screenshots:**
  - the home page at phone and PC size, showing the castle stand-in without crowding the trail start;
  - the Adventures family picker, showing Quest and Garden Row;
  - Free play, showing the "Adventures" header.
- [ ] **Step 7: Ledger.**

### Task 8: Art prompts and docs

**Files:**
- Create: `docs/art/art-prompts-v7-adventures.md`, in the v6 format (what to attach, the grey block, Save as).
  Its pictures:
  - **the landmark:** `C-72_adventures_castle.png`;
  - **Garden Row:**
    - `GR-board.png` (2048, square), `GR-patch.png`, `GR-flower.png` and `GR-mushroom.png` (1024,
      transparent);
    - `GR-fox-think.png`, `GR-fox-cheer.png` and `GR-fox-wave.png`; attach the SF fox for its look;
  - **Quest hiding places:** `Q-H-bush.png`, `Q-H-rock.png`, `Q-H-shell.png`, `Q-H-log.png` and
    `Q-H-basket.png`, each in neutral colour, because the code tints them;
  - **Quest other parts:** `Q-S-dot.png` (a star dot), and the Village parts `Q-B-plank.png`, `Q-B-post.png`,
    `Q-B-roof.png` and `Q-B-wheel.png`.
  - **Where the code looks:**
    - Garden Row: `res://assets/art/garden_row/`
    - Quest: `res://assets/art/quest/`
    - the landmark: `res://assets/art/menu/`

  Tasks 3, 5 and 7 load from these paths with stand-in fallbacks. Add the loading in those tasks if it is
  missing.
- Modify:
  - `docs/games/README.md`: a 7th family and two rows;
  - create `docs/games/quest.md` and `docs/games/garden-row.md` (the shape of `maze-mouse.md`);
  - `docs/03-ux.md`: the map area, and presents back to plain;
  - `docs/05-data-model.md`: the story data is the Quest's now, plus the new result fields;
  - `docs/07-parent-dashboard.md`: no story card, and the two games;
  - `docs/art/art-asset-list.md`: round 7, to make;
  - the 2026-12-14 quest stories spec: a status line saying the path part was replaced by this design.
- Test: the suite stays green, and the art-name test still applies.

- [ ] **Step 1: Write the prompt file and the docs.**
- [ ] **Step 2:** Run `grep -rn "My story\|story card\|path's presents play" docs/ | grep -v superpowers`.
  Expected: no stale claims.
- [ ] **Step 3: Run the suite.** Expected: `ALL PASSED`.
- [ ] **Step 4: Ledger,** then the final whole-feature review, per the execution skill.
