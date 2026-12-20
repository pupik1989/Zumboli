# Calm Storybook Style, Round 1: Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to carry out this plan task by task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** give every game a softened, still background, a flat cream top bar and slim progress bars in its area colour, and redo Animal Sorting with a cream card and spots on the ground.

**Architecture:**
- A new `SoftArt` helper makes and caches one small, pre-blurred, desaturated, cream-veiled copy of each background picture. Every game backdrop draws that copy, with no living shader.
- The area colour comes from `GameCatalog.color_for(game_id)`, read through `MiniGame.area_color()`. It is passed to the top bar (a new `FlatRoundFace` drawn inside each round button) and to `ProgressDots`, which draws bars.
- Animal Sorting's `SortBasket` and `SortItemView` are redrawn in code.

**Tech stack:** Godot 4.7, GDScript (typed). Tests are `RefCounted` suites in `tests/test_*.gd`, run by `tests/test_runner.tscn`.

**Spec:** `docs/superpowers/specs/2026-12-20-calm-storybook-style-design.md`

## Global constraints

- Cream is `AppTheme.CREAM` (`#fff8eb`). The area colour is the game's catalogue `color` (Animal Sorting: `#8450c0`).
- Nothing glossy, framed or rimmed. No red for mistakes.
- No new motion behind a task. Game backgrounds are still, with no living shader.
- The blur is made once per picture and cached. Nothing blurs every frame.
- Every word goes through `Loc.t`. Hebrew (RTL) and English both work. Tall and wide screens both work.
- Unchanged:
  - the menus' backgrounds (`main_menu.tscn`, `player_select.tscn`, `family_picker.tscn`, `AppTheme` painting);
  - `BigButton.home()` and `dress_round`;
  - the Adventure pages' living shader.
- Running tests (from the project root). The suite is the only runner and takes about 3 minutes. Run it in the background with a kill watchdog:
  1. `printf '[application]\nconfig/use_custom_user_dir=true\nconfig/custom_user_dir_name="ctg_art_test"\n' > override.cfg`
  2. `/Users/kodeshpopik/Downloads/Godot.app/Contents/MacOS/Godot --headless --import`
  3. `/Users/kodeshpopik/Downloads/Godot.app/Contents/MacOS/Godot --path . --headless res://tests/test_runner.tscn`
  4. `rm override.cfg`

  The last line of the output is `ALL PASSED (n)` or `FAILED k`, with `FAIL <file>: <test>` lines above it. Never touch `user://save.json`.
- Work on branch `style/calm-storybook`. Merge to `main` locally when the user agrees. Never push.

## Review focus

1. **Wide screens (tablet held sideways):** the soft background uses the `…w_…_wide` picture when the area is wider than tall, as today. Pinned in Task 2.
2. **Hebrew:** the bars fill from the right, Home sits in the Hebrew corner, and the glyphs aren't mirrored. Pinned in Tasks 3 and 4.
3. **Hint button disabled during a demo:** the flat face dims, as the painted one did. Pinned in Task 3.
4. **Twelve bars on a narrow phone:** they fit between the two buttons without overlapping. Pinned in Task 4.
5. **Pictures missing** (art failed to load, or a test build): every backdrop, face, bar, card and spot still draws in code. Pinned in Tasks 2 and 5.

---

### Task 1: Area colour lookup

**Files:**
- Modify: `scripts/core/game_catalog.gd` (add after `find()`, about line 167)
- Modify: `scripts/core/mini_game.gd` (add near the other helpers)
- Test: `tests/test_calm_style.gd` (new)

**Interfaces:**
- Produces:
  - `GameCatalog.color_for(game_id: String) -> Color`: the game's `"color"`, or `AppTheme.INK` for an unknown id.
  - `MiniGame.area_color() -> Color`, which is `GameCatalog.color_for(game_id)`.

- [ ] **Step 1: Write the failing test.** Create `tests/test_calm_style.gd` in the suite shape of `tests/test_juice.gd` (`extends RefCounted`, `failures`, `check()`, `setup(host)`, `_host`), with:

```gdscript
func test_area_colour_comes_from_the_catalog() -> void:
	check(GameCatalog.color_for("animal-sorting") == Color("#8450c0"), "Animal Sorting is Kisi purple")
	check(GameCatalog.color_for("no-such-game") == AppTheme.INK, "unknown game falls back to ink")
```

