# Child Report Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Every number the Progress panel shows comes from a pure, tested `ChildReport`, and saved results are read through one typed reader (`GameResult.from_dict`) instead of string keys scattered across files.

**Architecture:** `GameResult` (scripts/analytics/game_result.gd) gains `from_dict`, `list_from` and the single "went well" rule `good_share()`. `WeeklySummary` takes `Array[GameResult]`. A new pure `ChildReport` (scripts/analytics/child_report.gd) is built from results, saved levels, the Adventure stop, focus, age group and time, all passed in; `GameState.child_report()` is the one new facade call. `ProgressPanel` only draws: it reads every number from the report and keeps the wording (`Loc.t`).

**Tech Stack:** Godot 4.7, typed GDScript, project test runner `tests/test_runner.tscn`.

**Spec:** The grilling decisions Q1–Q12 from this conversation (no separate spec file):
- Q1 Scope: a pure child report + a typed results reader used by the report and WeeklySummary. AbilityEngine, PlayerProgress and GameState's other key reads stay.
- Q2 `GameResult.from_dict(d) -> GameResult`, beside `to_dict()`; also reads `pathStep` → `path_step` (-1 when missing) and `sessionId` → `session_id`; old-save defaults as today (missing `completed` = finished).
- Q3 `ChildReport` (scripts/analytics/child_report.gd), typed fields, pure `static build(...)`; time passed in; `GameState.child_report(player_id, now_unix, tz_bias) -> ChildReport`.
- Q4 The report returns data only; wording stays in the panel's static helpers with `Loc.t`.
- Q5 One level-now rule: saved level, else the last result's difficulty level, else the first start level, never below 1.
- Q6 Focus choices move into the report; `test_focus_choices_skip_off_path` tests them directly instead of searching the panel's source.
- Q7 Save format unchanged; panel looks the same except the Q5 edge; GameState keeps every public method and gains only `child_report`.
- Q8 `WeeklySummary.build/minutes_by_day/minutes_by_family` take `Array[GameResult]`; GameState's daily-minutes call converts with `GameResult.list_from`; `build()`'s returned Dictionary is unchanged.
- Q9 `GameResult.good_share()` is the one rule; `AbilityEngine.good_share(dict)` keeps its signature and calls it via `from_dict`.
- Q10 Report fields: totals (games played, seconds, last played, stops finished, treasures found); `rows` per played game in catalog order (game id, sessions, trend = good share of the last 10 finished games, start level, level now); `unplayed`; `history` newest first; `week`, `minutes_by_day`, `minutes_by_family`; `focus_choices` ("" first, then path games allowed for the age, plus the current focus). Land picture/name stays in the panel.
- Q11 `session_text`, `mode_text`, `is_completed` take `GameResult`; `ProgressPanel.good_share` is deleted.
- Q12 Tests: `tests/test_game_result.gd`, `tests/test_child_report.gd`; panel scene test in `test_path_skip.gd` stays as a smoke test.

