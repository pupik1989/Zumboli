# Player Progress Module Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Move one child's saved progress (levels, results, adaptation log, flags, Adventure path, ability, stories) and the rules for recording a session out of the `GameState` autoload into a `PlayerProgress` module that can be tested without the global save.

**Architecture:** `PlayerProgress` (RefCounted, `scripts/core/player_progress.gd`) holds one child's progress and owns its rules: cleaning on load, the exact save shape, and `record_session`. It never saves, never reads the clock or the active child: time and age group are passed in. `GameState` keeps `Dictionary[String, PlayerProgress]`, stays the facade every screen calls (public signatures unchanged), and saves after each change.

**Tech Stack:** Godot 4.7, GDScript (typed), project test runner `tests/test_runner.tscn`.

**Spec:** The grilling decisions Q1–Q10 recorded in this conversation, summarised here (no separate spec file):
- Q1 `PlayerProgress` object holding its data; GameState an unchanged facade.
- Q2 Path *behaviour* (path_for, set_path_skip_on, set_path_focus, start_current_stop, skip_current_stop, adventure_view, path_focus) stays in GameState; only storage moves.
- Q3 `record_session` takes the age group and the time as arguments.
- Q4 `PlayerProgress` never saves; GameState calls `save_data()` as today.
- Q5 Save file format identical: same keys and shapes, `_SAVE_VERSION` stays 2, no migration.
- Q6 New direct unit tests; tests stop reading `GameState._player_data` / `GameState._clean_data`, using `GameState.progress_of(id)`, `snapshot(id)`, `restore(id, saved)`, and `PlayerProgress.from_dict`.
- Q7 The ticket check and `AdventurePath.finish` call move with `record_session`.
- Q8 The unused per-child `"sessions"` list is carried through unchanged.
- Q9 File `scripts/core/player_progress.gd`, `class_name PlayerProgress`; glossary terms Profile / Progress (already added to GLOSSARY.md).

## Global Constraints

- Never replace or delete the user's real save (`user://save.json`). Tests run only through `tests/test_runner.tscn`, which uses user dir `ctg_art_test` and a MemoryStore.
- Save JSON shape per child must stay exactly: `{"levels", "results", "adaptationLog", "flags", "sessions", "path", "ability", "story"}` with today's value types; `_SAVE_VERSION` stays `2`.
- No public `GameState` method changes name, parameters or return type; no screen/scene script changes.
- All user-visible text goes through `Loc.t` (this refactor adds none).
- Typed GDScript, tabs, `##` doc comments in the project's plain style.
- Commit messages end with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- Run the suite (see "Running tests") one run at a time; final line must be `ALL PASSED (n)`.

## Running tests

From the repo root: write `override.cfg` containing
```
[application]
config/use_custom_user_dir=true
config/custom_user_dir_name="ctg_art_test"
```
then `/Users/kodeshpopik/Downloads/Godot.app/Contents/MacOS/Godot --headless --import --path .`, then `/Users/kodeshpopik/Downloads/Godot.app/Contents/MacOS/Godot --path . --headless res://tests/test_runner.tscn`, then delete `override.cfg`. ~3 min. Check every `FAIL` line and the final line (`ALL PASSED (n)` or `FAILED k`). "Resources still in use at exit" / ObjectDB leak lines are pre-existing noise. Baseline before this plan: `ALL PASSED (195)`.

## Review Focus

1. A save written by today's code (including the user's real save) must load and re-save byte-for-byte equivalent JSON values: pinned by `test_round_trip_keeps_shape` (Task 1).
2. Damaged/old per-child data (missing keys, wrong types, path without `familiesFrom`/`skip`, non-dictionary ability records) must load cleaned exactly as `_clean_data` does today: pinned by `test_from_dict_cleans` (Task 1).
3. A run saved twice (app paused, then finished) must count once: one result, log lines replaced, ability updated once, path moved once: pinned by `test_resave_replaces_entry_and_log` and `test_finished_twice_updates_ability_once` (Task 2).
4. Facade calls for an unknown child id (`set_path_focus`, `set_path_skip_on`, `restart_story`, `ability_for`, `results_for`, `level_for`) must stay no-ops/defaults and must not create progress for that id: pinned by `test_unknown_child_creates_nothing` (Task 3).
5. A version-1 save must still migrate into "Child 1" with each result's `playerId` set: pinned by `test_v1_save_migrates` (Task 3).

