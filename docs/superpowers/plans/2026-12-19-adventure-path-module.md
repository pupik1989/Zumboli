# Adventure Path Module Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Every rule about a child's Adventure path lives in one pure module (`AdventurePath`), screens read a `PathSnapshot`, and a `PathTicket` replaces the hidden begin/end "running stop" state.

**Architecture:** `AdventurePath` is static functions over the saved path Dictionary (changes in place, returns bool). `GameState` keeps ownership of saving and exposes four commands that call the core then save. Games carry a `PathTicket` from PathMap into `record_session`.

**Tech Stack:** Godot 4.7, GDScript (static typing, tabs). Tests: `res://tests/test_*.gd` (RefCounted, `failures`, `check()`, optional `setup(host)`) via `tests/test_runner.tscn`, in the `ctg_art_test` user dir (override.cfg), never the real save.

**Spec:** `docs/superpowers/specs/2026-12-19-adventure-path-module-design.md`

## Global Constraints
- Saved path format unchanged: `{"step", "seed", "stops", "focus", "familiesFrom", "skip"}`; stop records `{"step", "gameId", "startedAt"?, "completedAt", "skipped"?}`. Old saves (missing keys) must load.
- Pure core files must not touch `GameState`, the scene tree, `Time` or `randi()`: time and seed come in as arguments.
- Not a git repo: no commit steps.
- Test command: write override.cfg, `Godot --headless --import`, `Godot --path . --headless res://tests/test_runner.tscn`, remove override.cfg; expect `ALL PASSED (n)`.
- Tests that touch GameState back up the path Dictionary with `duplicate(true)` and restore with `clear()` + `merge()` + `save_data()` (existing pattern). Never delete or replace `user://save.json`.

## Review Focus
- An old save with no `focus`/`familiesFrom`/`stops`, or a finished stop whose `gameId` is no longer in GameCatalog, shows the planner's game — Task 1 `test_old_and_unknown_records`.
- A run saved part-way (app paused) and then finished moves the child on exactly once; a finished run saved twice moves once — Task 2 `test_resave_moves_once`.
- The active child changes while a game is running: the ticket's child is not the one recorded, nobody moves — Task 2 `test_ticket_for_other_child_does_nothing`.
- A parent sets focus while the child stands on stop N: stop N keeps its game — Task 1 `test_focus_starts_after_current`.
- Skip on a step that is not current (double tap, stale screen) changes nothing — Task 1 `test_skip_only_current`.

---

### Task 1: Pure core — `AdventurePath` + `PathSnapshot`

**Files:**
- Create: `scripts/core/adventure_path.gd`, `scripts/core/path_snapshot.gd`
- Test: `tests/test_adventure_path.gd` (no `setup(host)` needed; never touches GameState)

**Interfaces:**
- Consumes: `PathPlanner.game_at(step, seed, focus, group, families_from)`, `PathPlanner.games(count, …)`, `GameCatalog.find(id)`.
- Produces:
  - `class_name AdventurePath` (extends RefCounted, static only)
    - `static func empty(path_seed: int) -> Dictionary` → `{"step": 0, "seed": path_seed, "stops": [], "focus": [], "familiesFrom": 0}`
    - `static func game_at(path: Dictionary, step: int, group: String) -> String` — for `step < path.step`, the saved stop's `gameId` if GameCatalog knows it; otherwise the planner's.
    - `static func view(path: Dictionary, group: String) -> PathSnapshot`
    - `static func finish(path: Dictionary, step: int, game_id: String, started_at: String, now: String) -> bool` — only if `step == path.step`; appends `{step, gameId, startedAt, completedAt: now}`, `step += 1`.
    - `static func skip(path: Dictionary, step: int, group: String, now: String) -> bool` — only if `step == path.step`; appends `{step, gameId: game_at(...), skipped: true, completedAt: now}`, `step += 1`.
    - `static func set_focus(path: Dictionary, game_id: String) -> bool` — `""` or a GameCatalog id; no-op (false) if unknown or already the focus; appends `{"from": step + 1, "game": game_id}`.
    - `static func focus(path: Dictionary) -> String` — `PathPlanner.current_focus(path.get("focus", []))`.
  - `class_name PathSnapshot` (extends RefCounted): `var path_seed: int`, `var current: int`, `func game_at(step: int) -> String` (any step ≥ 0; caches `PathPlanner.games` in growing batches), `func is_skipped(step: int) -> bool`, `func stops_since(iso: String) -> int` (finished, not skipped, `completedAt >= iso`). Holds its own `duplicate(true)` of the path.

- [ ] **Step 1: Write the failing tests** in `tests/test_adventure_path.gd`:

```gdscript
func _path(step: int) -> Dictionary:
	var p: Dictionary = AdventurePath.empty(1234)
	p["step"] = step
	return p

func test_empty_path() -> void:
	var p := AdventurePath.empty(7)
	check(p == {"step": 0, "seed": 7, "stops": [], "focus": [], "familiesFrom": 0}, "empty path shape")

func test_ahead_comes_from_planner() -> void:
	var p := _path(0)
	for s: int in 12:
		check(AdventurePath.game_at(p, s, "") == PathPlanner.game_at(s, 1234, [], "", 0), "stop %d planned" % s)

func test_finished_stop_keeps_its_game() -> void:
	var p := _path(0)
	var played: String = "memory-challenge" if AdventurePath.game_at(p, 0, "") != "memory-challenge" else "space-focus"
	check(AdventurePath.finish(p, 0, played, "2026-12-19T10:00:00", "2026-12-19T10:05:00"), "current stop finishes")
	check(int(p["step"]) == 1, "moved on")
	check(AdventurePath.game_at(p, 0, "") == played, "history wins over the planner")
	check(AdventurePath.view(p, "").game_at(0) == played, "snapshot agrees")

func test_finish_only_current() -> void:
	var p := _path(3)
	check(not AdventurePath.finish(p, 2, "space-focus", "a", "b"), "old stop")
	check(not AdventurePath.finish(p, 4, "space-focus", "a", "b"), "future stop")
	check(int(p["step"]) == 3 and (p["stops"] as Array).is_empty(), "nothing changed")

func test_skip_only_current() -> void:
	var p := _path(2)
	check(AdventurePath.skip(p, 2, "", "now"), "current stop skips")
	var rec: Dictionary = (p["stops"] as Array).back()
	check(int(rec["step"]) == 2 and bool(rec["skipped"]) and str(rec["gameId"]) == AdventurePath.game_at(_path(2), 2, ""), "skip record")
	check(not AdventurePath.skip(p, 2, "", "now"), "same stop twice")
	check(int(p["step"]) == 3, "moved once")
	check(AdventurePath.view(p, "").is_skipped(2) and not AdventurePath.view(p, "").is_skipped(1), "snapshot knows skipped")

func test_focus_starts_after_current() -> void:
	var p := _path(5)
	var at_five: String = AdventurePath.game_at(p, 5, "")
	check(AdventurePath.set_focus(p, "space-focus"), "focus set")
	check(AdventurePath.focus(p) == "space-focus", "focus read back")
	check(int((p["focus"] as Array).back()["from"]) == 6, "starts after the current stop")
	check(AdventurePath.game_at(p, 5, "") == at_five, "current stop keeps its game")
	check(not AdventurePath.set_focus(p, "space-focus"), "same focus is a no-op")
	check(not AdventurePath.set_focus(p, "no-such-game"), "unknown game is a no-op")
	check(AdventurePath.set_focus(p, ""), "clearing focus works")

func test_old_and_unknown_records() -> void:
	var old: Dictionary = {"step": 1, "seed": 1234, "stops": [{"step": 0, "gameId": "removed-game", "completedAt": "x"}]}
	check(AdventurePath.game_at(old, 0, "") == PathPlanner.game_at(0, 1234, [], "", 0), "unknown gameId falls back to the planner")
	check(AdventurePath.view(old, "").current == 1, "missing keys load")

func test_stops_since_counts_played_only() -> void:
	var p := _path(0)
	AdventurePath.finish(p, 0, AdventurePath.game_at(p, 0, ""), "s", "2026-12-18T09:00:00")
	AdventurePath.skip(p, 1, "", "2026-12-18T09:10:00")
	AdventurePath.finish(p, 2, AdventurePath.game_at(p, 2, ""), "s", "2026-12-01T09:00:00")
	check(AdventurePath.view(p, "").stops_since("2026-12-12T00:00:00") == 1, "one played stop this week")

func test_snapshot_is_a_copy() -> void:
	var p := _path(0)
	var snap := AdventurePath.view(p, "")
	AdventurePath.skip(p, 0, "", "now")
	check(snap.current == 0 and not snap.is_skipped(0), "snapshot does not change with the path")
```

- [ ] **Step 2: Run tests → fail** (`AdventurePath` not declared).
- [ ] **Step 3: Implement** `scripts/core/adventure_path.gd` and `scripts/core/path_snapshot.gd` with the signatures above. Move the "history wins" loop from `PathView.set_current` (`scenes/path/path_view.gd:219-227`) into `PathSnapshot`; `AdventurePath.game_at` uses `view(path, group).game_at(step)` or the same helper, so the rule exists once.
- [ ] **Step 4: Run tests → `ALL PASSED`** (existing tests untouched).

---

