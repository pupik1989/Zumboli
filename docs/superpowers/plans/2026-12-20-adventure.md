# Adventure Module Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** One `Adventure` module answers every question about a child's Adventure path: the game at a stop, the stop's state, the current stop, tickets, finishing, skipping and focus. It replaces `AdventurePath` and `PathSnapshot`, and `PathView` draws from its named stop states.

**Architecture:** `Adventure` (RefCounted, `scripts/core/adventure.gd`) wraps one child's path Dictionary plus their age group. `PlayerProgress.adventure(group)` builds one over the live Dictionary, so changes land in the save data. `GameState.adventure_view(id)` builds one over a deep copy for screens. `PathPlanner` keeps the game order, the scenery and the treasure rule. `PathTicket` stays a three-field value; its rules move into `Adventure`.

**Tech Stack:** Godot 4.7, typed GDScript, project test runner `tests/test_runner.tscn`.

**Spec:** The grilling decisions Q1–Q12 from this conversation (no separate spec file):
- Q1 Scope: merge AdventurePath + PathSnapshot; named stop state; ticket rules move in. Scenery stays in PathPlanner (later candidate "Split PathView").
- Q2 `scripts/core/adventure.gd`, `class_name Adventure`; AdventurePath and PathSnapshot deleted; GLOSSARY.md "Adventure" section (already written).
- Q3 One object that reads and changes the path. Changes: `finish`, `skip`, `set_focus`, `set_skip_on`. Questions: `game_at`, `stop_state`, `current`, `stops_since`, `focus`. Screens get `GameState.adventure_view()`, built over a copy.
- Q4 `stop_state(step) -> StopState`, enum `PLAYED, SKIPPED, CURRENT, COMING_UP, LOCKED`; PathView switches on it in `_draw_stop`, `_draw_pad_stop` and the treasure fade; drawing looks the same.
- Q5 `PathTicket` stays as a typed value; `Adventure` issues (`ticket`) and accepts (`accept`) tickets; `PlayerProgress.record_session` calls `accept`.
- Q6 Save format v2 unchanged; map, Skip and Progress panel behave the same. GameState keeps `start_current_stop`, `skip_current_stop`, `path_focus`, `set_path_focus`, `path_skip_on`, `set_path_skip_on`; only `adventure_view()`'s return type changes.
- Q8 `PlayerProgress.adventure(group)`, fresh on each call over the live path; `PlayerProgress.path()` is removed; `set_focus` clears the stored game plan.
- Q9 `GameState.path_for()` and `GameState.path()` removed; tests use `adventure_view(id)` and `snapshot`/`restore`.
- Q10 `PathView.is_skipped()` removed; tests ask `GameState.adventure_view().stop_state(step)`.
- Q11 Pinned edges: step < 0 is LOCKED; a finished stop marked skipped is SKIPPED even if its game left GameCatalog; COMING_UP is exactly 1–2 past current.
- Q12 `test_adventure_path.gd` becomes `test_adventure.gd`; treasure rule stays in PathPlanner.

**Ruling made while planning (Q5 detail):** `accept` returns an `int` rather than a `bool`, because a result left part-way still has to carry `"pathStep"` without moving the child on: `accept(ticket: PathTicket, player_id: String, result: GameResult, now: String) -> int` returns the ticket's step when the ticket is for this child and this game (otherwise -1), and moves the child on only when `result.completed` and that step is the current stop.

## Global Constraints

- Never replace or delete the user's real save (`user://save.json`). Tests run only through `tests/test_runner.tscn` (user dir `ctg_art_test`, MemoryStore).
- Save JSON is unchanged: path keys `step`, `seed`, `stops` (records `step`, `gameId`, `startedAt`, `completedAt`, `skipped`), `focus`, `familiesFrom`, `skip`; `_SAVE_VERSION` stays `2`.
- Public `GameState` methods keep their names, parameters and return types, except: `adventure_view()` returns `Adventure`, and `path_for()`/`path()` are removed.
- The map, Skip, treasures and the Progress panel look and behave exactly as today.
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
then `/Users/kodeshpopik/Downloads/Godot.app/Contents/MacOS/Godot --headless --import --path .`, then `/Users/kodeshpopik/Downloads/Godot.app/Contents/MacOS/Godot --path . --headless res://tests/test_runner.tscn`, then delete `override.cfg`. It takes about 3 minutes; run it in the background with a kill watchdog (`pkill -f test_runner.tscn`), and kill any watchdog you start once the run ends. Read every `FAIL` line and the last line (`ALL PASSED (n)` or `FAILED k`). "Resources still in use at exit" / ObjectDB leak lines are old noise. Baseline: `ALL PASSED (208)`.

