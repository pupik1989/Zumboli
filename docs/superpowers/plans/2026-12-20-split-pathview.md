# Split PathView Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** `PathPlanner` keeps only the order of games, the scenery data and the treasure rule get their own homes, and the ~475 lines of page life leave `PathView` for a `PageLife` module, with nothing on the map looking or moving differently.

**Architecture:** A pure move in two tasks. `PathScenery` (scenes/path/path_scenery.gd, beside `PathLayout`) takes the lands and the trail shape from `PathPlanner`; `Adventure` takes the treasure rule. `PageLife` (scenes/path/page_life.gd) takes the page-life drawing; `PathView._draw` calls it at the same point, on the same canvas, so the drawing order is unchanged.

**Tech Stack:** Godot 4.7, typed GDScript, project test runner `tests/test_runner.tscn`.

**Spec:** The grilling decisions Q1–Q6 from this conversation (no separate spec file):
- Q1 Scope: (a) page life out of PathView; (b) scenery data (`LANDS`, `LAND_LENGTH`, `land_index`, `land_at`, `trail_x`) out of PathPlanner into `PathScenery` beside PathLayout; (c) the treasure rule into `Adventure`. Not in scope: the scenery drawing (ground, decorations, trail, signs) stays in PathView.
- Q2 `PageLife` (scenes/path/page_life.gd): one call `draw(canvas: CanvasItem, layout: PathLayout, path_seed: int, time: float, visible_height: float)`, called from `PathView._draw` at today's point, drawing on PathView itself — drawing order unchanged.
- Q3 `TREASURE_EVERY`, `is_treasure(step)`, `treasures_found(stops_done)` become static parts of `Adventure`.
- Q4 Glossary: "Land" and "Page" added to the Adventure section (already written).
- Q5 A pure move: the map looks and moves exactly the same; save untouched. Callers and tests update to the new homes; one new smoke test draws a path through every land for a few frames; PathPlanner's doc comment trimmed to the game order.
- Q6 Plan, subagent-driven on branch `split-pathview`, final review, ask before merging.

## Global Constraints

- Never replace or delete the user's real save (`user://save.json`). Tests run only through `tests/test_runner.tscn` (user dir `ctg_art_test`, MemoryStore).
- A pure move: no value, colour, timing, random seed, drawing call or drawing order changes. Moved code is moved, not rewritten; only the receiver of draw calls (`canvas.draw_*` instead of `draw_*`) and the names of moved members change.
- No save format change. No user-visible text added (all text via `Loc.t`).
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
then `/Users/kodeshpopik/Downloads/Godot.app/Contents/MacOS/Godot --headless --import --path .`, then `/Users/kodeshpopik/Downloads/Godot.app/Contents/MacOS/Godot --path . --headless res://tests/test_runner.tscn`, then delete `override.cfg`. About 3 minutes; if you start a watchdog (`sleep 600; pkill -f test_runner.tscn`) or a wait loop, kill it yourself when the run ends — a leftover watchdog kills the next run. Read every `FAIL` line and the last line (`ALL PASSED (n)` or `FAILED k`; a file that fails to parse counts as one failure). The runner also fails a test on any script error. "Resources still in use at exit" / ObjectDB lines are old noise. Baseline: `ALL PASSED (232)`.

## Review Focus

1. Drawing order: page life still draws after the decorations and trail and before the extras, signs, treasures and stops. Checked by review against the old `_draw` (no automated test can see order).
2. Every land's page life still runs without a script error (Meadow, Forest, Beach, Jungle, Snow, Volcano, Desert, Candy, Space). Pinned by `test_every_land_lives` (Task 2).
3. Off-screen pages are still skipped: `visible_height` is PathView's height, exactly what `size.y` was. Checked by review; `test_every_land_lives` draws at full height.
4. Random placement stays the same per child: every `RandomNumberGenerator` in page life is seeded from the same `path_seed` and page values as before. Checked by review against the removed lines.
5. Treasures stand on the same stops and count the same. Pinned by `test_treasure_rule` (Task 1).

---

### Task 1: Scenery data and the treasure rule leave `PathPlanner`

**Files:**
- Create: `scenes/path/path_scenery.gd`
- Modify: `scripts/core/path_planner.gd` (remove the moved members; trim the class doc comment to the game order and focus)
- Modify: `scripts/core/adventure.gd` (add the treasure rule)
- Modify callers: `scenes/path/path_layout.gd` (~179, 205, 229-237), `scenes/path/path_view.gd` (11 uses), `scenes/path/path_map.gd` (~249), `scenes/parent/progress_panel.gd` (~275), `scripts/analytics/child_report.gd` (~44)
- Modify tests: `tests/test_path_pages.gd` (~107-146), `tests/test_path_layout.gd` (~67), `tests/test_child_report.gd` (~55); add `test_treasure_rule` to `tests/test_adventure.gd`

**Interfaces:**
- Produces:
  - `class_name PathScenery extends RefCounted` with, moved unchanged from PathPlanner: `const LAND_LENGTH: int = 10`, `const LANDS: Array[Dictionary]` (same entries and comments), `static func land_index(step: int) -> int`, `static func land_at(step: int) -> Dictionary`, `static func trail_x(step: int, width: float) -> float`.
  - In `Adventure`: `const TREASURE_EVERY: int = 5`, `static func is_treasure(step: int) -> bool`, `static func treasures_found(steps_done: int) -> int` (bodies unchanged).
  - `PathPlanner` afterwards has only the game-order members (`game_at`, `games`, focus helpers, `LEGACY_GAMES`, private helpers).