### Task 2: `PathTicket` and GameState commands

**Files:**
- Create: `scripts/core/path_ticket.gd`
- Modify: `scripts/autoload/game_state.gd` (lines ~36-42 vars, 330-421 record/begin/end/skip, 471-490 focus, 789-790 `_empty_path`)
- Modify: `scripts/core/mini_game.gd` (add `path_ticket` + `_record`), `scripts/core/round_game.gd:220`, and the five `GameState.record_session(` calls in `memory_challenge.gd:238`, `pattern_train.gd:284`, `space_focus.gd:336`, `stop_and_go.gd:325`, `animal_sorting.gd:352`
- Test: `tests/test_path_ticket.gd` (uses GameState; back up/restore the path per Global Constraints)

**Interfaces:**
- Consumes: everything Task 1 produces.
- Produces:
  - `class_name PathTicket` (extends RefCounted): `var player_id: String`, `var step: int`, `var game_id: String`.
  - `GameState.start_current_stop() -> PathTicket` — active child, their current step, `AdventurePath.game_at(path, step, age_group())`.
  - `GameState.record_session(result: GameResult, next_level: int, decisions: Array[Dictionary], ticket: PathTicket = null) -> void` — with a ticket whose `player_id == active id` and `game_id == result.game_id`: entry gets `"pathStep": ticket.step`; if `result.completed`, `AdventurePath.finish(path, ticket.step, result.game_id, result.started_at, now)`. Without a ticket: no path change.
  - `GameState.skip_current_stop() -> bool` — `AdventurePath.skip(path, path.step, age_group(), now)` then save.
  - `GameState.adventure_view(player_id: String = "") -> PathSnapshot` — that child's age group (`_clean_group` of their profile; active child → `age_group()`).
  - `GameState.set_path_focus` / `path_focus` keep their signatures, delegate to `AdventurePath.set_focus` / `focus`.
  - `MiniGame.path_ticket: PathTicket = null` (set by PathMap before `add_child`), `MiniGame._record(result: GameResult, next_level: int, decisions: Array[Dictionary]) -> void` → `GameState.record_session(result, next_level, decisions, path_ticket)`.
  - Removed: `begin_path_stop`, `end_path_stop`, `skip_path_stop`, `_path_stop`, `_path_stop_game`, `_path_stop_player`. `_empty_path()` becomes `AdventurePath.empty(randi())`.

- [ ] **Step 1: Write the failing tests** in `tests/test_path_ticket.gd` (`setup(host)`; each test backs up `GameState.path()` and restores it at the end):

```gdscript
func _result(game_id: String, started: String, completed: bool) -> GameResult:
	var r := GameResult.new()
	r.game_id = game_id
	r.started_at = started
	r.completed = completed
	r.total_trials = 3
	return r

func test_finished_run_moves_on() -> void:
	var from: int = GameState.adventure_view().current
	var t := GameState.start_current_stop()
	check(t.step == from and t.game_id == GameState.adventure_view().game_at(from), "ticket names the current stop")
	GameState.record_session(_result(t.game_id, "T1", true), 1, [], t)
	check(GameState.adventure_view().current == from + 1, "moved on")
	check(int(GameState.results_for(t.player_id, t.game_id).back()["pathStep"]) == from, "result tagged")

func test_part_way_run_stays() -> void:
	var from: int = GameState.adventure_view().current
	var t := GameState.start_current_stop()
	GameState.record_session(_result(t.game_id, "T2", false), 1, [], t)
	check(GameState.adventure_view().current == from, "left part-way: stays")

func test_resave_moves_once() -> void:
	var from: int = GameState.adventure_view().current
	var t := GameState.start_current_stop()
	GameState.record_session(_result(t.game_id, "T3", false), 1, [], t)
	GameState.record_session(_result(t.game_id, "T3", true), 1, [], t)
	GameState.record_session(_result(t.game_id, "T3", true), 1, [], t)
	check(GameState.adventure_view().current == from + 1, "moved exactly once")

func test_no_ticket_no_move() -> void:
	var from: int = GameState.adventure_view().current
	GameState.record_session(_result("space-focus", "T4", true), 1, [])
	check(GameState.adventure_view().current == from, "free play does not move the path")

func test_ticket_for_other_child_does_nothing() -> void:
	var from: int = GameState.adventure_view().current
	var t := GameState.start_current_stop()
	t.player_id = "someone-else"
	GameState.record_session(_result(t.game_id, "T5", true), 1, [], t)
	check(GameState.adventure_view().current == from, "another child's ticket moves nobody")

func test_skip_current_stop() -> void:
	var from: int = GameState.adventure_view().current
	check(GameState.skip_current_stop(), "skips")
	var view := GameState.adventure_view()
	check(view.current == from + 1 and view.is_skipped(from), "saved as skipped")
```