## Review Focus

1. A screen must never change the save through what it reads: `adventure_view()` is a copy. Pinned by `test_view_is_a_copy` (Task 2).
2. A parent changes focus after the plan was read: the stop after the current one must show the new focus game straight away, and the current stop keeps its game. Pinned by `test_focus_clears_the_plan` (Task 1).
3. A stale ticket (the child moved on, or another child or game): the result still carries `"pathStep"` when child and game match, but the child never moves twice. Pinned by `test_accept_rules` (Task 1).
4. Old saves: a finished stop whose game left GameCatalog is PLAYED with the planner's game, or SKIPPED if marked skipped; missing keys load. Pinned by `test_old_and_unknown_records` (Task 1).
5. An unknown child id: `adventure_view` gives an empty path at stop 0, `path_skip_on` is true, `set_path_skip_on`/`set_path_focus` do nothing and create no progress. Pinned by `test_unknown_child` (Task 2).

---

### Task 1: The `Adventure` module

Builds the new module next to the old ones; nothing uses it yet.

**Files:**
- Create: `scripts/core/adventure.gd`
- Create: `tests/test_adventure.gd` (port every test of `tests/test_adventure_path.gd` to the new interface, plus the new tests below). Leave `test_adventure_path.gd` in place; Task 2 deletes it.

**Interfaces:**
- Consumes: `PathPlanner.games(count, seed, focus, group, families_from) -> Array[String]`, `PathPlanner.game_at(...)`, `PathPlanner.current_focus(focus: Array) -> String`, `GameCatalog.find(id) -> Dictionary`, `PathTicket` (fields `player_id`, `step`, `game_id`), `GameResult` (`game_id`, `started_at`, `completed`).
- Produces (Tasks 2–3 rely on these exact names):
  - `enum StopState { PLAYED, SKIPPED, CURRENT, COMING_UP, LOCKED }` (inside `Adventure`: `Adventure.StopState.PLAYED` …)
  - `static func empty_path(path_seed: int) -> Dictionary`: same shape as `AdventurePath.empty` today: `{"step": 0, "seed": s, "stops": [], "focus": [], "familiesFrom": 0}`.
  - `func _init(path: Dictionary, group: String)`: wraps `path` **live** (no copy). Callers that want a copy pass `path.duplicate(true)`.
  - `var path_seed: int` (read-only use), `func current() -> int` (`maxi(0, step)`).
  - `func game_at(step: int) -> String`, `func stop_state(step: int) -> StopState`, `func stops_since(iso: String) -> int`, `func focus() -> String`, `func skip_on() -> bool` (`"skip"`, default true).
  - `func finish(step: int, game_id: String, started_at: String, now: String) -> bool`, `func skip(step: int, now: String) -> bool`, `func set_focus(game_id: String) -> bool`, `func set_skip_on(on: bool) -> void`.
  - `func ticket(player_id: String) -> PathTicket` (step = `current()`, game = `game_at(current())`).
  - `func accept(ticket: PathTicket, player_id: String, result: GameResult, now: String) -> int` (see the ruling above; a null ticket returns -1).

