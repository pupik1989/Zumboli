# Quest Stories Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add three picture stories (The Lost Friends, The Star Seeds, The Treehouse Village) that move on at the Adventure path's presents. A parent picks a story per child in Settings, and each story keeps its own progress.

**Architecture:**
- One shared engine: three story data files, one save format in `GameState`, one layered scene player, one collection view, one "story home" screen.
- The path plays scenes at presents, and the parent Settings tab picks the story.
- Every picture is pre-wired with a stand-in (a gradient, or the character's Twemoji), so the whole feature works before the owner makes any art.

**Tech Stack:** Godot 4.7.2, static-typed GDScript (no `:=`, tabs, `_private` names), `Loc.t()` with `assets/i18n/strings.csv`, `Speech.say()` (the device voice).

**Spec:** `docs/superpowers/specs/2026-12-14-quest-stories-design.md`

## Global Constraints

- Every visible text goes through `Loc.t("English")`, with a row in `assets/i18n/strings.csv`: `English,English,Hebrew`.
  - Hebrew speaks to the child in neutral forms (present plural or infinitive).
  - Narration is at most 2 short sentences per scene.
- No story character is one of the avatar animals in `GameState.AVATARS`:
  - Twemoji `1f436 1f431 1f430 1f43b 1f981 1f418 1f437 1f42e 1f433 1f989 1f98b 1f419`;
  - that is dog, cat, rabbit, bear, lion, elephant, pig, cow, whale, owl, butterfly, octopus.
- Stories: ids `friends`, `stars`, `village`, plus `none`.
  - Each story has 11 scenes: index 0 is the intro, 1-10 are the moments, and 10 is the celebration.
  - A new child, and a child loaded from an old save, has active story `friends` at the intro.
- Progress counts presents opened while that story is active. It is not tied to path step numbers.
- A finished story (10 moments) stays finished, and its presents are the plain treasure. "Start again" (with confirm) restarts it from the intro with an empty collection.
- Resetting a child (`GameState.reset_player`) also resets their stories. Delete removes them with the child.
- Scenes:
  - never during a game;
  - tap anywhere continues, and a small ✕ skips;
  - the voice is stopped when a scene closes;
  - aim for scenes of at most about 15 s of animation and voice.
- Missing art never breaks anything: `Art.texture()` returns null → stand-in.
- Square backgrounds (2048×2048) are drawn "cover". Characters are transparent PNGs.
- Tests never touch the real save:
  - Runs need `override.cfg` with `config/use_custom_user_dir=true` and `custom_user_dir_name="ctg_art_test"`.
  - The test runner aborts unless `OS.get_user_data_dir()` contains `ctg_art_test`.
  - Remove `override.cfg` after each run.
- The project is **not a git repository**: skip commit steps. Finish each task with the syntax check (`./.claude/skills/godot/scripts/check_syntax.sh`; the GameState/"depended scripts" errors are known false positives), then the task's test run.
- Godot binary: `~/Downloads/Godot.app/Contents/MacOS/Godot`. Run `--headless --import` after adding files.

## Review Focus

1. **An old save, or a child with no `story` key:** it must load with `friends` at the intro, with no crash and no lost path data. Test in Task 2: `test_old_save_gets_default_story`.
2. **Switching stories back and forth:** each story keeps its count, and the intro is not replayed for a story already started. Test in Task 2: `test_switch_keeps_each_progress`.
3. **A present opened while the active story is finished, or `none`:** the plain treasure plays, nothing advances, and there is no crash. Test in Task 2: `test_finished_story_does_not_advance`. Check in Task 5, step 4.
4. **Leaving mid-scene** (Home, or the app closes): the moment was already counted when the present opened, and it can be rewatched in the story home. It is never shown twice at the path. Test in Task 2: `test_open_present_counts_before_scene`.
5. **A wide screen (1600×900) and missing art:** scenes, the story home and the followers must look right with stand-ins and at PC size. Screenshots in Tasks 4, 5 and 6.

---

### Task 1: Art prompt file and asset names

The owner starts making pictures from this file while the code is built. The names here are what every later task loads.

**Files:**
- Create: `docs/art/art-prompts-v6-stories.md`

**Interfaces:**
- Produces the asset paths below. A later task must use exactly these names. `<dir>` is `res://assets/art/stories/<story>/`.

| Story | Kind | Files (`.png`) | Size, background |
|---|---|---|---|
| all | book button | `res://assets/art/ui/I-12_story_book` | 512, transparent |
| friends | scene backgrounds | `SF-00_invitation`, `SF-01_flowers`, `SF-02_leaves`, `SF-03_bushes`, `SF-04_beach`, `SF-05_shells`, `SF-06_ice`, `SF-07_snowy_sea`, `SF-08_launchpad`, `SF-09_rocket_ride`, `SF-10_moon_party` | 2048², solid |
| friends | friends, scene pose (facing the viewer, happy) | `SF-C-lamb`, `SF-C-fox`, `SF-C-hedgehog`, `SF-C-turtle`, `SF-C-crab`, `SF-C-penguin`, `SF-C-seal`, `SF-C-squirrel` | 1024², transparent |
| friends | friends, walking pose (side view, facing right) | `SF-W-<same 8 names>` | 1024², transparent |
| friends | props | `SF-P-balloon` (balloon carrying an invitation card), `SF-P-rocket` | 1024², transparent |
| friends | home, icon | `SF-H_meeting_place` (2048², solid), `SF-I_story` (512, transparent) | |
| stars | backgrounds | `SS-00_falling_star`, `SS-01_tulip`, `SS-02_tree_hollow`, `SS-03_seashell`, `SS-04_snowdrift`, `SS-05_waterfall`, `SS-06_mushrooms`, `SS-07_windy_hill`, `SS-08_ice_cave`, `SS-09_rainbow_hill`, `SS-10_shining_sky` | 2048², solid |
| stars | the little star | `SS-C-star` (happy), `SS-C-star_tumbling`, `SS-C-star_flying` | 1024², transparent |
| stars | seed, star pictures | `SS-P-seed`; `SS-K-flower`, `SS-K-songbird`, `SS-K-fish`, `SS-K-snowflake`, `SS-K-sailboat`, `SS-K-snail`, `SS-K-kite`, `SS-K-deer`, `SS-K-giraffe` (glowing gold outline drawings) | 1024², transparent |
| stars | home, icon | `SS-H_night_sky` (2048², solid), `SS-I_story` | |
| village | backgrounds | `SV-00_clearing`, `SV-01_treehouse`, `SV-02_bridge`, `SV-03_lanterns`, `SV-04_swing`, `SV-05_beaver`, `SV-06_garden`, `SV-07_duck`, `SV-08_pond`, `SV-09_frog`, `SV-10_festival` | 2048², solid |
| village | pieces, neighbours | `SV-P-treehouse`, `SV-P-bridge`, `SV-P-lanterns`, `SV-P-swing`, `SV-P-garden`, `SV-P-pond`; `SV-C-beaver`, `SV-C-duck`, `SV-C-frog` | 1024², transparent |
| village | home, icon | `SV-H_village` (2048², solid: an empty clearing with one big old tree, open ground left and right), `SV-I_story` | |

Each moment's background shows its place *without* the moment's character: the character is its own layer, animated in. The intro and celebration backgrounds can include painted crowd details.

- [ ] **Step 1: Write the file** in the format of `docs/art/art-prompts-v4-gaps.md`:
  - a short intro, a table of sections with counts, and "How to make one picture";
  - then one section per story, in this order: **characters first** (each made once; later prompts say "Attach: `SF-C-lamb.png`" so it stays the same), then props and pieces, then the 11 backgrounds, then home and icon;
  - every prompt gets the shared style paragraph from v4.
  - Backgrounds: "Square image, 2048×2048 … everything important in the middle 60%, calm lower fifth for a line of text, no characters, no text".
  - Transparent pictures: "Transparent background, PNG … not a drawn checkerboard".
  - Each background prompt names the place, light and season from the spec's story content.
  - The star pictures are "soft glowing golden line drawings, like a constellation, with small star dots at the corners".
  - End with a "For the developer" table that maps the groups to `scripts/stories/story_*.gd`.
- [ ] **Step 2: Check** that every name in the table above appears exactly once as a *Save as* line:

  ```bash
  grep -o 'assets/art/[a-z/]*/S[FSV]-[A-Za-z0-9_-]*\.png\|I-12_story_book\.png' docs/art/art-prompts-v6-stories.md | sort | uniq -d
  ```

  It should print nothing (no duplicates). Then count the *Save as* lines: the expected total is 80.

### Task 2: Story progress in the save, with a test runner

**Files:**
- Create: `scripts/core/story_progress.gd`, `tests/test_runner.gd`, `tests/test_runner.tscn`, `tests/test_story_progress.gd`
- Modify: `scripts/autoload/game_state.gd`:
  - `_empty_data()` (around line 656): add a `"story"` key;
  - `_clean_data()` (around line 594): clean `raw["story"]`;
  - add accessors after `path()` (around line 352).
- Modify: `export_presets.cfg`: add `tests/*` to every preset's `exclude_filter`.

**Interfaces:**
- Produces `class_name StoryProgress extends RefCounted`. These are pure static functions on the child's story dictionary `{"active": String, "stories": {id: {"reached": int, "introSeen": bool}}}`:
  - `const IDS: Array[String] = ["friends", "stars", "village"]`
  - `const NONE: String = "none"`
  - `const MOMENTS: int = 10`
  - `static func empty() -> Dictionary`: `{"active": "friends", "stories": {}}`
  - `static func clean(raw: Variant) -> Dictionary`: unknown ids are dropped, `reached` is clamped to 0..10, and a missing value gives `empty()`.
  - `static func reached(story: Dictionary, id: String) -> int`
  - `static func is_done(story: Dictionary, id: String) -> bool`
  - `static func needs_intro(story: Dictionary) -> bool`: true when the active story is not `none`, its intro is not seen, and it is not done.
  - `static func open_present(story: Dictionary) -> int`: when the active story can move on, adds 1 to `reached` and returns the new moment (1..10); otherwise returns -1. It sets `introSeen` too.
- Produces on `GameState`; each setter calls `save_data()`:
  - `func story_for(player_id: String) -> Dictionary`
  - `func story() -> Dictionary` (the active child's)
  - `func set_active_story(player_id: String, id: String) -> void`: `id` is one of `StoryProgress.IDS` or `NONE`.
  - `func mark_intro_seen() -> void`
  - `func open_story_present() -> int`: wraps `StoryProgress.open_present` for the active child.
  - `func restart_story(player_id: String, id: String) -> void`: sets that story back to `{"reached": 0, "introSeen": false}`.
- Produces a test runner:
  - `tests/test_runner.tscn` (a Node with `tests/test_runner.gd`) runs every `res://tests/test_*.gd`. Each is a `RefCounted` with `func test_*() -> void` methods and a `var failures: Array[String]`, plus `func check(ok: bool, what: String) -> void`.
  - It prints `PASS name` or `FAIL name: what`, then `ALL PASSED` or `FAILED n`, and calls `get_tree().quit(1 if failed else 0)`.
  - It first checks `OS.get_user_data_dir().contains("ctg_art_test")`; if not, it prints `REFUSED: not the test user dir` and quits with 2.
  - Tests that use `GameState` add their own child with `GameState.add_player(...)` and delete it at the end.

- [ ] **Step 1: Write `tests/test_story_progress.gd`** with these tests:
  - `test_empty_is_friends_at_intro`: `empty().active == "friends"`, `needs_intro(empty()) == true`, `reached(empty(), "friends") == 0`.
  - `test_open_present_counts_to_ten`: open 10 times on a fresh story: the returns are 1..10; the 11th returns -1; `is_done(s, "friends")`.
  - `test_finished_story_does_not_advance`: after 10, `open_present` returns -1, `reached` stays 10, and `needs_intro` is false.
  - `test_none_does_not_advance`: with `active = "none"`, `open_present` returns -1 and `needs_intro` is false.
  - `test_switch_keeps_each_progress`:
    1. friends ×3;
    2. set active to stars, then open ×2;
    3. back to friends, then open → 4;
    4. `reached(s, "stars") == 2`;
    5. `needs_intro` is false for friends, because its intro was already seen.
  - `test_open_present_counts_before_scene`: in `GameState`, `open_story_present()` returns 1 and `story_for(id)` shows `reached == 1` right away.
  - `test_clean_rejects_junk`: `clean({"active": "dragons", "stories": {"friends": {"reached": 99}, "x": {}}})` gives active `friends`, friends reached 10, and no `x`.
  - `test_old_save_gets_default_story`: `GameState._clean_data({"path": {"step": 7}})["story"] == StoryProgress.empty()`, and `path.step == 7`.
  - `test_reset_player_resets_story`: add a child, open 3, call `reset_player`, and reached is 0 with the active story `friends`.
  - `test_restart_story`: finish stars, call `restart_story(id, "stars")`, then `reached == 0` and `needs_intro` is true when stars is active.
- [ ] **Step 2: Write the runner, then run it.** It should fail because `StoryProgress` is missing:

  ```bash
  printf '[application]\nconfig/use_custom_user_dir=true\nconfig/custom_user_dir_name="ctg_art_test"\n' > override.cfg
  ~/Downloads/Godot.app/Contents/MacOS/Godot --headless --import >/dev/null 2>&1
  ~/Downloads/Godot.app/Contents/MacOS/Godot --path . --headless res://tests/test_runner.tscn; echo "exit $?"; rm -f override.cfg
  ```

  Expected: a parse error or FAIL lines, and a non-zero exit.
- [ ] **Step 3: Implement `StoryProgress` and the `GameState` changes.**
  - `_empty_data()` gets `"story": StoryProgress.empty()`.
  - `_clean_data` sets `data["story"] = StoryProgress.clean(raw.get("story"))`.
  - `_reset_progress` already rebuilds from `_empty_data()`, so a reset resets the stories with no extra code.
- [ ] **Step 4: Run the tests again** with the same command. Expected: `ALL PASSED`, `exit 0`, and no `override.cfg` left.

### Task 3: Story data and the catalog

**Files:**
- Create: `scripts/stories/story_catalog.gd`, `scripts/stories/story_friends.gd`, `scripts/stories/story_stars.gd`, `scripts/stories/story_village.gd`, `tests/test_story_catalog.gd`
- Modify: `assets/i18n/strings.csv` (every new English line, with its Hebrew)

**Interfaces:**
- Consumes `StoryProgress.IDS` and `StoryProgress.MOMENTS`.
- Produces `class_name StoryCatalog extends RefCounted`:
  - `static func story(id: String) -> Dictionary` ({} if unknown)
  - `static func scene(id: String, index: int) -> Dictionary`
  - `static func art(id: String, name: String) -> String`: returns `"res://assets/art/stories/%s/%s.png"`.
- Each `story_<id>.gd` holds `const STORY: Dictionary` with these keys:
  - `"id"`, `"title"` (English, for `Loc.t`), `"icon"` (an art name such as `"SF-I_story"`) and `"emoji"` (a Twemoji fallback).
  - `"scenes"`: Array of 11 scene dictionaries.
  - `"collection"`: `{"bg": name, "tint": [Color, Color], "unfound": "silhouette" | "faint", "items": [item…]}`.
  - Each item: `{"id", "art", "emoji", "spot": Vector2 (0..1 of the view), "size": float (0..1 of the view's shorter side), "moment": int}`. An item is found when `reached >= moment`.
  - `friends` has 8 items (moments 1-8); `stars` and `village` have 9 (moments 1-9).
- Scene dictionary:
  - `"bg"`: an art name, plus `"tint": [Color top, Color bottom]` as the stand-in gradient.
  - `"say"`: the English narration.
  - `"fx"`: one of `"sparkles", "leaves", "snow", "stars", "bubbles", "confetti", ""`.
  - `"layers"`: an Array. Each layer is `{"art": name, "emoji": code, "at": Vector2 (0..1 of the view), "size": float (0..1 of the view's shorter side), "enter": one of "hop_left", "hop_right", "drop", "rise", "fade", "grow", "idle": one of "bob", "sway", "wave", "twinkle", "none", "delay": float s, "flip": bool}`. A layer may instead be `{"avatar": true, "at", "size", "enter", "idle"}`, which draws the child's avatar badge.
- Twemoji fallbacks, all present in `assets/twemoji/`:
  - friends: lamb `1f411`, fox `1f98a`, hedgehog `1f994`, turtle `1f422`, crab `1f980`, penguin `1f427`, seal `1f9ad`, squirrel `1f43f`; balloon `1f388`, rocket `1f680`;
  - star `2b50`, seed `2728`, plus a fitting code per star picture;
  - beaver `1f9ab`, duck `1f986`, frog `1f438`, and fitting codes for the village pieces.
  - The project holds only the Twemoji it uses (284). Of the codes above, these are **missing** and must be added as SVGs from the Twemoji project (CC-BY 4.0, already credited in the About tab), using the same file naming: `1f411 1f994 1f422 1f9ad 1f43f 1f388 2728 1f9ab 1f986 1f4d6`. The same goes for any piece or star-picture code chosen later.
  - Check with `ls assets/twemoji/<code>.svg`. Never use a code from `GameState.AVATARS`.

- [ ] **Step 1: Write `tests/test_story_catalog.gd`:**
  - `test_three_stories_eleven_scenes`: for each id in `IDS`, `story(id).scenes.size() == 11`.
  - `test_every_scene_has_text_and_tint`: `say` is not empty, there are 2 tint colours, and `Loc` has a Hebrew row (`TranslationServer` with locale `he` gives a different string from the English for `say`).
  - `test_no_avatar_animals`: no layer or item `emoji` is in `GameState.AVATARS`.
  - `test_every_emoji_exists`: `ResourceLoader.exists("res://assets/twemoji/%s.svg" % code)` for every layer and item emoji.
  - `test_items_unlock_in_order`: every item's `moment` is in 1..10, `spot` is inside 0..1, and friends item moments are 1..8.
  - `test_art_names_match_prompt_file`: every `art`/`bg`/`icon` name appears in `docs/art/art-prompts-v6-stories.md` (read the file with `FileAccess`).
- [ ] **Step 2: Run the tests** (the Task 2 command). Expected: FAIL, because `StoryCatalog` is missing.
- [ ] **Step 3: Write the three data files and the catalog**, following the spec's story content.
  - The avatar layer is in every scene.
  - Each moment layer uses the moment's character with `hop_left` or `hop_right`, or `rise` for seeds.
  - The friends celebration has all 8 friends; the stars celebration has the flying star.
  - Village collection spots are first guesses, to be tuned when `SV-H` exists.
  - Add the Hebrew rows for every `say`, `title`, and the strings in Tasks 4–7.
- [ ] **Step 4: Run the tests.** Expected: `ALL PASSED`.

### Task 4: The scene player

**Files:**
- Create: `scenes/story/story_scene_player.gd` (`class_name StoryScenePlayer extends Control`), `scenes/story/story_stage.gd` (`class_name StoryStage extends Control`, which draws the background and layers), `scripts/stories/story_voice.gd`, `tests/test_story_player.gd`

**Interfaces:**
- Consumes `StoryCatalog.scene()` and `StoryCatalog.art()`, `Art.texture()`, `AvatarView.texture_for()`, and `Speech.say()` / `Speech.stop()`.
- Produces:
  - `class_name StoryVoice`:
    - `static func say(story_id: String, index: int, text: String) -> void`: for now, `Speech.say(text)`. This is the one place where recorded clips plug in later.
    - `static func stop() -> void`
  - `StoryScenePlayer.play(story_id: String, index: int, avatar_code: String) -> void`: a coroutine that returns when the child taps after the scene has run, or taps ✕.
  - `signal closed`
  - `static func show_over(parent: Control, story_id: String, index: int, avatar_code: String) -> void`: adds a full-rect player, awaits `play`, then frees it. Callers use this.
- How it behaves:
  - The player covers its parent and stops mouse events below it.
  - Background: drawn cover-fit, with a slow camera from scale 1.0 to 1.06 and a drift of 2% across the scene.
  - Layers: enter presets of about 0.5–0.7 s with `delay`, and idle presets that loop.
  - Particles: about 30 small drawn pieces for the scene's `fx`.
  - Narration: `Loc.t(say)` is shown at the bottom on a soft dark band (font 34, wraps, centred) and spoken through `StoryVoice.say`.
  - Taps before the enter animations finish (about 1.2 s) are ignored. After that, any tap closes the scene. The ✕ (top corner, 72 px, `BigButton.dress_round`-style, `I-05`-like) closes it at any time.
  - The voice stops when the scene closes.
  - "Tap to go on" (`Loc.t`) fades in after the voice ends, or after 6 s.

- [ ] **Step 1: Write `tests/test_story_player.gd`:**
  - `test_play_closes_on_skip`:
    1. Create the player in the tree and start `play("friends", 1, "1f436")`.
    2. After 2 frames, call its `skip()`.
    3. The coroutine ends within 1 s, and `closed` was emitted.
  - `test_tap_ignored_at_start`: a tap at 0.1 s does not close it; a tap at 1.5 s does.
  - `test_stand_ins_without_art`: with no story art on disk, `StoryStage` reports `has_background() == false`. All layers have a texture (Twemoji or the avatar), and none is null.
- [ ] **Step 2: Run the tests.** Expected: FAIL.
- [ ] **Step 3: Implement** `StoryStage` (drawing and animation state) and `StoryScenePlayer` (input, text, voice, closing). Give the player a `skip() -> void` method and an `_on_tap()` handler for the tests.
- [ ] **Step 4: Run the tests.** Expected: `ALL PASSED`.
- [ ] **Step 5: Screenshot check.**
  - Use a temporary `_tmp_*.tscn` in the root plus the `override.cfg` harness, with a watchdog `get_tree().create_timer(60).timeout.connect(get_tree().quit)`.
  - Shoot scenes `friends` 0, 4, 10; `stars` 3; `village` 5, at 720×1280 and at 1600×900.
  - Save them to the scratchpad, check that the stand-ins look intentional, the text is readable and nothing is cut, then delete the temp files.

### Task 5: The path plays the story

**Files:**
- Modify: `scenes/path/path_map.gd`:
  - `_ready()` (around lines 33–55): the intro;
  - `_on_game_finished()` (around lines 160–200): the treasure branch;
  - add the followers.
- Create: `scenes/path/path_followers.gd` (`class_name PathFollowers extends Control`)

**Interfaces:**
- Consumes:
  - `GameState.story()`, `needs_intro`, `mark_intro_seen()`, `open_story_present()`;
  - `StoryScenePlayer.show_over()`;
  - `path_view.trail_point(step: int, weight: float) -> Vector2` (`scenes/path/path_view.gd:109`);
  - `StoryCatalog`.
- Produces `PathFollowers`:
  - `func setup(found: Array[Texture2D]) -> void`: the newest 4 found friends' walking pictures (`SF-W-*`, or their Twemoji).
  - `func place(points: Array[Vector2]) -> void`: one point per follower.
  - It is placed in `path_view` like the avatar.
  - Points are `trail_point(step - 1, 1.0 - 0.22 * (i + 1))`, with a fallback to the start of the trail, and the followers hop with the avatar while it walks.

- [ ] **Step 1: Intro.** In `_ready()`, after `_say_next()`:
  - if `StoryProgress.needs_intro(GameState.story())`, set `_busy = true`;
  - await `StoryScenePlayer.show_over(self, active, 0, avatar)`;
  - call `GameState.mark_intro_seen()`, set `_busy = false`, then say the next stop again.
- [ ] **Step 2: Presents.** In the `PathPlanner.is_treasure(from)` branch:
  - `var moment: int = GameState.open_story_present()`;
  - if `moment > 0`: confetti and chime as now, a 0.8 s pause, then `await StoryScenePlayer.show_over(self, active, moment, avatar)`;
  - else: the current treasure code, unchanged.
  - Then the walk happens as before.
- [ ] **Step 3: Followers.** They show only while `friends` is the active story. Build them in `_ready()`, re-place them after every `_place_avatar` / `_walk_step`, and refresh them after a moment that found a friend.
- [ ] **Step 4: Check by screenshots** in the test user dir (same harness as Task 4, step 5).
  - Set up a child with `path.step = 4`, active `friends`, intro not seen.
  - Open the path: the intro shows; close it.
  - Play the stop by calling `_on_game_finished(null)` from the test after `GameState.end_path_stop()`: moment 1 shows.
  - Close it: one follower is behind the avatar.
  - Set active to `none` and repeat at a later present: the plain "You found a treasure!" shows and nothing advances.
  - Shoot at both sizes.

### Task 6: "My story" button and the story home

**Files:**
- Create: `scenes/story/story_home.tscn` and `scenes/story/story_home.gd` (the screen); `scenes/story/collection_view.gd` (`class_name CollectionView extends Control`)
- Modify: `scripts/main_menu.gd` `_build_top_bar()` (around lines 34–52): add the button before the parent gate.

**Interfaces:**
- Consumes `StoryCatalog`, `StoryProgress`, `GameState.story()` and `StoryScenePlayer.show_over()`.
- Produces:
  - `CollectionView.setup(story_id: String, reached: int) -> void`. It draws the collection `bg` cover-fit (stand-in: its `tint` gradient), then each item at `spot`/`size`:
    - found: the full picture;
    - not found: a `silhouette` (the picture modulated to `Color(0, 0, 0, 0.28)`) or `faint` (alpha 0.18).
    - A newly found item (`moment == reached`) pops in once.
  - `story_home.gd`, top to bottom:
    - the Home button (`BigButton.home()`);
    - a story switcher showing each story whose `reached > 0` or whose intro was seen, as its icon (stand-in: the Twemoji), with the active one first;
    - the `CollectionView` (about 60% of the height);
    - a horizontal scroll row of scene thumbnails: the scene's background, or its tint with its main layer's emoji. Shown: 0..reached for the selected story. Tapping one plays it with `show_over`.
  - The home-map button is a round 110 px button (`BigButton.dress_round(button, "I-12_story_book")`; stand-in Twemoji `1f4d6`). It is shown only when some story has `introSeen` or `reached > 0`, and it opens `res://scenes/story/story_home.tscn`.
  - `GameState.return_scene` must lead back to the home map.

- [ ] **Step 1:** Build `CollectionView`, then the story home, then the button.
- [ ] **Step 2: Check by screenshots** with these children:
  - friends at 4 found;
  - stars finished;
  - a child who never started (no button).
  - For each: the home map, the story home with the switcher, and a replayed thumbnail. Shoot at both sizes.

### Task 7: Parent Settings, story section

**Files:**
- Modify: `scenes/parent/parent_area.gd` `_build_settings()` (around line 113): add a "Story" card after "Spoken instructions".

**Interfaces:**
- Consumes:
  - `GameState.players()`, `story_for()`, `set_active_story()`, `restart_story()`;
  - `_choice_row(values, labels, current, apply, in_place)` (`parent_area.gd:236`);
  - `ParentUi.card/heading/label/button/icon_row`.
- Produces the card, with:
  - a one-line explanation (`Loc.t("A picture story that moves on at every present on the Adventure path.")`);
  - per child:
    - `icon_row(avatar, name)`;
    - a choice row of `friends / stars / village / none` with the labels `Loc.t(story title)` and `Loc.t("No story")`;
    - a progress label such as `Loc.t("%s: %d of 10") % [title, reached]` for each started story, or "finished" (`Loc.t("%s: finished")`);
    - a "Start again" button for each finished story. It confirms in place, the way `children_panel.gd` does with `_confirm` and `_confirm_row`, then calls `restart_story` and rebuilds the tab.

- [ ] **Step 1: Implement the card.** Picking a choice calls `set_active_story(id, value)` and rebuilds the tab (as the language row does).
- [ ] **Step 2: Add a test** to `tests/test_story_progress.gd`: `test_set_active_story_rejects_unknown`: `set_active_story(id, "dragons")` leaves the active story unchanged. Run all tests. Expected: `ALL PASSED`.
- [ ] **Step 3: Check by screenshots** of the Settings tab, with two children (one with friends 3/10, one with stars finished), in Hebrew and English, including the confirm row.

### Task 8: Docs and final check

**Files:**
- Modify:
  - `docs/03-ux.md`: Adventure (presents play story moments), the home map ("My story"), and the UX rules (scenes are never during a game);
  - `docs/05-data-model.md`: the `story` key and its fields;
  - `docs/07-parent-dashboard.md`: the Settings story card;
  - `docs/art/art-asset-list.md`: a status line pointing to v6;
  - the spec's status line: "Built (date)".

- [ ] **Step 1:** Update the docs.
- [ ] **Step 2:** Run all tests (Task 2 command), the syntax check, and `--import`. Expected:
  - `ALL PASSED`;
  - only the known false positives;
  - no `_tmp_*` or `override.cfg` files in the root (`ls | grep -E "_tmp|override"` prints nothing).