---

### Task 1: `PlayerProgress` data: shape, cleaning, reads, flags

**Files:**
- Create: `scripts/core/player_progress.gd`
- Create: `tests/test_player_progress.gd`

**Interfaces:**
- Consumes: `AdventurePath.empty(seed: int) -> Dictionary`, `StoryProgress.empty()/clean(raw)`, `AbilityEngine.new_record()`, `AbilityEngine.record_from_history(level, finished, last)` (all existing).
- Produces (used by Tasks 2–3):
  - `class_name PlayerProgress extends RefCounted`
  - `static func empty() -> PlayerProgress`: new progress; path from `AdventurePath.empty(randi())`.
  - `static func from_dict(raw: Dictionary) -> PlayerProgress`: the cleaning `GameState._clean_data` does today, moved verbatim (including `_clean_focus` and the `familiesFrom` / `skip` defaults). `_dictionaries_from` moves too, as a static helper here.
  - `func to_dict() -> Dictionary`: the live data Dictionary with exactly the 8 keys (no copy; GameState stringifies it).
  - `func level(game_id: String) -> int` (0 if never played)
  - `func set_level(game_id: String, level: int) -> void` (only used by tests and record_session)
  - `func results(game_id: String = "") -> Array[Dictionary]` (oldest first; all games when empty)
  - `func ability_for(game_id: String) -> Dictionary`: a copy of the stored record, or `AbilityEngine.record_from_history(level, finished-count, latest finished startedAt)` exactly as `GameState.ability_for` does today.
  - `func has_flag(key: String) -> bool`, `func set_flag(key: String) -> void`
  - `func path() -> Dictionary`: the live path Dictionary (AdventurePath mutates it).
  - `func story() -> Dictionary`: the live story Dictionary (made with `StoryProgress.empty()` if missing).