Results added by these tests go to the test user dir only; also restore `results`/`adaptationLog` lengths if a test asserts counts elsewhere (check `test_runner` output for knock-on failures).

- [ ] **Step 2: Run tests → fail** (`start_current_stop` not found).
- [ ] **Step 3: Implement** the GameState commands and `PathTicket`; replace the path block in `record_session` (`game_state.gd:357-368`) with the ticket check + `AdventurePath.finish`. Add `MiniGame.path_ticket` + `_record`; change the 7 `GameState.record_session(` call sites (6 games/RoundGame + `MiniGame.save_unfinished`) to `_record(`.
- [ ] **Step 4: Update `tests/test_path_skip.gd:43`**: replace `GameState.skip_path_stop(from, "x")` check with nothing (Task 1 `test_skip_only_current` covers it).
- [ ] **Step 5: Run tests → `ALL PASSED`.** PathMap will not compile yet if it still calls removed functions: do Step 3 of Task 3 for `path_map.gd:68,202,218,228` (switch to `start_current_stop`/`skip_current_stop`, drop `end_path_stop`) in this task so the suite runs.

---

### Task 3: Screens read a `PathSnapshot`

**Files:**
- Modify: `scenes/path/path_view.gd` (`setup`, `set_current`, vars 133-147, 194-229), `scenes/path/path_map.gd` (48-50, 80-83, 197-244), `scenes/parent/progress_panel.gd` (72, 300-320, 396-402)
- Modify tests: `tests/test_path_pages.gd:22,66`, `tests/test_path_drag.gd:32`
- Test: add `test_view_uses_snapshot` to `tests/test_path_pages.gd`

**Interfaces:**
- Consumes: `PathSnapshot`, `GameState.adventure_view`, `GameState.start_current_stop`, `GameState.skip_current_stop`.
- Produces:
  - `PathView.setup(path: PathSnapshot) -> void` (replaces the 6-argument form and `set_current`; `current_step()`, `is_skipped()` unchanged for callers). PathView keeps `_seed = path.path_seed` for its decor RNGs and reads games via `path.game_at(step)`.
  - Test helper (in each path test): `AdventurePath.view(_at(1234, step), "")` where `_at` builds `AdventurePath.empty(1234)` with `"step"` set.

- [ ] **Step 1: Write the failing test** in `tests/test_path_pages.gd`:

```gdscript
func test_view_uses_snapshot() -> void:
	var p: Dictionary = AdventurePath.empty(1234)
	p["step"] = 3
	AdventurePath.skip(p, 3, "", "now")
	var view := PathView.new()
	_host.add_child(view)
	view.size = Vector2(720, 100)
	view.setup(AdventurePath.view(p, ""))
	check(view.current_step() == 4, "current from the snapshot")
	check(view.is_skipped(3), "skipped from the snapshot")
	view.queue_free()
```

and change `_view()` / the other `view.setup(1234, n)` calls to `view.setup(AdventurePath.view(<path at step n>, ""))`.
- [ ] **Step 2: Run tests → fail** (setup arity).
- [ ] **Step 3: Implement** `PathView.setup(path: PathSnapshot)`; delete `_focus`, `_stops`, `_group`, `_families_from`, `_games`, `_skipped` and the history loop. PathMap: `path_view.setup(GameState.adventure_view())` in `_ready` and after moving on (replaces `set_current(now)` at 244, keep the no-flicker order); `_game_id()` → `GameState.adventure_view().game_at(_step())`; `_start_game` sets `_game.path_ticket = GameState.start_current_stop()`; `_skip_stop` → `GameState.skip_current_stop()`; `_move_on` reads `GameState.adventure_view().current`. ProgressPanel: one `var snap := GameState.adventure_view(_player_id)` per card; `stops this week` → `snap.stops_since(week_ago)`; both `view.setup(...)` → `view.setup(GameState.adventure_view(_player_id))`; `_set_focus` drops its `path` parameter.
- [ ] **Step 4: Check no raw path use is left outside GameState/tests:** `grep -rnE "GameState\.path(_for)?\(|\"familiesFrom\"|\"seed\"\]" scenes scripts --include=*.gd | grep -v autoload/game_state.gd` → no output.
- [ ] **Step 5: Run tests → `ALL PASSED`** (includes `test_path_skip`, `test_buddies`, `test_path_drag` against the real PathMap).
- [ ] **Step 6: Manual check** (run the project): play one stop to the end → child walks on; Skip → stop faded, no flicker; parent area → Adventure path card shows the same stop, "stops this week" and the small path; set "More of one game" → the small path updates in place.
