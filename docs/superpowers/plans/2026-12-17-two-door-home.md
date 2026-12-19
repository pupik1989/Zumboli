# Two-door Home Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** The home screen offers two picture doors, Adventure (path) and Games (the island), side by side.

**Architecture:** `main_menu.tscn` stays the home (every screen already routes there) but its body becomes two doors. The island (`HomeMap`) moves to a new `scenes/games_island.tscn`. The painted trail sign on the island becomes scenery: not an area and not tappable.

**Tech Stack:** Godot 4.7, GDScript (static typing, tabs). Tests: `res://tests/test_*.gd` via `tests/test_runner.tscn`, in the `ctg_art_test` user dir (override.cfg), never the real save.

**Spec:** `docs/superpowers/specs/2026-12-17-two-door-home-design.md`

## Global Constraints
- Door art: `res://assets/art/menu/C-01_adventure_map.png` (Adventure), `res://assets/art/menu/C-02_free_play_blocks.png` (Games); words `Loc.t("Adventure")`, `Loc.t("Games")` (add "Games" to `assets/i18n/strings.csv` with Hebrew "משחקים" if missing).
- No speech on door tap. Doors row follows the app language (Adventure first = right in Hebrew).
- Not a git repo: no commit steps.
- Test command: write override.cfg, `Godot --headless --import`, `Godot --path . --headless res://tests/test_runner.tscn`, remove override.cfg; expect `ALL PASSED (n)`.

## Review Focus
- A tap on the painted sign must choose nothing (not the nearest area) — Task 1 test.
- Android Back on the island goes to the doors, not out of the app — Task 2 test (notification).
- A family with one game opened from the island returns to the island after the game — Task 2 (family_picker return_scene).
- "Time for a break!" still covers the doors and blocks them — Task 3 test.
- Wide (1600×900) and tall (720×1280) screens both fit the two doors — Task 3 test.

---

### Task 1: Trail sign becomes scenery
**Files:** Modify `scripts/ui/home_map.gd`; Modify `tests/test_home_adventures.gd`
**Produces:** `HomeMap.TRAIL_SIGN: String = "trail-sign"` (replaces `ADVENTURE`), `HomeMap.sign_center() -> Vector2`; `area_ids()` never contains it; `area_at()` returns -1 within the sign's radius.
- [ ] Tests: `test_no_trail_area` (both layouts: `not area_ids().has(HomeMap.TRAIL_SIGN)`); `test_tap_on_sign_chooses_nothing` (tap at `sign_center()`, wait 3 s, no `area_chosen`); `test_area_apart_from_trail` uses `sign_center()`.
- [ ] Run → fail. Implement. Run → pass.

### Task 2: Games island screen
**Files:** Create `scenes/games_island.tscn`, `scripts/games_island.gd`; Modify `scripts/family_picker.gd` (back/return to island); Create `tests/test_two_door_home.gd`
**Produces:** `const GamesIsland.SCENE: String = "res://scenes/games_island.tscn"`; island has `HomeMap` + top bar with `BigButton.home()` → main menu; `area_chosen` → `GameState.picker_family = id`, open family picker; Back → main menu; sets `GameState.return_scene = SCENE`.
- [ ] Tests: island instantiates with a `HomeMap` child and a Home button; family_picker source routes Home/return to the island.
- [ ] Implement; run → pass.

### Task 3: Doors home
**Files:** Modify `scenes/main_menu.tscn`, `scripts/main_menu.gd`; tests in `tests/test_two_door_home.gd`; Modify `docs/03-ux.md`
**Produces:** two Buttons named `AdventureDoor`, `GamesDoor` with meta `"scene"` = path scene / island scene; box is HBox when width > height else VBox-like stacking.
- [ ] Tests: both doors exist with the right `"scene"` meta; the doors fit inside 720×1280 and 1600×900; with play time up the break cover is above the doors.
- [ ] Implement; run full suite → ALL PASSED; open menu, island, path headless with no script errors.
