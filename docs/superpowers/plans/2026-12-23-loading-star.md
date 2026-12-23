# Loading Star Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A slow page change shows the app's star, moving smoothly, instead of an empty cream screen.

**Architecture:** `Juice.change_scene` keeps its zoom and fade. While the next page loads, `Art` also loads that page's pictures on background threads, from a list kept in the project (`ScreenPictures`), and a `LoadingStar` on the cream cover appears if the wait is noticeable.

**Tech Stack:** Godot 4.7, typed GDScript, `tools/run_tests.sh`, ffmpeg (sheet only).

**Spec:** `docs/superpowers/specs/2026-12-23-loading-star-design.md`

## Global Constraints

- Work on branch `loading-star`; merge to `main` only after the user agrees. Never push.
- Never touch the user's save, never put `override.cfg` in the real project, never `pkill` Godot. Tests and measurements run on throwaway copies.
- No more OpenArt credits.
- The star appears after 0.3 s on the cream, stays at least 0.6 s, has no text or sound; fast changes look as now; taps stay blocked during a change.
- Typed GDScript, tabs, `##` doc comments in the project's plain style.
- Commit messages end with `Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>`.

## Review Focus

1. A page changes again within a second of opening: the first change's clean-up must not drop pictures being loaded for the second (Task 4).
2. A page that is ready but slow to open: the star must not first appear then and add 0.6 s (Task 1, `waiting`).
3. A listed picture was renamed or deleted: the page still opens (Task 2).
4. A page sends itself on to another (family with one game): one star, no blink, cover goes away (Task 4).
5. The page fails to load: the cover goes away and the next change works (Task 4).

---

### Task 1: The star

**Files:**
- Create: `tools/fill_cut_out_holes.gd`, `assets/art/ui/star_loading.webp` (and its `.import`), `scripts/ui/loading_star.gd`, `tests/test_loading_star.gd`
- Modify: `tools/build_monster_sheets.gd` (env `CELL`, default 256), `scripts/ui/art.gd` (`warm()`)

**Interfaces:**
- Produces: `class_name LoadingStar extends Control`
  - `const SHEET: String = "res://assets/art/ui/star_loading.webp"`, `const FRAMES: int = 44`, `const MIN_SHOWN: float = 0.6`
  - `static var show_after: float = 0.3` (tests change it)
  - `static func create() -> LoadingStar`: null when the sheet is missing
  - `var waiting: bool = false`: only while true does time count towards appearing
  - `func is_shown() -> bool`
  - `func settle() -> void`: awaitable; returns at once if never shown, else once shown for `MIN_SHOWN`

- [ ] **Step 1: Prepare the frames.** Source: `/private/tmp/claude-501/s/903977864606/scratchpad/star/` (`raw/001.png`…`061.png` at 12 fps, `cut/` the same, cut out). If gone: the newest video in OpenArt's "Monsters" folder, `ffmpeg -vf fps=12`, then `tools/cut_out_subject.swift`.
- [ ] **Step 2: Write `tools/fill_cut_out_holes.gd`** (`extends SceneTree`, env `RAW`, `CUT`, `OUT` folders). Flood each cut frame from its edges through pixels with alpha < 0.99; every other pixel with alpha < 1 is inside the subject: take its colour from the raw frame, alpha 1. Expected: frames 11, 21 and 55 have no holes when laid on blue.
- [ ] **Step 3: Build the sheet** with `build_monster_sheets.gd`: `CELL=320`, `MONSTER=star`, `PICK={"loading": [[53, 61], [1, 35]]}`, filled frames in `star_loading/`. Expected: 44 frames, 2240 × 2240. Import it with `compress/mode=1`, as `googi_waiting.webp`. Look at the sheet.
- [ ] **Step 4: Write the failing tests** in `tests/test_loading_star.gd` (host set-up as in `test_juice.gd`, restoring `show_after` after each test):

```gdscript
test_fast_wait_shows_nothing     # waiting 0.1 s, then waiting = false, 0.5 s more: never is_shown(); settle() returns within 0.1 s
test_slow_wait_shows_for_minimum # show_after = 0.05: is_shown() after 0.2 s; settle() returns no sooner than MIN_SHOWN after it appeared
test_not_waiting_never_appears   # show_after = 0.0, waiting false for 0.3 s: not is_shown()
test_star_never_blocks_taps      # mouse_filter == Control.MOUSE_FILTER_IGNORE
test_sheet_is_kept               # Art.warm(); Art.begin_screen(); Art.release_unused(): Art._cache.has(LoadingStar.SHEET)
```

- [ ] **Step 5:** Run `tools/run_tests.sh test_loading_star.gd`. Expected: FAIL (no `LoadingStar`).
- [ ] **Step 6: Implement `LoadingStar`** and add its sheet to the pictures `Art.warm()` keeps. 200 px box, centred in its parent. Loop: a 1.2 s clockwise turn eased with smoothstep (sheet frame 43 for the first half, frame 0 for the second), then frames 0–43 at 12 fps. It turns around the star's own middle: the centre of the circle through its points, about 9.5 % of the radius below the middle of its box; store it as a constant measured on frame 0. It fades in over 0.15 s. It runs even if the tree is paused.
- [ ] **Step 7:** Run the test again. Expected: `ALL PASSED (5)`.
- [ ] **Step 8:** Commit "The app's star moves: the loading star and its pictures".

### Task 2: Pictures loaded ahead

**Files:** Modify `scripts/ui/art.gd`; test `tests/test_art_memory.gd`

**Interfaces:**
- Produces, on `Art`:
  - `static func load_ahead(paths: Array[String]) -> void`: starts background loads, skipping cached and missing pictures
  - `static func load_ahead_ready() -> bool`: true when none is still loading; failed ones are dropped
  - `static func asked_for() -> Array[String]`: found, non-warmed pictures the current screen asked for, sorted