- [ ] **Step 2:** run the suite. Expected: `FAIL test_calm_style.gd: test_area_colour_comes_from_the_catalog` (script error: no `color_for`).
- [ ] **Step 3:** implement `static func color_for(game_id: String) -> Color` in `game_catalog.gd` using `find()`, and `func area_color() -> Color` in `mini_game.gd`.
- [ ] **Step 4:** run the suite. Expected: `ALL PASSED (236)`.
- [ ] **Step 5:** commit: `git add scripts/core/game_catalog.gd scripts/core/mini_game.gd tests/test_calm_style.gd && git commit -m "Area colour lookup for games"`

### Task 2: Soft, still game backgrounds

**Files:**
- Create: `scripts/ui/soft_art.gd` (`class_name SoftArt`, `extends RefCounted`)
- Modify:
  - `scripts/ui/soft_backdrop.gd`: new `@export var soft: bool = false`
  - `scripts/core/round_game.gd:325-335`: `soft = true`, `living = false`
  - `scenes/games/memory/memory_challenge.tscn` and `backwards_memory.tscn`: set `soft = true` on the backdrop node and remove `living = true` there if present
  - `scenes/games/animal_sorting/meadow_backdrop.gd`
  - `scenes/games/stop_and_go/stop_go_backdrop.gd`: remove `_POND_FROM_Y*`, the `make_living` call and the shader-parameter block
  - `scenes/games/space_focus/space_backdrop.gd`
- Test: `tests/test_calm_style.gd`

**Interfaces:**
- Produces: `SoftArt.background(path: String, area: Vector2, night: bool = false) -> Texture2D`.
  - It picks the wide variant exactly like `Art.background`.
  - It returns a cached `ImageTexture`, the same instance on every call for the same resolved path and `night`, or `null` when the picture is missing.
  - Draw it with `Art.draw_cover(canvas, tex, size)`.