- [ ] **Step 1: Write the failing tests** in `tests/test_player_progress.gd` (same RefCounted shape as other tests: `var failures: Array[String] = []`, `check()`; no setup/teardown needed, it never touches GameState):
  - `test_empty_has_every_key`: `PlayerProgress.empty().to_dict().keys()` sorted == `["ability", "adaptationLog", "flags", "levels", "path", "results", "sessions", "story"]`.
  - `test_round_trip_keeps_shape`: build a well-formed dict (levels `{"memory-challenge": 3}`, one result with `gameId`/`startedAt`/`completed`, one adaptationLog line, flags `{"x.demo-seen": true}`, sessions `[{"old": 1}]`, path `{"step": 2, "seed": 7, "stops": [], "focus": [{"from": 1, "game": "tower-stack"}], "familiesFrom": 1, "skip": false}`, one ability record from `AbilityEngine.new_record()`, `StoryProgress.empty()`); check `JSON.stringify(PlayerProgress.from_dict(d.duplicate(true)).to_dict(), "", true) == JSON.stringify(d, "", true)`.
  - `test_from_dict_cleans`: `from_dict({"levels": {"a": "4"}, "results": [1, {"gameId": "a"}], "path": {"step": -3, "seed": 5}, "ability": {"a": {"comfort": 0.5}, "b": 3}, "flags": {"f": 1}})` gives level("a") == 4 (int), results().size() == 1, path step 0, path familiesFrom 0 (today's rule: default `raw step + 1` = -2, clamped to ≥ 0), path seed 5, path skip true, ability_for("a").comfort == 0.5 with every `AbilityEngine.new_record()` key present, no "b" record stored (to_dict ability has only "a"), has_flag("f") true; and `from_dict({}).to_dict()` equals `empty().to_dict()` in every key except `path`.
  - `test_reads`: results("a") filters by game; results() returns all; level of unknown game 0; set_flag then has_flag; ability_for on a game with two finished results and level 2 equals `AbilityEngine.record_from_history(2, 2, <later startedAt>)`; changing the Dictionary returned by ability_for doesn't change the next ability_for.

- [ ] **Step 2: Run the suite; expect FAILs** for the new file (PlayerProgress not defined → script load error reported by the runner).

- [ ] **Step 3: Implement `scripts/core/player_progress.gd`** with the interface above. Move the cleaning code from `GameState._clean_data` / `_clean_focus` / `_empty_data` / `_dictionaries_from` unchanged in behaviour (GameState still has its copies until Task 3; do not edit GameState in this task).

- [ ] **Step 4: Run the suite;** expect `ALL PASSED (199)` (195 + 4).

- [ ] **Step 5: Commit**
```bash
git add scripts/core/player_progress.gd scripts/core/player_progress.gd.uid tests/test_player_progress.gd tests/test_player_progress.gd.uid
git commit -m "PlayerProgress: one child's progress, its save shape and cleaning"
```

### Task 2: `PlayerProgress.record_session`

**Files:**
- Modify: `scripts/core/player_progress.gd`
- Modify: `tests/test_player_progress.gd`

**Interfaces:**
- Consumes: Task 1's class; `GameResult.to_dict()`, `AdventurePath.finish(path, step, game_id, started_at, now_iso)`, `AdventurePath.game_at(path, step, group)`, `AbilityEngine.update(game_id, group, record_before, entry, now_iso) -> {"record", "decisions"}`, `PathTicket` (`player_id`, `step`, `game_id`).
- Produces (used by Task 3):
  - `func record_session(player_id: String, result: GameResult, next_level: int, decisions: Array[Dictionary], group: String, now_iso: String, ticket: PathTicket = null) -> void`. The body of today's `GameState.record_session` minus `save_data()`, with `_active_id` → `player_id`, `age_group()` → `group`, both `Time.get_datetime_string_from_system(true)` → `now_iso`. Ticket applies only when `ticket.player_id == player_id and ticket.game_id == result.game_id`. Same order: ability read before anything changes.

- [ ] **Step 1: Write the failing tests** (add to `tests/test_player_progress.gd`; build results with a helper like `test_path_ticket.gd`'s `_result(game_id, started, completed)`; group `"middle"`, now `"2026-12-20T10:00:00"`):
  - `test_records_result_level_and_log`: after `record_session("p1", r, 3, [{"change": "up"}], ...)`: level == 3, one result whose `playerId` == "p1", one adaptationLog line with `gameId` and `sessionStartedAt` == r.started_at plus the decision's keys.
  - `test_resave_replaces_entry_and_log`: record r (completed false) with one decision, then the same gameId+startedAt completed with one decision: results().size() == 1, that result completed, adaptationLog has only lines from the second save (count = its decisions + ability decisions), and an earlier `sessionId` on the first entry is kept on the replacement.
  - `test_finished_twice_updates_ability_once`: record the same finished run twice: `ability_for(game)["sessions"] == 1`.
  - `test_part_way_run_leaves_ability`: one run with completed false: `to_dict()["ability"]` has no record for the game.
  - `test_ticket_moves_path_once`: ticket for "p1", step = path step, game = `AdventurePath.game_at(path(), step, "middle")`; finished run with that game: result has `pathStep` == step and `AdventurePath.view(path(), "middle").current == step + 1`; recording it again doesn't move further.
  - `test_ticket_for_other_child_or_game_ignored`: ticket.player_id "p2", or ticket.game_id different: no `pathStep`, path step unchanged.

- [ ] **Step 2: Run the suite;** expect FAILs for these six (method missing).

- [ ] **Step 3: Implement `record_session`** in `PlayerProgress` per the interface. Do not touch GameState.

- [ ] **Step 4: Run the suite;** expect `ALL PASSED (205)`.

- [ ] **Step 5: Commit**
```bash
git add scripts/core/player_progress.gd tests/test_player_progress.gd
git commit -m "PlayerProgress.record_session: the recording rules, time and age group passed in"
```

### Task 3: `GameState` holds `PlayerProgress`; tests stop reaching in

**Files:**
- Modify: `scripts/autoload/game_state.gd`
- Modify: `tests/test_path_skip.gd`, `tests/test_path_ticket.gd`, `tests/test_session_lifecycle.gd`, `tests/test_story_progress.gd`
- Create: `tests/test_game_state_progress.gd`
- Modify: `docs/05-data-model.md` (one line naming `PlayerProgress` as the owner of the per-child shape), `docs/02-architecture.md` (add `player_progress.gd` wherever `scripts/core` files are listed, if they are)

**Interfaces:**
- Consumes: Tasks 1–2.
- Produces:
  - `var _progress: Dictionary[String, PlayerProgress]` replaces `_player_data`.
  - `func progress_of(player_id: String) -> PlayerProgress`: the child's progress, or `null` for an unknown id (never creates one). Documented as a seam for tests and the parent area.
  - `func snapshot(player_id: String) -> Dictionary`: `progress.to_dict().duplicate(true)` (`{}` for unknown id).
  - `func restore(player_id: String, saved: Dictionary) -> void`: `_progress[id] = PlayerProgress.from_dict(saved)` then `save_data()`; no-op for an unknown child.
  - Removed from GameState: `_player_data`, `_clean_data`, `_clean_focus`, `_empty_data`, `_active_data`, `_levels`, `_flags`, `_story_data`'s Dictionary plumbing (story calls use `progress.story()`), `_dictionaries_from` if no longer used there (it is still used for players: keep it if so).
  - Every public method keeps its signature. `record_session` becomes: progress of active child `.record_session(_active_id, result, next_level, decisions, age_group(), Time.get_datetime_string_from_system(true), ticket)` then `save_data()`. `save_data` writes `"playerData"` as `{id: progress.to_dict()}`. `load_data` / `_migrate_v1` use `PlayerProgress.from_dict`. `_reset_progress` uses `PlayerProgress.empty()`. Unknown-id reads (`results_for`, `level_for`, `ability_for`, `path_for`, `story_for`) behave as today without inserting an entry.

- [ ] **Step 1: Write the failing tests** in `tests/test_game_state_progress.gd` (setup backs up the active child with `GameState.snapshot(id)`, teardown `GameState.restore(id, saved)`):
  - `test_progress_of_and_snapshot`: `progress_of(active id)` is a PlayerProgress; `progress_of("no-such-child") == null`; `snapshot` equals `progress_of(id).to_dict()` but is a separate copy (changing it doesn't change the child); after `set_flag("t.x")`, `restore(id, earlier snapshot)` makes `has_flag("t.x")` false again.
  - `test_unknown_child_creates_nothing`: call `set_path_focus("ghost", "")`, `set_path_skip_on("ghost", false)`, `restart_story("ghost", "any")`, `ability_for("ghost", "memory-challenge")`, `results_for("ghost")`, `level_for("ghost", "x")`; afterwards `progress_of("ghost") == null` and the save text (`GameState.store().read_save()`) doesn't contain `"ghost"`.
  - `test_v1_save_migrates`: as `test_save_store.gd`'s store-swap test: a fresh `MemoryStore` whose save is `{"version": 1, "levels": {"memory-challenge": 2}, "results": [{"gameId": "memory-challenge", "startedAt": "s1"}], "flags": {}}`; `use_store(it)`; one child; `level_for(child, "memory-challenge") == 2`; `results_for(child)[0]["playerId"] == child`; then `use_store(before)`.

- [ ] **Step 2: Run the suite;** expect FAILs in the new file (missing methods).

- [ ] **Step 3: Refactor `game_state.gd`** per the interface.

- [ ] **Step 4: Move the four test files off private access:**
  - `test_path_ticket.gd`, `test_session_lifecycle.gd`: setup `_saved = GameState.snapshot(_id)`; teardown `GameState.restore(_id, _saved)`.
  - `test_path_skip.gd` `test_go_gives_the_game_its_stop_ticket`: `saved = GameState.snapshot(id)` … `GameState.restore(id, saved)` (drop the `data` local).
  - `test_path_skip.gd` (2 calls) and `test_story_progress.gd` (1 call): `GameState._clean_data(x)` → `PlayerProgress.from_dict(x).to_dict()`; the lines after them stay as they are.
  - Then `grep -rn "GameState\._" tests scenes scripts --include='*.gd'` outside game_state.gd must print nothing.

- [ ] **Step 5: Update the two docs** (Files list above): one short factual line each.

- [ ] **Step 6: Run the suite;** expect `ALL PASSED (208)`.

- [ ] **Step 7: Commit**
```bash
git add scripts/autoload/game_state.gd tests/ docs/05-data-model.md docs/02-architecture.md
git commit -m "GameState keeps one PlayerProgress per child; tests use progress_of/snapshot/restore"
```