- [ ] **Step 1: Write the failing test** `test_treasure_rule` in `tests/test_adventure.gd`:

```gdscript
func test_treasure_rule() -> void:
	check(Adventure.TREASURE_EVERY == 5, "a treasure every fifth stop")
	check(not Adventure.is_treasure(3) and Adventure.is_treasure(4) and Adventure.is_treasure(9), "stops 5 and 10 (counting from 1)")
	check(Adventure.treasures_found(4) == 0 and Adventure.treasures_found(5) == 1 and Adventure.treasures_found(12) == 2, "found once passed")
```

- [ ] **Step 2: Run the suite; expect failures only from `test_adventure.gd`.**
- [ ] **Step 3: Move** the members per the Interfaces block and point every caller and test at the new home. Check: `grep -rn -E 'PathPlanner\.(LANDS|LAND_LENGTH|land_index|land_at|trail_x|is_treasure|treasures_found|TREASURE_EVERY)' scripts scenes tests --include='*.gd'` prints nothing.
- [ ] **Step 4: Run the suite; expect `ALL PASSED (233)`.**
- [ ] **Step 5: Commit**: "Scenery data to PathScenery, treasure rule to Adventure; PathPlanner keeps the game order".

---

### Task 2: `PageLife` leaves `PathView`

**Files:**
- Create: `scenes/path/page_life.gd`
- Modify: `scenes/path/path_view.gd` (remove the "Page life" section ~lines 680-1155 and the helpers only it uses; call `PageLife.draw` from `_draw`)
- Create: `tests/test_page_life.gd`

**Interfaces:**
- Consumes: Task 1's `PathScenery` (if page life reads land data).
- Produces: `class_name PageLife extends RefCounted` with `static func draw(canvas: CanvasItem, layout: PathLayout, path_seed: int, time: float, visible_height: float) -> void`. It holds today's `_draw_page_life` and every helper only page life uses (`_draw_smoke`, `_draw_lamp`, `_draw_beams`, `_side_spot`, `_life_rect`, `_draw_butterflies` … `_draw_fireflies`, and the `_SMOKE`/`_LAMP`/`_FIREFLY` colours). Draw calls go to `canvas` (`canvas.draw_circle(...)`, `canvas.draw_set_transform(...)` …). Where page life read PathView's `_layout`, `_seed`, `_time` and `size.y`, it reads `layout`, `path_seed`, `time` and `visible_height`. A static entry point may pass these on to helpers as arguments or through a small private instance built per call — implementer's choice, as long as the public call is the one above.

`PathView._draw` replaces `_draw_page_life()` with `PageLife.draw(self, _layout, _seed, _time, size.y)` at the same line. Helpers that PathView still uses for its own drawing (`_draw_faded` for pages, `_draw_art_or_code`, `_texture`, `_draw_picture`, `_draw_stop_art`, `_draw_check`, `_draw_mist`) stay in PathView; if page life also uses one of them, give PageLife its own copy only if it is a few lines and uses only static helpers (`Art.path_art`, `Art.draw_fit`), otherwise pass what it needs as an argument — name which you did in the report.

- [ ] **Step 1: Write the smoke test** `tests/test_page_life.gd` (harness with `setup(host)` like `tests/test_path_pages.gd`):

```gdscript
## Every land's page life draws without a script error (the runner fails a test on any script error).
func test_every_land_lives() -> void:
	var path: Dictionary = Adventure.empty_path(1234)
	path["step"] = PathScenery.LAND_LENGTH * PathScenery.LANDS.size() + 3
	var view: PathView = PathView.new()
	_host.add_child(view)
	view.size = Vector2(720, 100)
	view.setup(Adventure.new(path, ""))
	view.size = Vector2(720, view.custom_minimum_size.y)
	var lands: Dictionary = {}
	for page: int in view.layout().page_count():
		lands[str(view.layout().page_entry(page)["land"])] = true
	for land: Dictionary in PathScenery.LANDS:
		check(lands.has(str(land["name"])), "a page of %s is on the path" % land["name"])
	for i: int in 6:
		await _host.get_tree().process_frame
	check(view.is_inside_tree(), "the path drew for a few frames")
	view.queue_free()
```

If a land in `PathScenery.LANDS` has no painted page at all (so it can never show page life), drop it from the check with a comment naming it, rather than weakening the loop.

- [ ] **Step 2: Run the suite; expect `ALL PASSED (234)`** (the test passes on today's code: it is a guard for the move).
- [ ] **Step 3: Move page life** into `scenes/path/page_life.gd` per the Interfaces block.
- [ ] **Step 4: Checks**: `grep -n '_draw_page_life\|_life_rect\|_side_spot\|_draw_birds' scenes/path/path_view.gd` prints nothing; `wc -l scenes/path/path_view.gd` is under 800.
- [ ] **Step 5: Run the suite; expect `ALL PASSED (234)`.**
- [ ] **Step 6: Docs**: if `docs/02-architecture.md` lists the path's modules, add one plain line for `PageLife` and `PathScenery`.
- [ ] **Step 7: Commit**: "PageLife: the living things on the painted pages leave PathView".