What the copy holds:
- The source is shrunk so its longer side is 192 px, then box-blurred with radius 2 px (this matches the mock's ~6 px blur at phone size once stretched with linear filtering).
- Day: saturation set to 55 %, then mixed 45 % toward `AppTheme.CREAM`.
- Night (Space): saturation 70 %, brightness ×0.85, no cream.
- Call `decompress()` on the source image first if it is compressed.

- [ ] **Step 1: Write the failing tests.**

```gdscript
func test_soft_background_is_small_cached_and_calm() -> void:
	var path: String = Art.SORTING_DIR + "G-01_meadow.png"
	var soft: Texture2D = SoftArt.background(path, Vector2(720, 1280))
	check(soft != null, "made a soft copy")
	check(maxf(soft.get_width(), soft.get_height()) <= 192.0, "small: %s" % soft.get_size())
	check(SoftArt.background(path, Vector2(720, 1280)) == soft, "cached")
	var src: Image = Art.texture(path).get_image()
	if src.is_compressed():
		src.decompress()
	var a: Color = src.get_pixel(src.get_width() / 2, src.get_height() * 3 / 4)
	var b: Color = soft.get_image().get_pixel(soft.get_width() / 2, soft.get_height() * 3 / 4)
	check(b.s < a.s, "less saturated: %s -> %s" % [a.s, b.s])

func test_soft_background_wide_and_missing() -> void:
	var path: String = Art.SORTING_DIR + "G-01_meadow.png"
	var wide: Texture2D = SoftArt.background(path, Vector2(1280, 720))
	check(wide.get_width() > wide.get_height(), "wide area uses the wide picture")
	check(SoftArt.background("res://nope.png", Vector2(720, 1280)) == null, "missing picture -> null")

func test_game_backdrops_are_still() -> void:
	for script_path: String in ["res://scenes/games/animal_sorting/meadow_backdrop.gd",
			"res://scenes/games/stop_and_go/stop_go_backdrop.gd", "res://scenes/games/space_focus/space_backdrop.gd"]:
		var backdrop: Control = (load(script_path) as GDScript).new()
		_host.add_child(backdrop)
		check(backdrop.material == null, "%s has no living shader" % script_path)
		backdrop.queue_free()
	var soft: SoftBackdrop = SoftBackdrop.new()
	soft.art_path = "res://assets/art/backgrounds/B-02_memory_garden.png"
	soft.soft = true
	_host.add_child(soft)
	check(soft.material == null and not soft.is_processing(), "soft SoftBackdrop is still")
	soft.queue_free()
```

- [ ] **Step 2:** run the suite. Expected: the three new tests fail (no `SoftArt`, materials set).
- [ ] **Step 3:** implement `SoftArt.background`. Then switch each backdrop to draw `SoftArt.background(...)` through `Art.draw_cover` (Space with `night = true`), with no `make_living`. Each backdrop's code-drawn fallback stays as it is. In `SoftBackdrop`, `soft = true` uses `SoftArt` and skips both `living` and `sky_life`. In `space_backdrop.gd`, the twinkle dots stay, drawn in plain white at their current alpha, now that no shader reads their colour.
- [ ] **Step 4:** run the suite. Expected: `ALL PASSED (239)`.
- [ ] **Step 5:** commit: `git add -A scripts scenes tests && git commit -m "Game backgrounds: soft, still, pre-blurred copies (SoftArt)"`

### Task 3: Flat cream top bar

**Files:**
- Create: `scripts/ui/flat_round_face.gd` (`class_name FlatRoundFace`, `extends Control`)
- Modify: `scripts/ui/big_button.gd:147-155`
- Modify: the six `dress_top_bar` callers, each passing `area_color()`:
  - `scripts/core/round_game.gd:56`
  - `scenes/games/memory/memory_challenge.gd:46`
  - `scenes/games/pattern_train/pattern_train.gd:57`
  - `scenes/games/space_focus/space_focus.gd:53`
  - `scenes/games/stop_and_go/stop_and_go.gd:61`
  - `scenes/games/animal_sorting/animal_sorting.gd:50`
- Test: `tests/test_calm_style.gd`

**Interfaces:**
- Consumes: `MiniGame.area_color()` (Task 1).
- Produces:
  - `BigButton.dress_top_bar(home_button: Button, help_button: Button, prompt: Label = null, area_color: Color = AppTheme.INK) -> void`
  - `BigButton.dress_flat_round(button: Button, kind: String, color: Color, diameter: float = 96.0) -> void`, where `kind` is `"home"` or `"help"`. It clears `text` into `tooltip_text` (as `dress_round` does), gives every state's stylebox a `StyleBoxEmpty`, adds one `FlatRoundFace` child filling the button with `mouse_filter = IGNORE`, and keeps `Juice.press_bounce`.
  - `FlatRoundFace`, with `var kind: String` and `var color: Color`.
    - It draws a `CREAM` circle over a lip 4 px lower, in `color` at 25 % alpha.
    - Glyph: `"help"` is a "?" in the app font, bold, about 0.5 × the diameter, in `color`. `"home"` is a house line icon (roof polyline and body, about 0.09 × the diameter stroke, rounded) in `color`.
    - When its parent button is disabled it draws at alpha 0.35. Redraw on the button's `draw` signal.
    - The glyphs are never mirrored in RTL.

- [ ] **Step 1: Write the failing test.**

```gdscript
func test_top_bar_is_flat_in_the_area_colour() -> void:
	var bar: HBoxContainer = HBoxContainer.new()
	var home: Button = Button.new()
	home.text = "Home"
	var help: Button = Button.new()
	help.text = "?"
	bar.add_child(home)
	bar.add_child(help)
	_host.add_child(bar)
	var purple: Color = Color("#8450c0")
	BigButton.dress_top_bar(home, help, null, purple)
	for pair: Array in [[home, "home"], [help, "help"]]:
		var button: Button = pair[0]
		var face: FlatRoundFace = button.get_child(0) as FlatRoundFace
		check(button.icon == null and button.text.is_empty(), "no painted face, no word")
		check(face != null and face.kind == pair[1] and face.color == purple, "flat %s face in purple" % pair[1])
	check(home.tooltip_text == "Home", "tooltip kept")
	help.disabled = true
	await _host.get_tree().process_frame
	check((help.get_child(0) as FlatRoundFace).draw_alpha() < 0.5, "disabled hint dims")
	bar.queue_free()
```

  (`FlatRoundFace.draw_alpha() -> float` returns 1.0, or 0.35 when the parent button is disabled.)
- [ ] **Step 2:** run the suite. Expected: `FAIL test_calm_style.gd: test_top_bar_is_flat_in_the_area_colour`.
- [ ] **Step 3:** implement `FlatRoundFace`, `dress_flat_round`, and the new `dress_top_bar` (same prompt-hiding and layout-direction lines as now, calling `dress_flat_round(home, "home", area_color)` and `dress_flat_round(help, "help", area_color)`). Then update the six callers.
- [ ] **Step 4:** run the suite. Expected: `ALL PASSED (240)`. If an existing test checked `icon` on a game's top-bar button, update it to look for `FlatRoundFace` instead, and say so in the commit message.
- [ ] **Step 5:** commit: `git add -A scripts scenes tests && git commit -m "Games' top bar: flat cream buttons in the area colour"`

### Task 4: Progress bars in the area colour

**Files:**
- Modify: `scripts/ui/progress_dots.gd`
- Modify: the same six game files as Task 3, adding `progress_dots.area_color = area_color()` next to the `dress_top_bar` call (`_progress_dots` in `round_game.gd`)
- Test: `tests/test_calm_style.gd`

**Interfaces:**
- Consumes: `MiniGame.area_color()`.
- Produces:
  - `ProgressDots.area_color: Color` (default `AppTheme.INK`). Setting it redraws.
  - `ProgressDots.bar_color(state: int) -> Color`: the area colour with alpha 0.22 for `EMPTY`, 1.0 for `DONE`, 0.55 for `TRIED`.
  - `ProgressDots.bar_rects() -> Array[Rect2]`: the bars as drawn, in step order.
  - The public API (`setup`, `mark`, `show_fraction`, `steps_for`, `count`, the constants) is unchanged.

What the bars look like:
- Each bar is a rounded rect 8 px tall, as wide as fits (`floor((width − 8·(n−1)) / n)`, clamped to 12–28 px), centred.
- In RTL the order is reversed, as today.
- On fill, a short grow (scale ×1.25 and back, about 0.3 s, no gold). The H-10 art, `_cut_art`, the rings and `_COLORS` are removed.

- [ ] **Step 1: Write the failing tests.**

```gdscript
func test_bars_use_the_area_colour() -> void:
	var dots: ProgressDots = ProgressDots.new()
	dots.area_color = Color("#8450c0")
	check(is_equal_approx(dots.bar_color(ProgressDots.EMPTY).a, 0.22), "empty is faint")
	check(dots.bar_color(ProgressDots.DONE) == Color("#8450c0"), "done is full colour")
	check(is_equal_approx(dots.bar_color(ProgressDots.TRIED).a, 0.55), "tried is half")
	dots.free()

func test_twelve_bars_fit_a_narrow_bar_and_fill_from_the_right_in_hebrew() -> void:
	var dots: ProgressDots = ProgressDots.new()
	dots.size = Vector2(240, 54)
	_host.add_child(dots)
	dots.size = Vector2(240, 54)
	dots.setup(ProgressDots.MAX_DOTS)
	var rects: Array[Rect2] = dots.bar_rects()
	check(rects.size() == 12, "twelve bars")
	check(rects[0].position.x >= 0.0 and rects[11].end.x <= 240.0, "they fit")
	for i: int in 11:
		check(not rects[i].intersects(rects[i + 1]), "bars %d and %d don't overlap" % [i, i + 1])
	dots.layout_direction = Control.LAYOUT_DIRECTION_RTL
	check(dots.bar_rects()[0].position.x > dots.bar_rects()[11].position.x, "RTL: first step on the right")
	dots.queue_free()
```

- [ ] **Step 2:** run the suite. Expected: both tests fail (no `area_color`, `bar_color`, `bar_rects`).
- [ ] **Step 3:** implement the bar drawing, then set `area_color` in the six games.
- [ ] **Step 4:** run the suite. Expected: `ALL PASSED (242)`.
- [ ] **Step 5:** commit: `git add -A scripts scenes tests && git commit -m "Progress: slim bars in the area colour"`

### Task 5: Animal Sorting, cream card and spots on the ground

**Files:**
- Modify: `scenes/games/animal_sorting/sort_item_view.gd:126-133` (`_draw`)
- Modify: `scenes/games/animal_sorting/sort_basket.gd` (rewrite the drawing; the class name, the `pressed` signal, `setup`, `drop_point`, `highlight`, `wiggle` and `accept` stay)
- Modify: `scenes/games/animal_sorting/animal_sorting.gd`: pass the area colour to each spot, and add Kisi beside the card
- Test: `tests/test_calm_style.gd`

**Interfaces:**
- Consumes: `MiniGame.area_color()`.
- Produces:
  - `SortBasket.setup(sort_category: SortCategory, basket_index: int, width: float, ring_color: Color = AppTheme.INK) -> void`. The size is `Vector2(width, width * 1.12)`: a circle of diameter `width` at the top and an oval shadow below it.
  - `SortBasket.spot_rect() -> Rect2`: the circle's rect (local).
  - `SortBasket.drop_point()`: the circle's centre (global).
  - `SortBasket.glow: float` (0..1), driven by `wiggle()`.

Drawing:
- **Spot:**
  - a cream circle with a ring in `ring_color`, `width * 0.05` thick;
  - the sign picture inside via `SortItemView.draw_item` in a square of `width * 0.62`;
  - an oval shadow under it, `width * 0.85` × `width * 0.1`, black at 14 %;
  - when `glow > 0`, a soft ring in `AppTheme.GLOW` outside the circle, alpha = `glow`;
  - no `_front` child, and no G-02, G-03, G-04 or G-06.
- **Card:** a cream rounded square with corner `side * 0.16`, a soft shadow 6 px down in black at 12 %, and the item drawn as today. No G-05.
- **Kisi:** `HintGuide.cheering_buddy(game_id, side)` with `side = clamp(field.size.x * 0.2, 72, 110)`. It is placed beside the card, on the side with more room, vertically centred on the card, and moved again in `_layout()`. `mouse_filter` is set to ignore. It is hidden while the summary panel shows.

- [ ] **Step 1: Write the failing tests.**

```gdscript
func _spot() -> SortBasket:
	var category: SortCategory = SortCategory.new()
	category.name = "farm animals"
	var spot: SortBasket = SortBasket.new()
	_host.add_child(spot)
	spot.setup(category, 0, 150.0, Color("#8450c0"))
	return spot

func test_spot_is_a_circle_on_the_ground() -> void:
	var spot: SortBasket = _spot()
	check(spot.size == Vector2(150, 168), "circle plus shadow: %s" % spot.size)
	check(spot.spot_rect() == Rect2(0, 0, 150, 150), "circle on top")
	check(spot.drop_point().is_equal_approx(spot.get_global_rect().position + Vector2(75, 75)), "cards land in the middle")
	check(spot.get_child_count() == 0, "no basket front layer")
	spot.queue_free()

func test_spot_hint_glows_without_art() -> void:
	var spot: SortBasket = _spot()
	spot.wiggle()
	await _host.get_tree().create_timer(0.3).timeout
	check(spot.glow > 0.5, "glows: %s" % spot.glow)
	await _host.get_tree().create_timer(1.2).timeout
	check(spot.glow == 0.0, "glow fades out")
	spot.queue_free()

func test_sorting_screen_kisi_clear_of_card_and_spots() -> void:
	var game: Control = (load("res://scenes/games/animal_sorting/animal_sorting.tscn") as PackedScene).instantiate()
	_host.add_child(game)
	await _host.get_tree().create_timer(2.0).timeout
	var kisi: Control = game.find_child("Kisi", true, false) as Control
	check(kisi != null, "Kisi is there")
	var card: Control = game.get("_current") as Control
	if kisi != null and card != null:
		check(not kisi.get_global_rect().intersects(card.get_global_rect()), "Kisi clear of the card")
		for spot: SortBasket in game.get("_baskets"):
			check(not kisi.get_global_rect().intersects(spot.get_global_rect()), "Kisi clear of a spot")
	game.queue_free()
```

  (Name Kisi's node `"Kisi"`. If the scene's intro or demo delays the first card past 2 s, wait for `_current != null`, up to 6 s, instead of a fixed 2 s.)
- [ ] **Step 2:** run the suite. Expected: the three tests fail.
- [ ] **Step 3:** implement the spot, the card and Kisi as described above. Keep `_BASKET_GAP` and the layout maths. `_item_side()` and `_place_card()` already read the spots' height.
- [ ] **Step 4:** run the suite. Expected: `ALL PASSED (245)`.
- [ ] **Step 5:** commit: `git add -A scenes tests && git commit -m "Animal Sorting: cream card and spots on the ground"`

### Task 6: Look at it, and update the docs

**Files:**
- Modify: `docs/03-ux.md`:
  - the Backgrounds bullet (about line 75): game backgrounds are softened and still;
  - add a line on the flat top bar and the bars;
  - Animal Sorting: spots on the ground.
- Modify: the header comments of the files changed above, where they still mention living, baskets, gold dots or painted faces.

- [ ] **Step 1:** take screenshots of every game scene in `GameCatalog.GAMES`, at 450×800 and 800×450, in Hebrew. Use the capture pattern: a `SceneTree` script outside the project, run with `override.cfg` set to `ctg_art_test`, saving `get_viewport().get_texture().get_image()` after 2.5 s. Then view them. Expected:
  - every game shows the soft background, the flat purple-or-area-coloured buttons and the bars;
  - nothing overlaps the top bar;
  - Animal Sorting matches mock A1.
- [ ] **Step 2:** fix what the screenshots show. Re-run the suite. Expected: `ALL PASSED (245)`.
- [ ] **Step 3:** update `docs/03-ux.md` and the stale comments.
- [ ] **Step 4:** commit: `git add -A docs scripts scenes && git commit -m "Docs: calm storybook round 1"`
- [ ] **Step 5:** hand over to the user with a few screenshots, and ask them to try it on the tablet before the other games' own pass.
