# Session Lifecycle Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** `MiniGame` owns every game's session from start to saved result, so the six game scripts (RoundGame + 5 direct games) stop copying it, and the parent area's session length comes from the same rule the games play by.

**Architecture:** Deepen `MiniGame` (template method): `_start_session()` and `_finish_session()` live in the base and call a small set of hooks each game fills in. Every game config extends a new `GameConfig` Resource holding `session_count`, `session_min`, `sound_enabled`, `speak_prompts`; `GameConfig.length_for(group)` is the one length rule, read by both `MiniGame` and `GameGuide`.

**Tech Stack:** Godot 4.7, GDScript (static typing, tabs). Tests: `res://tests/test_*.gd` (RefCounted, `failures`, `check()`, optional `setup(host)` / `teardown()`) via `tests/test_runner.tscn` in the `ctg_art_test` user dir.

**Spec:** Decisions agreed in the architecture-review grilling session on 2026-12-19/20 (summarised in Global Constraints below); vocabulary in `GLOSSARY.md` (Session, Opening demo, Counted play, Round, Block, Session length, Round game, Trial-stream game).

## Global Constraints

- Test command: write `override.cfg` (as earlier plans do), `Godot --headless --import`, `Godot --path . --headless res://tests/test_runner.tscn`, remove `override.cfg`; expect `ALL PASSED (n)`. Run the **full** suite at the end of every task.
- Never delete, replace or write `user://save.json`. Tests that save results back up the active child's data in `setup` and restore it in `teardown` (pattern: `tests/test_path_ticket.gd:18-25`).
- Commit after each task (`git add` the task's files; message ends with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`). Local repo only, no remote, no push.
- Behaviour that must not change: session lengths per game and age group (table in Task 1), saved `GameResult` fields, `in_playlist` skipping the summary, `save_unfinished` saving a stopped-early session once, the mid-session demos ("sleepy" in Stop & Go, "yellow" in Space Focus).
- Behaviour that changes on purpose: Memory and Backwards Memory start the session clock after the opening demo; the parent area shows Memory's length as 3 rounds (was 4).
- All UI text through `Loc.t` / `Loc.plural`; no new strings except where a task says so.
- Not moved to the base (their bodies differ per game): `_set_phase` (each game has its own `Phase` enum), `_play_note` (each maps notes differently), mid-session demos.

## Review Focus

- "Play again" pressed while the previous session's coroutines are still awaiting: the old loop must stop, only one session records — Task 2 `test_stale_session_stops`.
- Home pressed during the opening demo (no counted trial): nothing saved, demo flag not set — Task 2 `test_left_during_demo_saves_nothing`.
- App paused part-way, then the session finishes: exactly one saved result, marked completed — Task 2 `test_stopped_early_then_finished_saves_once`.
- A `.tres` whose old length key was renamed silently falls back to the default `session_count` — Task 1 `test_session_lengths_unchanged` pins every game × group.
- Stop & Go / Space Focus at a level with the sleepy/yellow rule, opening demo already seen: the rule demo still runs before counted play — Task 6/7 keep it inside `_before_counted_play(false)`; verified by hand in the run step.

---

### Task 1: `GameConfig` and one session-length rule

**Files:**
- Create: `scripts/core/game_config.gd`
- Modify: `scripts/core/round_game_config.gd`, `scenes/games/{animal_sorting/animal_sorting_config,memory/memory_config,pattern_train/pattern_config,space_focus/space_focus_config,stop_and_go/stop_and_go_config}.gd`, all 21 `scenes/games/*/*_config.tres`, `scripts/core/game_guide.gd` (doc lines 6-7, every `"session"` entry, `session_length` at ~274), and the length reads in `round_game.gd:93`, `memory_challenge.gd:81`, `animal_sorting.gd:~85`, `pattern_train.gd:~89`, `stop_and_go.gd:~96`, `space_focus.gd:~93` plus any other read of the old field names (`grep -rn "rounds_per_session\|min_rounds\|lights_per_session\|stars_per_session\|config.rounds\b"`).
- Test: `tests/test_session_length.gd`

**Interfaces:**
- Produces:
  - `class_name GameConfig extends Resource` with `@export_range(1, 60) var session_count: int = 3`, `@export_range(1, 20) var session_min: int = 1`, `@export var sound_enabled: bool = true`, `@export var speak_prompts: bool = true`.
  - `func length_for(group: String) -> int` → `AgeGroups.scaled_count(session_count, group, session_min)`.
  - `GameGuide` `"session"` entries become `{"config": <path>, "unit": <unit>}`; `GameGuide.session_length(game_id, group)` keeps its return shape `{"full", "group", "unit"}`.
- Each config class `extends GameConfig` and loses its own length, `sound_enabled` and `speak_prompts` fields. `block_size` stays (still the block size).

- [ ] **Step 1: Write the failing tests** in `tests/test_session_length.gd`

```gdscript
const EXPECTED: Dictionary = {  # id: [little, middle, big]
	"space-focus": [6, 8, 8], "stop-and-go": [6, 8, 8], "freeze-animals": [6, 8, 8],
	"opposite-day": [6, 8, 8], "sound-stop": [6, 8, 8],
	"animal-sorting": [2, 3, 3], "pattern-train": [2, 3, 3],
	"memory-challenge": [3, 3, 3], "backwards-memory": [3, 3, 3],
	"picture-pairs": [3, 4, 4], "garden-row": [3, 4, 4], "switch-sort": [2, 2, 2],
	"odd-one-out": [2, 3, 3], "spot-difference": [2, 3, 3], "hold-let-go": [2, 3, 3],
	"whats-missing": [2, 3, 3], "growing-pattern": [2, 3, 3], "mirror-picture": [2, 3, 3],
	"maze-mouse": [2, 3, 3], "tower-stack": [2, 3, 3], "quest": [2, 3, 3],
}

func test_session_lengths_unchanged() -> void
	# for every id in EXPECTED and group in AgeGroups.ORDER:
	# check(GameGuide.session_length(id, group)["group"] == EXPECTED[id][i])
	# and every GameCatalog.GAMES id is a key of EXPECTED (no game left out)

func test_guide_reads_the_games_own_config() -> void
	# for every GameCatalog.GAMES entry: instantiate the scene (do not add to the tree),
	# check((game.get("config") as Resource).resource_path == GameGuide.for_game(id)["session"]["config"])
	# and check(game.get("config") is GameConfig); free the instance
```

Memory's `[3, 3, 3]` is the agreed fix: today the guide reports 4.

- [ ] **Step 2: Run the suite.** Expected: `test_session_lengths_unchanged` fails for `memory-challenge` / `backwards-memory` (4 ≠ 3); `test_guide_reads_the_games_own_config` fails on `is GameConfig`.

- [ ] **Step 3: Implement.** Create `GameConfig`; re-parent the six config classes; in every `.tres` rename the keys and write both values **explicitly**:
  - `rounds_per_session` → `session_count`, `min_rounds` → `session_min`. Where a `.tres` has no `min_rounds`, write `session_min = 2` (RoundGame, Animal Sorting, Pattern Train all used 2).
  - Memory `rounds` → `session_count`, add `session_min = 3`.
  - `lights_per_session` / `stars_per_session` → `session_count`, add `session_min` = that file's `block_size` (4 in every file today).
  Every game reads its length as `config.length_for(str(plan["group"]))`. `GameGuide.session_length` loads the config and returns `{"full": config.session_count, "group": config.length_for(group), "unit": ...}`. Rewrite the header comment at `game_guide.gd:6-7`.

- [ ] **Step 4: Run the suite.** Expected: `ALL PASSED`.

- [ ] **Step 5: Commit** — "Session length: one rule in GameConfig, read by games and GameGuide".

---

### Task 2: The session lifecycle in `MiniGame`, tested through a stand-in game

**Files:**
- Modify: `scripts/core/mini_game.gd`
- Create: `tests/support/fake_session_game.gd` (no `class_name`; loaded by path; the runner only runs `tests/test_*.gd` so this file is never run as a suite)
- Test: `tests/test_session_lifecycle.gd`

**Interfaces:**
- Consumes: `GameConfig.length_for` (Task 1).
- Produces, on `MiniGame` (nothing here is used by the real games yet; they keep their own `_start_session` / `_finish_session` overrides until Tasks 3-8):
  - Exported nodes `summary_panel: Control`, `summary_label: Label`, `play_again_button: Button`, `summary_home_button: Button`. **Same names the five scene-based games export today**, so in this task delete those four declarations from `stop_and_go.gd`, `space_focus.gd`, `animal_sorting.gd`, `pattern_train.gd`, `memory_challenge.gd` (their `.tscn` bindings keep working). In `round_game.gd` rename `_summary_panel` / `_summary_label` / `_play_again_button` / `_summary_home_button` to the base names.
  - Shared state: `_session_token: int`, `_session_length: int`, `_pace: float = 1.0`, `_done: bool`, `_tones: ToneBank`, `_fx_player` / `_note_player: AudioStreamPlayer` (created once by the base, not by each game's `_ready`). Delete the games' own declarations of these (RoundGame's `_session_token`, `_pace`; each game's `_tones`, `_fx_player`, `_note_player`, `_pace`).
  - Shared helpers, moved up and deleted from all six games: `_wait(seconds: float) -> void`, `_play_fx(stream: AudioStreamWAV) -> void`, `_say(text: String) -> void`, `_center_in_self(control: Control) -> Vector2`, `_demo_flag() -> String` (`game_id + ".demo-seen"`). Sound/speech read `_game_config().sound_enabled` / `.speak_prompts`.
  - `func _start_session() -> void` (coroutine), in order:
    1. `_session_token += 1`, remember `token`; `_done = false`; hide `summary_panel` if set.
    2. `plan = GameState.session_plan(game_id)`; `_pace = float(plan["pace"])`.
    3. `var ladder: Vector4i = _session_ladder()`; `_session = GameSession.new(game_id, plan, ladder.x, ladder.y, ladder.z, ladder.w)`.
    4. `_session_length = _game_config().length_for(str(plan["group"]))`; `_reset_process_counts()`.
    5. `await _prepare_session()`; stop if `token != _session_token or not is_inside_tree()`.
    6. `var first_time: bool = not GameState.has_flag(_demo_flag())`; `await _before_counted_play(first_time)`; same stop check; then `if first_time: GameState.set_flag(_demo_flag())`.
    7. `_session.begin(Time.get_datetime_string_from_system(true), Time.get_ticks_msec())`.
    8. `_play_session(token)` (not awaited).
  - `func _finish_session() -> void`: return if `_done`; `_done = true`; `_end_play()`; `result = _make_result()`; `_record(result, _level_now(), _level_decisions())`; `finished.emit(result)`; return if `in_playlist`; else summary: `summary_label.text = Loc.t("You did it!")` plus `"\n" + line` when `_summary_text()` is not empty; `summary_panel.show()`; `Juice.summary_in(summary_panel, summary_label, play_again_button, summary_home_button)`; `_play_fx(_tones.celebration())`; `Confetti.burst(self)`.
  - `func _judge_round(accuracy: float, good_at: float, hard_below: float, rts: Array[float], slow_ms: float, max_variation: float, min_samples: int = 4) -> void`: `accuracy >= good_at` → `_session.judge(true, PaceCheck.hold_reason(rts, slow_ms, max_variation, min_samples))`; `accuracy < hard_below` → `_session.judge(false)`; otherwise nothing.
  - `func _is_done() -> bool: return _done` — no longer a hook.
  - Hooks each game overrides: `_game_config() -> GameConfig`, `_session_ladder() -> Vector4i` (min level, max level, up after, down after), `_prepare_session() -> void` (coroutine: reset the game's counters, progress dots, layout), `_before_counted_play(first_time: bool) -> void` (coroutine: the opening demo when `first_time`, plus any rule demo the current level needs), `_play_session(token: int) -> void`, `_end_play() -> void` (stop timers, phase DONE, cancel the trial on screen, clear the prompt), `_summary_text() -> String`, and the existing `_make_result()`, `_counted_trials()`.
  - Update the doc comments in `mini_game.gd` (the `_session` comment at 17-20 and the "Overridden by each game" section) to list exactly these hooks.
- Fake game (`tests/support/fake_session_game.gd`, `extends MiniGame`): builds its four summary nodes in code in `_ready`, then `_start_session()`. `var config: GameConfig` (session_count 3, sounds and speech off); `var log: Array[String]`; `var demo_seconds: float = 0.6`; `_before_counted_play(first_time)` appends `"before:%s" % first_time` and, when `first_time`, awaits a `_wait(demo_seconds)`; `_play_session` appends `"play"`; public `play_trial(correct: bool)` counts a trial and calls `_finish_session()` once `_session_length` trials are played; `_make_result()` builds from `_session.result(Time.get_ticks_msec())` with its counts; `_counted_trials()` returns them.

- [ ] **Step 1: Write the failing tests** in `tests/test_session_lifecycle.gd`. Each test uses a fresh `game_id` (`"test-fake-%d" % Time.get_ticks_usec()`) so the demo flag starts unset; `setup` backs up and `teardown` restores the active child's data.

```gdscript
func test_demo_first_then_counted_play() -> void
	# add fake to host; await until log has "play"
	# check(game.log == ["before:true", "play"])
	# play 3 trials; result from `finished`: check(result.duration_seconds < game.demo_seconds)
	# press play_again_button; await "play" again; check(game.log.slice(2) == ["before:false", "play"])

func test_saved_before_finished() -> void
	# on `finished`, record GameState.results_for(child, game_id).size() at that moment; check(== 1)

func test_playlist_skips_summary() -> void
	# in_playlist = true → after finishing, check(not game.summary_panel.visible)
	# second fake with in_playlist = false → check(game.summary_panel.visible)

func test_stopped_early_then_finished_saves_once() -> void
	# play 1 trial; game.save_unfinished(); game.save_unfinished()
	# check(results_for(child, id).size() == 1 and not completed)
	# play remaining trials; check(results_for(child, id).size() == 1 and completed)

func test_left_during_demo_saves_nothing() -> void
	# free the fake while it awaits the opening demo
	# check(results_for(child, id).is_empty()); check(not GameState.has_flag(id + ".demo-seen"))

func test_stale_session_stops() -> void
	# during the opening demo call game._start_session() again
	# await "play"; wait 2 × demo_seconds; check(game.log.count("play") == 1)

func test_judge_round_moves_the_level() -> void
	# a game with ladder (1, 5, 1, 1) at level 2: _judge_round(1.0, 0.8, 0.5, [], 0, 0) → level 3;
	# _judge_round(0.6, 0.8, 0.5, …) → level unchanged; _judge_round(0.2, 0.8, 0.5, …) → level 2
```

- [ ] **Step 2: Run the suite.** Expected: the new suite fails (base methods missing). Every other suite still passes.
- [ ] **Step 3: Implement** the `MiniGame` interface above and the fake game; move the shared nodes, state and helpers up and delete the copies as listed.
- [ ] **Step 4: Run the suite.** Expected: `ALL PASSED`.
- [ ] **Step 5: Commit** — "MiniGame owns the session lifecycle; contract tested through a stand-in game".

---

### Task 3: RoundGame on the base lifecycle

**Files:** Modify `scripts/core/round_game.gd`. Test: full suite (12 games ride on it), plus `tests/test_session_lifecycle.gd` gains nothing.

**Interfaces:** Consumes Task 2's hooks. RoundGame keeps its own interface to its 12 games unchanged (`_begin_trial`, `_cancel_trial`, `_after_trial`, `_run_demo`, `_rule_text`, `_summary_text`, `_answer`, `level_params`, `is_playing`, `_grid_cells`, `_add_card`, `_clear_field`, `_play_note`).

- [ ] **Step 1: Implement.** Delete RoundGame's `_start_session`, `_finish_session` and `_is_done`. Add the hooks:
  - `_game_config()` → `config`.
  - `_session_ladder()` → `Vector4i(1, config.levels.size(), config.up_after_good_rounds, config.down_after_hard_rounds)`.
  - `_prepare_session()`: today's lines 92-106 (reset counters, set up progress dots with `_session_length` in place of `_rounds`, phase IDLE, the wait of up to 10 frames for the field size).
  - `_before_counted_play(first_time)`: `if first_time: await _demo()`. Remove `GameState.set_flag` from `_demo()`; the base sets it.
  - `_play_session(token)`: `await _say_rule()`, then `_play_rounds(token)`.
  - `_end_play()`: `_set_phase(Phase.DONE)`, `_cancel_trial()`, `prompt_label.text = ""`.
  - `_end_round` calls `_judge_round(accuracy, config.good_round_accuracy, config.hard_round_accuracy, _round_rts, config.slow_rt_ms * _pace, config.max_rt_variation, mini(4, config.trials_per_round))`.
  - `_summary_text()` stays (already the line under "You did it!").
  Replace `_rounds` with `_session_length`. Fix the header comment (lines 3-4) to say "the round games" without a list, which has already drifted.
- [ ] **Step 2: Run the suite.** Expected: `ALL PASSED`. Then run the app and play one round game (e.g. Odd One Out) to its summary.
- [ ] **Step 3: Commit** — "RoundGame runs on MiniGame's session lifecycle".

---

### Task 4: Memory on the base lifecycle (fixes the demo timing)

**Files:** Modify `scenes/games/memory/memory_challenge.gd`. Test: `tests/test_session_lifecycle.gd`.

- [ ] **Step 1: Write the failing test** `test_memory_demo_not_timed` (appended to `tests/test_session_lifecycle.gd`): instantiate `memory_challenge.tscn` with a fresh `game_id` and sounds off, await until counted play starts (`_session` has begun), then check `result.duration_seconds` from `_make_result()` is under 1.0 s even though the opening demo took longer (assert the demo ran: the demo flag is now set).
- [ ] **Step 2: Run it.** Expected: FAIL (duration includes the demo).
- [ ] **Step 3: Implement** the hooks. `_before_counted_play(first_time)` runs `_run_demo()` when `first_time`, which moves the demo out of `_play_round` and drops `_demo_requested` for the opening demo. The "?" replay keeps its own path. `_session_ladder()` → `Vector4i(config.min_length, config.max_length, config.up_after_correct, config.down_after_wrong)`. Judging: `_judge_round(1.0 if correct else 0.0, 1.0, 1.0, rts, config.slow_tap_ms * _pace, config.max_rt_variation)`, where `rts` is `_streak_rts` in exactly the cases that compute a hold today (around line 211), and otherwise an empty array. `_summary_text()` returns the "remembered %d in a row" line, or `Loc.t("Let's play again!")`. Delete `_start_session`, `_finish_session`, `_is_done` and the moved helpers.
- [ ] **Step 4: Run the suite.** Expected: `ALL PASSED`.
- [ ] **Step 5: Commit** — "Memory on the session lifecycle; the opening demo is no longer timed".

---

### Tasks 5–8: Stop & Go, Space Focus, Animal Sorting, Pattern Train

Do these as one task per game, in this order, each with its own suite run and commit. Each deletes the game's `_start_session`, `_finish_session` and `_is_done`, plus any helpers Task 2 moved, and adds the hooks:

| Game | `_session_ladder()` | `_before_counted_play(first_time)` | judging call |
|---|---|---|---|
| Stop & Go (`stop_and_go.gd`) | `(1, levels.size(), up_after_good_blocks, down_after_hard_blocks)` | `await _run_needed_demos(false)` with `first_time` in place of `_demo_requested` (the sleepy demo is unchanged) | `_judge_round(accuracy, good_block_accuracy, hard_block_accuracy, _block_rts, <today's slow ms>, max_rt_variation)` |
| Space Focus (`space_focus.gd`) | same, block fields | `_place_ship()` goes in `_prepare_session`; `await _run_needed_demos(false)` as above (yellow demo unchanged) | same shape, slow ms `config.slow_rt_share * _level_params().lifetime * _pace * 1000.0` |
| Animal Sorting | `(1, levels.size(), up_after_good_rounds, down_after_hard_rounds)` | `_prepare_round()` goes in `_prepare_session`; `if first_time: await _run_demo()`. `_play_session` does `await _intro_round()` then `_begin_play()` | `_judge_round(accuracy, good_round_accuracy, hard_round_accuracy, _round_rts, slow_rt_ms * _pace, max_rt_variation)` |
| Pattern Train | round fields | `_layout()` goes in `_prepare_session`; `if first_time: await _run_demo()` | as Animal Sorting |

For each one, `_end_play()` stops that game's timers (`_gap_timer`, `_wake_timer`, `_window_timer` / `_spawn_timer`, `_glow_timer`, plus `_ship.set_glow(false)` / `_next_timer`), sets `Phase.DONE` and clears `prompt_label`. `_summary_text()` returns today's line (hits/stopped/sorted/trains), or `Loc.t("Let's play again!")`. Remove `GameState.set_flag(_demo_flag())` from each `_run_demo` (the base sets it). Leave `_sleepy_demo_flag` and `_yellow_demo_flag` alone.

- [ ] **Each game, step 1:** implement the hooks and delete the copies.
- [ ] **Each game, step 2:** run the suite (expected `ALL PASSED`), then open that game in the app, play a session to the summary, and for Stop & Go / Space Focus reach a sleepy/yellow level with the opening demo already seen to confirm the rule demo still runs before play.
- [ ] **Each game, step 3:** commit — "<Game> on the session lifecycle".

---

### Task 9: Retire the private-method tests and the drift checks

**Files:** Modify `tests/test_game_sessions.gd`, `docs/02-architecture.md` (mention that MiniGame owns the session), `GLOSSARY.md` only if a term changed.

- [ ] **Step 1:** In `test_every_game_runs_a_session`, keep checking that every catalog game starts a session with its catalog id. Do it through public behaviour: listen for `finished`, or read `GameState.results_for` after `save_unfinished`, instead of calling `_make_result()` and `_level_now()`. Delete `test_home_is_shared`'s source-grep for `_go_home` and add the six scripts to a single check that none of them still defines `func _start_session` or `func _finish_session` (one grep that guards against the lifecycle copies coming back).
- [ ] **Step 2:** Run the suite. Expected: `ALL PASSED`. Then `grep -rn "func _wait\|func _play_fx\|func _say\|func _demo_flag\|func _center_in_self" scenes scripts` lists only `mini_game.gd`.
- [ ] **Step 3:** Commit — "Tests cross the session lifecycle's interface, not its internals".