**Ruling made while planning (Q5 detail):** the start level shown for a game (the row's ▲ comparison, the "moved up from N" text and the LevelTrack ring) is the first result's `startLevel`, also never below 1. Without this, an old result with `startLevel` 0 would turn "level 0 now" into "moved up from 0 with practice"; with it, such a game reads "level 1 now" with no ▲. Normal results always have `startLevel` ≥ 1, so nothing else changes.

## Global Constraints

- Never replace or delete the user's real save (`user://save.json`). Tests run only through `tests/test_runner.tscn` (user dir `ctg_art_test`, MemoryStore).
- Save format unchanged: `GameResult.to_dict()` keys and value shapes stay exactly as today; `_SAVE_VERSION` stays `2`.
- Public `GameState` methods keep names, parameters and return types; the only addition is `child_report(player_id: String, now_unix: int, tz_bias: int) -> ChildReport`.
- The Progress panel looks and reads exactly as today, except the Q5 level-now edge.
- All user-visible text goes through `Loc.t` (this refactor adds none).
- Typed GDScript, tabs, `##` doc comments in the project's plain style.
- Commit messages end with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- Run the suite one run at a time (see "Running tests"); the final line must be `ALL PASSED (n)`.

## Running tests

From the repo root: write `override.cfg` containing
```
[application]
config/use_custom_user_dir=true
config/custom_user_dir_name="ctg_art_test"
```
then `/Users/kodeshpopik/Downloads/Godot.app/Contents/MacOS/Godot --headless --import --path .`, then `/Users/kodeshpopik/Downloads/Godot.app/Contents/MacOS/Godot --path . --headless res://tests/test_runner.tscn`, then delete `override.cfg`. About 3 minutes; run it in the background with a kill watchdog (`pkill -f test_runner.tscn`) and kill the watchdog when the run ends. Read every `FAIL` line and the last line (`ALL PASSED (n)` or `FAILED k`; a test file that fails to parse counts as one failure). "Resources still in use at exit" / ObjectDB lines are old noise. Baseline: `ALL PASSED (217)`.

## Review Focus

1. Old or damaged saved results (no `completed`, no `errorTypes`, `errorTypes` not a Dictionary, missing numbers) load with today's defaults and never crash the panel. Pinned by `test_from_dict_old_save_defaults` (Task 1).
2. A child with no results: zero totals, no rows, `unplayed` = every game offered for the age, empty history, and the panel still builds. Pinned by `test_no_results` (Task 2).
3. A game the child played that is no longer offered for their age (they had a birthday) keeps its row and is not "unplayed"; the current focus stays a choice even when not allowed. Pinned by `test_played_game_outside_age_keeps_its_row` and `test_focus_choices` (Task 2).
4. Level-now edges: saved level 0 with no `difficultyLevel` → first start level; start level 0 → 1. Pinned by `test_level_now_rule` (Task 2).
5. A result whose game left GameCatalog counts in the totals and the history but gets no row. Pinned by `test_unknown_game_result` (Task 2).

---

### Task 1: `GameResult` reads saved results; `WeeklySummary` uses it

**Files:**
- Modify: `scripts/analytics/game_result.gd` (add fields `path_step: int = -1`, `session_id: String = ""`; add `from_dict`, `list_from`, `good_share`; `to_dict()` output unchanged — it does not write `pathStep`/`sessionId`, which `PlayerProgress` adds)
- Modify: `scripts/adaptation/ability_engine.gd:164-168` (`good_share(result: Dictionary)` body becomes `GameResult.from_dict(result).good_share()`)
- Modify: `scripts/analytics/weekly_summary.gd` (`build`, `minutes_by_day`, `minutes_by_family` take `Array[GameResult]`; read fields, not keys)
- Modify: `scripts/autoload/game_state.gd:~88` (`minutes_played_today` passes `GameResult.list_from(results_for(player_id))`)
- Modify: `scenes/parent/progress_panel.gd` (its three WeeklySummary calls pass `GameResult.list_from(all_results)` — Task 3 replaces these)
- Create: `tests/test_game_result.gd`
- Modify tests: `tests/test_weekly_numbers.gd`, `tests/test_hints.gd` (build their inputs as `GameResult`s, e.g. via `GameResult.from_dict({...})`)

**Interfaces:**
- Produces:
  - `static func from_dict(d: Dictionary) -> GameResult` — every `to_dict()` key read back with today's defaults (`completed` true, numbers 0, `errorTypes` only String→int entries, `extra` only if a Dictionary), plus `pathStep` → `path_step` (-1 if missing), `sessionId` → `session_id` ("" if missing).
  - `static func list_from(results: Array[Dictionary]) -> Array[GameResult]` (same order).
  - `func good_share() -> float` — `(correct_answers + correct_inhibitions) / total_trials`, 0.0 when `total_trials` ≤ 0.
  - `WeeklySummary.build(results: Array[GameResult], now_unix: int, tz_bias_minutes: int, group: String = "") -> Dictionary` (returned keys unchanged), `minutes_by_day(results: Array[GameResult], now_unix: int, tz_bias_minutes: int) -> Array[float]`, `minutes_by_family(results: Array[GameResult], now_unix: int) -> Dictionary[String, float]`.

- [ ] **Step 1: Write the failing tests** in `tests/test_game_result.gd` (harness: `failures`, `check()`, `test_*`):

```gdscript
func test_round_trip() -> void:
	var r: GameResult = GameResult.new()
	r.game_id = "memory-challenge"
	r.started_at = "2026-12-19T10:00:00"
	r.duration_seconds = 61.5
	r.start_level = 2
	r.difficulty_level = 3
	r.max_level_reached = 4
	r.total_trials = 10
	r.correct_answers = 7
	r.incorrect_answers = 2
	r.missed_targets = 1
	r.correct_inhibitions = 1
	r.premature_responses = 1
	r.average_reaction_time_ms = 640.0
	r.reaction_time_sd_ms = 80.0
	r.completed = false
	r.help_requests = 1
	r.hints_shown = 2
	r.error_types = {"order": 2}
	r.extra = {"wins": 1}
	check(GameResult.from_dict(r.to_dict()).to_dict() == r.to_dict(), "round trip keeps every key")


func test_from_dict_reads_saved_extras() -> void:
	var d: Dictionary = GameResult.new().to_dict()
	d["pathStep"] = 4
	d["sessionId"] = "s1"
	var r: GameResult = GameResult.from_dict(d)
	check(r.path_step == 4 and r.session_id == "s1", "path step and session id read")
	check(GameResult.from_dict(GameResult.new().to_dict()).path_step == -1, "no path step: -1")
	check(not GameResult.from_dict(d).to_dict().has("pathStep"), "to_dict does not write pathStep")


func test_from_dict_old_save_defaults() -> void:
	var r: GameResult = GameResult.from_dict({"gameId": "space-focus", "startedAt": "x", "errorTypes": "bad"})
	check(r.completed, "missing completed: finished")
	check(r.total_trials == 0 and r.duration_seconds == 0.0, "missing numbers: 0")
	check(r.error_types.is_empty(), "errorTypes not a Dictionary: empty")
	check(GameResult.from_dict({}).game_id == "", "empty dict loads")


func test_good_share() -> void:
	var r: GameResult = GameResult.from_dict({"totalTrials": 10, "correctAnswers": 6, "correctInhibitions": 2})
	check(is_equal_approx(r.good_share(), 0.8), "right answers plus held-back taps")
	check(GameResult.from_dict({}).good_share() == 0.0, "no trials: 0")
	check(is_equal_approx(AbilityEngine.good_share({"totalTrials": 4, "correctAnswers": 1}), 0.25), "AbilityEngine agrees")
```

- [ ] **Step 2: Run the suite; expect failures only in `test_game_result.gd`.**
- [ ] **Step 3: Implement** the Produces block; move WeeklySummary and its callers (GameState, panel, the two test files) to `Array[GameResult]`.
- [ ] **Step 4: Run the suite; expect `ALL PASSED (n)`** with n = 217 + the new tests.
- [ ] **Step 5: Commit**: "GameResult reads saved results; WeeklySummary works on GameResult".

---

### Task 2: `ChildReport`

**Files:**
- Create: `scripts/analytics/child_report.gd`
- Modify: `scripts/autoload/game_state.gd` (add `child_report`)
- Create: `tests/test_child_report.gd`
- Modify: `tests/test_review_fixes.gd` (delete `test_focus_choices_skip_off_path`; its check moves to `test_focus_choices`)

**Interfaces:**
- Consumes: Task 1's `GameResult.from_dict/list_from/good_share`, `WeeklySummary.build/minutes_by_day/minutes_by_family`; `GameCatalog.GAMES`, `allowed_for(game, group)`, `on_path_game(game)`, `find(id)`; `PathPlanner.treasures_found(steps_done)`.
- Produces:
  - `class_name ChildReport extends RefCounted`, with an inner `class Row extends RefCounted` holding `game_id: String`, `sessions: int`, `trend: Array[float]`, `start_level: int`, `level_now: int`.
  - `static func build(results: Array[GameResult], levels: Dictionary, stops_finished: int, focus: String, group: String, now_unix: int, tz_bias: int) -> ChildReport` where `levels` is game id → saved level (int; missing = 0).
  - Fields: `games_played: int`, `seconds: float`, `last_played: String` ("" if none), `stops_finished: int`, `treasures_found: int`, `rows: Array[Row]`, `unplayed: Array[String]`, `history: Array[GameResult]`, `week: Dictionary`, `minutes_by_day: Array[float]`, `minutes_by_family: Dictionary[String, float]`, `focus_choices: Array[String]`.
  - `GameState.child_report(player_id: String, now_unix: int, tz_bias: int) -> ChildReport` — results from `results_for`, `levels` from `level_for` for every catalog game, `stops_finished` from `adventure_view(player_id).current()`, `focus` from `path_focus`, group from `AgeGroups.for_player(find_player(player_id))`.

Rules (exactly today's panel behaviour unless noted):
- `games_played` = all results; `seconds` = sum of durations; `last_played` = latest `started_at`; `treasures_found = PathPlanner.treasures_found(stops_finished)`.
- `rows`: for each game in `GameCatalog.GAMES` order with at least one result (allowed for the age or not). Its results oldest first (sorted by `started_at`). `sessions` = their count; `trend` = good share of the finished ones, last 10 kept, oldest first; `start_level` = first result's `start_level`, at least 1; `level_now` = saved level if > 0, else the last result's `difficulty_level` if > 0, else `start_level` — at least 1.
- `unplayed`: catalog games allowed for the age with no results, catalog order.
- `history`: all results, newest first by `started_at`.
- `week` = `WeeklySummary.build(results, now_unix, tz_bias, group)`; `minutes_by_day`, `minutes_by_family` likewise.
- `focus_choices`: `""`, then each catalog game that is `on_path_game` and (`allowed_for` the age or is the current `focus`), catalog order.

- [ ] **Step 1: Write the failing tests** in `tests/test_child_report.gd`. Build results with a helper `_r(game_id, started_at, start_level, difficulty_level, completed := true, trials := 10, good := 5, seconds := 60.0) -> GameResult`. Pick game ids, groups and `now_unix` from `GameCatalog`/`AgeGroups` so each check below is meaningful (state your choices in comments). Tests and their checks:
  - `test_totals`: 3 results (60 s each, different days) → `games_played == 3`, `seconds == 180.0`, `last_played` = the latest timestamp; `stops_finished == 7` → `treasures_found == PathPlanner.treasures_found(7)`.
  - `test_rows_in_catalog_order`: results for two games given in reverse catalog order → `rows` game ids in catalog order; `sessions` counts right.
  - `test_trend_last_ten_finished`: 12 finished + 1 stopped-early result for one game → `trend.size() == 10`, the stopped one excluded, values are the last ten finished good shares oldest first.
  - `test_level_now_rule`: saved level 4 → `level_now == 4`; saved 0, last `difficulty_level` 3 → 3; saved 0, last `difficulty_level` 0, first `start_level` 2 → 2; all 0 → `level_now == 1` and `start_level == 1`.
  - `test_history_newest_first`: `history` `started_at` strictly descending; same size as results.
  - `test_unplayed`: `unplayed` = catalog games allowed for the group minus those with results, catalog order.
  - `test_played_game_outside_age_keeps_its_row`: a result for a game not allowed for the given group → it has a row and is not in `unplayed`.
  - `test_unknown_game_result`: a result with game id `"removed-game"` → counted in `games_played`/`seconds`/`history`, no row.
  - `test_no_results`: empty input → zeros, `last_played == ""`, no rows, empty history, `unplayed` = all games allowed for the group.
  - `test_focus_choices`: `focus_choices[0] == ""`; every other id is `on_path_game`; an off-path game (e.g. `"quest"`, `"garden-row"`) never appears; a path game not allowed for the group appears only when it is the current focus.
  - `test_week_matches_summary`: `week == WeeklySummary.build(results, now, 0, group)`.
  - `test_game_state_child_report` (uses the active child): `GameState.child_report(id, now, 0).games_played == GameState.results_for(id).size()` and `.stops_finished == GameState.adventure_view(id).current()`.
- [ ] **Step 2: Run the suite; expect failures only in `test_child_report.gd`.**
- [ ] **Step 3: Implement** `child_report.gd` and `GameState.child_report` per the Interfaces block and rules; delete `test_focus_choices_skip_off_path` from `test_review_fixes.gd`.
- [ ] **Step 4: Run the suite; expect `ALL PASSED (n)`.**
- [ ] **Step 5: Commit**: "ChildReport: every number the Progress panel shows, tested without the panel".

---

### Task 3: The Progress panel draws from the report

**Files:**
- Modify: `scenes/parent/progress_panel.gd`
- Modify: `docs/07-parent-dashboard.md` (one plain line: the numbers come from `ChildReport`)

**Interfaces:**
- Consumes: Task 2's `GameState.child_report(...)`, `ChildReport` fields and `ChildReport.Row`; Task 1's `GameResult`.
- Produces: `static func session_text(result: GameResult, level_name: String) -> String`, `static func mode_text(result: GameResult) -> String`, `static func is_completed(result: GameResult) -> bool`; `ProgressPanel.good_share` removed (use `result.good_share()`).

The panel builds one report per `_build()` (`GameState.child_report(_player_id, now_unix, bias)`, with `now_unix`/`bias` read as today) and passes it to each card. Every number, list and level it shows comes from the report: header tiles and "Last played", the week card (week, day chart, area bars), the games card (rows, unplayed, level text, LevelTrack's start and now), the path card's stops and treasures, the focus choices, and the history (paging stays in the panel over `report.history`). `_level_now` and `_level_text`'s own level arithmetic are removed; `_level_text` keeps only the wording, taking `start_level` and `level_now`. The panel no longer calls `GameState.results_for` or `level_for`, and no longer reads saved-result keys as strings. Land picture/name (PathPlanner scenery) stays as is.

- [ ] **Step 1: Check the panel's smoke test still covers building it**: `tests/test_path_skip.gd` (~line 95) creates a `ProgressPanel`; read it and note what it asserts. No new test: the report's numbers are covered in Task 2.
- [ ] **Step 2: Rewrite the panel** as above.
- [ ] **Step 3: Checks**: `grep -n 'results_for\|level_for\|\.get("' scenes/parent/progress_panel.gd` prints no result-key or results reads (player-profile reads such as `player.get("avatar")` may stay); `grep -rn 'ProgressPanel.good_share' scripts scenes tests` prints nothing.
- [ ] **Step 4: Run the suite; expect `ALL PASSED (n)`** with the same n as after Task 2.
- [ ] **Step 5: Doc line** in `docs/07-parent-dashboard.md`.
- [ ] **Step 6: Commit**: "Progress panel draws from ChildReport".