Behaviour carried over exactly from `AdventurePath` + `PathSnapshot`: a finished stop keeps its saved game only if GameCatalog still knows it (else the planner's); planned games are grown in batches (`maxi(step + 1, maxi(size * 2, 16))`); finish/skip only on the current stop and return false otherwise; `set_focus` rejects unknown games and the focus already on, and appends `{"from": step + 1, "game": id}`; `stops_since` counts played (not skipped) stops with `completedAt >= iso`. Read the saved records on each call or cache them — but any cache must be cleared by `finish`, `skip` and `set_focus`, because the object is live.

`stop_state(step)`: `step < 0` → LOCKED; `step < current()` → SKIPPED if a stop record for that step has `"skipped": true`, else PLAYED; `step == current()` → CURRENT; `step - current() <= 2` → COMING_UP; otherwise LOCKED.

- [ ] **Step 1: Write the failing tests** in `tests/test_adventure.gd` (same harness shape as `test_adventure_path.gd`: `failures`, `check()`, `test_*` methods). The port of each old test keeps its name and assertions, rewritten on `Adventure.new(p, "")`. New tests:

```gdscript
func test_stop_states() -> void:
	var p: Dictionary = Adventure.empty_path(1234)
	var a: Adventure = Adventure.new(p, "")
	check(a.finish(0, a.game_at(0), "s", "2026-12-19T10:00:00"), "stop 0 played")
	check(a.skip(1, "2026-12-19T10:10:00"), "stop 1 skipped")
	check(a.stop_state(-1) == Adventure.StopState.LOCKED, "below 0 is locked")
	check(a.stop_state(0) == Adventure.StopState.PLAYED, "played")
	check(a.stop_state(1) == Adventure.StopState.SKIPPED, "skipped")
	check(a.stop_state(2) == Adventure.StopState.CURRENT, "current")
	check(a.stop_state(3) == Adventure.StopState.COMING_UP, "1 ahead")
	check(a.stop_state(4) == Adventure.StopState.COMING_UP, "2 ahead")
	check(a.stop_state(5) == Adventure.StopState.LOCKED, "3 ahead is locked")


func test_old_and_unknown_records() -> void:
	var old: Dictionary = {"step": 2, "seed": 1234, "stops": [
		{"step": 0, "gameId": "removed-game", "completedAt": "x"},
		{"step": 1, "gameId": "removed-game", "skipped": true, "completedAt": "x"}]}
	var a: Adventure = Adventure.new(old, "")
	check(a.game_at(0) == PathPlanner.game_at(0, 1234, [], "", 0), "unknown gameId falls back to the planner")
	check(a.stop_state(0) == Adventure.StopState.PLAYED, "unknown game, played")
	check(a.stop_state(1) == Adventure.StopState.SKIPPED, "unknown game, skipped")
	check(a.current() == 2, "missing keys load")


func test_focus_clears_the_plan() -> void:
	var p: Dictionary = Adventure.empty_path(1234)
	p["step"] = 5
	var a: Adventure = Adventure.new(p, "")
	var at_five: String = a.game_at(5)
	for s: int in 20:
		a.game_at(s)  # fill the stored plan
	check(a.set_focus("space-focus"), "focus set")
	check(a.game_at(5) == at_five, "current stop keeps its game")
	var fresh: Adventure = Adventure.new(p, "")
	for s: int in 20:
		check(a.game_at(s) == fresh.game_at(s), "stop %d follows the new focus" % s)


func test_ticket_is_for_the_current_stop() -> void:
	var p: Dictionary = Adventure.empty_path(1234)
	p["step"] = 4
	var t: PathTicket = Adventure.new(p, "").ticket("p1")
	check(t.player_id == "p1" and t.step == 4 and t.game_id == Adventure.new(p, "").game_at(4), "ticket for stop 4")


func test_accept_rules() -> void:
	var p: Dictionary = Adventure.empty_path(1234)
	var a: Adventure = Adventure.new(p, "")
	var t: PathTicket = a.ticket("p1")
	var left: GameResult = _result(t.game_id, false)
	check(a.accept(t, "p1", left, "now") == 0 and a.current() == 0, "left part-way: step reported, child stays")
	check(a.accept(t, "p2", _result(t.game_id, true), "now") == -1 and a.current() == 0, "other child: nothing")
	check(a.accept(t, "p1", _result("other-game", true), "now") == -1 and a.current() == 0, "other game: nothing")
	check(a.accept(null, "p1", _result(t.game_id, true), "now") == -1, "no ticket: nothing")
	check(a.accept(t, "p1", _result(t.game_id, true), "now") == 0 and a.current() == 1, "finished: moved on")
	check(a.accept(t, "p1", _result(t.game_id, true), "now") == 0 and a.current() == 1, "stale ticket: step reported, not moved twice")


func test_skip_on() -> void:
	var a: Adventure = Adventure.new(Adventure.empty_path(1), "")
	check(a.skip_on(), "skip defaults on")
	a.set_skip_on(false)
	check(not a.skip_on(), "turned off")


func _result(game_id: String, completed: bool) -> GameResult:
	var r: GameResult = GameResult.new()
	r.game_id = game_id
	r.started_at = "2026-12-19T10:00:00"
	r.completed = completed
	return r
```

The old `test_snapshot_is_a_copy` is not ported here (the copy now happens in `GameState.adventure_view`; Task 2 tests it). If `"other-game"` makes `accept` reject only because it differs from `t.game_id`, that is the intent.

- [ ] **Step 2: Run the suite; expect `test_adventure.gd` failures** (`Adventure` not found / parse errors there), everything else passing.
- [ ] **Step 3: Implement `scripts/core/adventure.gd`** per the Interfaces block and the rules above. Class doc comment: what it is, that it wraps the Dictionary live, that it never saves or reads the clock.
- [ ] **Step 4: Run the suite; expect `ALL PASSED (n)`** with n above 208.
- [ ] **Step 5: Commit** `scripts/core/adventure.gd`, `tests/test_adventure.gd` (and the `.uid` files Godot made): "Adventure: one module for a child's path, stop states and tickets".

---

### Task 2: Everything uses `Adventure`; the old modules go

**Files:**
- Modify: `scripts/core/player_progress.gd` (empty progress uses `Adventure.empty_path`; add `adventure(group)`; remove public `path()` — keep a private `_path()` if useful; `record_session` calls `accept`)
- Modify: `scripts/autoload/game_state.gd` (path methods at lines ~67–80, ~151–191, ~235–247; doc comment at ~410)
- Modify: `scenes/path/path_view.gd` (only the type: `var _path: Adventure`, `setup(path: Adventure)`, `_path.current` → `_path.current()`; keep `is_skipped` working for now via `stop_state`), `scenes/path/path_map.gd`, `scenes/parent/progress_panel.gd` (types and `.current` → `.current()`)
- Modify tests: `tests/test_player_progress.gd`, `tests/test_path_ticket.gd`, `tests/test_path_skip.gd`, `tests/test_buddies.gd`, `tests/test_path_pages.gd`, `tests/test_path_drag.gd`, `tests/test_game_state_progress.gd` (new tests below)
- Delete: `scripts/core/adventure_path.gd`, `scripts/core/path_snapshot.gd`, `tests/test_adventure_path.gd` (and their `.uid` files)

**Interfaces:**
- Consumes: everything Task 1 produced.
- Produces:
  - `PlayerProgress.adventure(group: String) -> Adventure` (over the live path Dictionary).
  - `GameState.adventure_view(player_id: String = "") -> Adventure` (over `path.duplicate(true)`; an unknown child gets `Adventure.new(Adventure.empty_path(randi()), group)`).
  - Unchanged signatures: `path_skip_on(player_id := "") -> bool`, `set_path_skip_on(player_id, on)`, `start_current_stop() -> PathTicket`, `skip_current_stop() -> bool`, `path_focus(player_id) -> String`, `set_path_focus(player_id, game_id)`, `record_session(...)`.
  - Removed: `GameState.path_for()`, `GameState.path()`, `PlayerProgress.path()`.

Scene tests that changed the path and put it back (`path.clear(); path.merge(saved)`) switch to `var saved: Dictionary = GameState.snapshot(id)` … `GameState.restore(id, saved)`, where `id` is the active child's `playerId`. Reads of `GameState.path()["step"]`/`["stops"]` become `GameState.adventure_view().current()` / `.stop_state(from)`. `test_path_ticket.gd` (~line 87) called `is_skipped` on the view itself, which `Adventure` does not have: it becomes `view.stop_state(from) == Adventure.StopState.SKIPPED` here. `PathView.is_skipped` stays until Task 3. `test_path_skip`'s "the setting lives in the child's path" check reads `GameState.snapshot(child)["path"]["skip"]`. Tests that built a view from a Dictionary use `Adventure.new(p, "")`.

- [ ] **Step 1: Write the failing tests** in `tests/test_game_state_progress.gd`:

```gdscript
func test_view_is_a_copy() -> void:
	var id: String = str(GameState.active_player()["playerId"])
	var saved: Dictionary = GameState.snapshot(id)
	var view: Adventure = GameState.adventure_view()
	var from: int = view.current()
	view.skip(from, "now")
	view.set_skip_on(not view.skip_on())
	check(GameState.adventure_view().current() == from, "a screen's skip does not reach the save")
	check(GameState.snapshot(id) == saved, "the saved path is unchanged")
	check(GameState.skip_current_stop(), "the real skip works")
	var after: Adventure = GameState.adventure_view()
	check(after.current() == from + 1 and after.stop_state(from) == Adventure.StopState.SKIPPED, "saved as skipped")
	GameState.restore(id, saved)


func test_unknown_child() -> void:
	var view: Adventure = GameState.adventure_view("no-such-child")
	check(view.current() == 0, "an empty path")
	check(GameState.path_skip_on("no-such-child"), "skip on")
	GameState.set_path_skip_on("no-such-child", false)
	GameState.set_path_focus("no-such-child", "space-focus")
	check(GameState.progress_of("no-such-child") == null, "no progress made")
```

- [ ] **Step 2: Run the suite; expect failures** in `test_game_state_progress.gd` (adventure_view returns PathSnapshot: no `current()`/`stop_state`).
- [ ] **Step 3: Switch `PlayerProgress` and `GameState`** to `Adventure` per the Interfaces block; `record_session` sets `entry["pathStep"]` from `accept(...)` when it is ≥ 0. `start_current_stop` = `progress.adventure(age_group()).ticket(id)`; `skip_current_stop` = `progress.adventure(age_group()).skip(current, now)`. GameState passes `AgeGroups.for_player(find_player(id))` to `adventure_view` as today.
- [ ] **Step 4: Switch the screens' types** (`path_view.gd`, `path_map.gd`, `progress_panel.gd`) and migrate the listed tests as described above. Delete `adventure_path.gd`, `path_snapshot.gd`, `test_adventure_path.gd`. Check: `grep -rn 'AdventurePath\|PathSnapshot\|path_for(\|GameState.path()' scripts scenes tests --include='*.gd'` prints nothing.
- [ ] **Step 5: Run the suite; expect `ALL PASSED (n)`.**
- [ ] **Step 6: Commit**: "Everything reads the Adventure path through Adventure; AdventurePath and PathSnapshot go".

---

### Task 3: `PathView` draws from the stop state

**Files:**
- Modify: `scenes/path/path_view.gd` (`_draw_stop` ~line 580, `_draw_pad_stop` ~line 622, `_draw_treasure` ~line 562; remove `is_skipped` ~line 77)
- Modify tests: `tests/test_path_pages.gd` (~line 229), `tests/test_path_skip.gd` (~line 39): the remaining `PathView.is_skipped` calls

**Interfaces:**
- Consumes: `Adventure.stop_state(step) -> Adventure.StopState`.
- Produces: `PathView` public surface is `setup(path: Adventure)`, `current_step() -> int` and the `current_stop_pressed` signal; `is_skipped` is gone.

Mapping (drawing must look the same): `step < current and skipped` → SKIPPED; `step < current` → PLAYED; `step == current` → CURRENT; `step - current <= 2` → COMING_UP; the rest → LOCKED. In `_draw_stop` both COMING_UP and LOCKED draw the locked stone, and only COMING_UP adds the faint picture. In `_draw_treasure` the open chest is for PLAYED or SKIPPED; the closed chest is drawn at alpha `1.0` for CURRENT or COMING_UP and `0.6` for LOCKED. Use a `match` on the state in each place.

- [ ] **Step 1: Change the tests first**: replace every `view.is_skipped(s)` / `map.path_view.is_skipped(s)` with `GameState.adventure_view().stop_state(s) == Adventure.StopState.SKIPPED` (or, where the test built its own Adventure, `that_adventure.stop_state(s) == …`). In `test_path_pages.gd` add, for the view it sets up with stop 3 skipped and the child on stop 5, checks that PathView's own path agrees:

```gdscript
	check(view.current_step() == 5, "the view stands on stop 5")
```

- [ ] **Step 2: Run the suite; expect `ALL PASSED`** (tests no longer use `is_skipped`; the drawing change has not started).
- [ ] **Step 3: Rewrite the three drawing branches on `match _path.stop_state(step)`** and delete `is_skipped`. Check: `grep -n '_layout.current' scenes/path/path_view.gd` shows no stop-state comparisons left in `_draw_stop`, `_draw_pad_stop` or `_draw_treasure` (other uses, such as layout and scrolling, stay).
- [ ] **Step 4: Run the suite; expect `ALL PASSED (n)`.**
- [ ] **Step 5: Docs**: in `docs/02-architecture.md` and `docs/05-data-model.md`, replace mentions of `AdventurePath`/`PathSnapshot` with `Adventure` (one line each, plain style). `grep -rn 'AdventurePath\|PathSnapshot' docs --include='*.md' | grep -v superpowers` should print nothing.
- [ ] **Step 6: Commit**: "PathView draws each stop from Adventure's stop state".