- [ ] **Step 1: Write the failing tests:**

```gdscript
test_load_ahead_gives_the_picture   # load_ahead([_PICTURE]); wait for ready; Art._ahead has it; Art.texture(_PICTURE) is that same object
test_load_ahead_skips_missing       # load_ahead(["res://assets/art/none.png"]): ready at once, texture() of it == null
test_unused_ahead_is_let_go         # load_ahead([_OTHER]), ready, begin_screen(), release_unused(): Art._ahead is empty, _cache lacks _OTHER
test_asked_for_lists_this_screen    # begin_screen(); texture(_THIRD): asked_for() == [_THIRD]
```

- [ ] **Step 2:** Run `tools/run_tests.sh test_art_memory.gd`. Expected: the new ones FAIL.
- [ ] **Step 3: Implement.** Finished pictures wait in `static var _ahead: Dictionary[String, Texture2D]`; `texture()` takes from it before calling `load()`; `release_unused()` empties it first, so its reference counts stay right.
- [ ] **Step 4:** Run again. Expected: ALL PASSED.
- [ ] **Step 5:** Commit "Art can load a page's pictures in the background".

### Task 3: Which pictures each page uses

**Files:**
- Create: `tools/list_screen_pictures.sh`, `tools/list_screen_pictures.gd`, `scripts/ui/screen_pictures.gd` (generated), `tests/test_screen_pictures.gd`

**Interfaces:**
- Consumes: `Art.asked_for()`, `Art.load_ahead()`, `Art.load_ahead_ready()`
- Produces: `class_name ScreenPictures`, `const LISTS: Dictionary` (scene path → picture paths), `static func for_screen(path: String) -> Array[String]` (empty when unknown)

- [ ] **Step 1: Write the failing tests:**

```gdscript
test_every_page_is_listed    # each GameCatalog.GAMES "scene", main_menu, games_island, player_select, family_picker, path_map, sticker_book, parent_area
test_listed_pictures_exist   # ResourceLoader.exists() for every picture
test_unknown_page_is_empty   # for_screen("res://none.tscn").is_empty()
```

- [ ] **Step 2:** Run `tools/run_tests.sh test_screen_pictures.gd`. Expected: FAIL.
- [ ] **Step 3: Write the tool.** The `.sh` clones the project and writes `override.cfg` as `run_tests.sh` does, runs the `.gd` in a window (pictures are asked for while drawing), and copies the generated file back. The `.gd` opens every page above with nothing cached, waits 0.5 s and writes `Art.asked_for()`. With `MEASURE=1` it writes nothing and prints, per page, load time and longest frame while opening, first with an empty list, then with pictures loaded ahead. It must finish within a minute per mode.
- [ ] **Step 4:** Run the tool, read through the generated file, run the tests. Expected: ALL PASSED.
- [ ] **Step 5:** Commit "A list of the pictures each page uses, and the tool that makes it".

### Task 4: Page changes use both

**Files:** Modify `scripts/ui/juice.gd:260-350`; test `tests/test_juice.gd`

**Interfaces:**
- Consumes: everything Tasks 1–3 produce

- [ ] **Step 1: Write the failing tests.** Each sets `tree.current_scene` to a throwaway node under the root first, so the test runner is not replaced, and puts the runner back afterwards.

```gdscript
test_change_scene_opens_and_uncovers # to sticker_book.tscn: it becomes current; within 3 s no CanvasLayer with layer 100 is left; Juice._changing is false
test_slow_change_shows_the_star      # show_after = 0.0, to path_map.tscn: a LoadingStar.is_shown() at some frame; cover gone within 4 s
test_change_during_change            # to sticker_book, then at once to games_island: games_island is current; never more than one LoadingStar; cover gone
test_missing_page_uncovers           # to "res://none.tscn": cover gone, Juice._changing false, a following change works
test_quick_second_change_keeps_ahead # while _changing, the earlier change's clean-up leaves Art._ahead alone
```

- [ ] **Step 2:** Run `tools/run_tests.sh test_juice.gd`. Expected: the star and clean-up tests FAIL.
- [ ] **Step 3: Implement.**
  - The star is a child of the cream `veil`, so it fades out with it; it is made once per change and shared by hops.
  - `load_ahead(ScreenPictures.for_screen(path))` starts right after the page's own load request, for hops too.
  - `_swap_scene(tree, path, loading, star)` waits for both the page and the pictures, with `star.waiting` true only during that wait.
  - `await star.settle()` comes just before the cover fades out. No star (null) works as now.
  - The clean-up timer calls `Art.release_unused` only when no change is under way; the later change does its own.
  - Update the doc comment of `change_scene`.
- [ ] **Step 4:** Run again. Expected: ALL PASSED.
- [ ] **Step 5:** Commit "Slow page changes show the star, and pages open without freezing".

### Task 5: Check it for real

**Files:** Modify `docs/art/art-asset-list.md` (the star's sheet and how it was made; run the list tool after adding art), `docs/02-architecture.md` (the new files)

- [ ] **Step 1:** Run `MEASURE=1 tools/list_screen_pictures.sh`. Expected on this Mac: longest freeze on the first Adventure path visit under 100 ms (was 621), parent area no worse than about 107 ms, others under 50 ms.
- [ ] **Step 2:** On a copy, in a window, with `show_after = 0.0`, save pictures of the star part-way through a change (upright, turning, yawning) and look at them: centred, no edge or holes, right size.
- [ ] **Step 3:** Run `tools/run_tests.sh`. Expected: `ALL PASSED (n)`.
- [ ] **Step 4:** Update the two docs, commit, and ask the user to try it on the tablet before merging.
