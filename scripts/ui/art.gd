class_name Art
extends RefCounted
## The painted storybook pictures (assets/art/, see docs/art/art-asset-list.md) and helpers to draw
## them from a _draw() callback. The pictures are not square and leave a margin around the
## subject, so they are drawn by fitting or by anchoring, never stretched.

const PATH_DIR: String = "res://assets/art/path/"
const SPACE_DIR: String = "res://assets/art/space/"
const STOPGO_DIR: String = "res://assets/art/stopgo/"
const SORTING_DIR: String = "res://assets/art/sorting/"
const UI_DIR: String = "res://assets/art/ui/"
const MEMORY_DIR: String = "res://assets/art/memory/"
const _LIVING_SHADER: String = "res://scenes/path/living_page.gdshader"
## How many animation frames a painted picture has (see frames()).
const FRAME_COUNT: int = 4

## Pictures that are first asked for while drawing (a texture first loaded in _draw shows blank):
## loaded once at start-up by warm().
const _DRAWN: Array[String] = [
	"ui/L-10_card_back", "ui/L-11_empty_card", "ui/I-01_finger_point", "ui/I-02_finger_tap", "ui/I-03_finger_no",
	"patterns/L-43_flower_pot", "patterns/L-44_flower_head", "patterns/L-40c_locomotive", "patterns/L-41c_wagon", "patterns/L-45_train_wheel",
	"sorting/G-60_rule_colour", "sorting/G-61_rule_shape", "ui/I-10_summary_panel",
	"space/E-01_night_sky", "stopgo/F-01_evening_park", "sorting/G-01_meadow", "backgrounds/B-02_memory_garden",
	"space/E-01w_night_sky_wide", "stopgo/F-01w_evening_park_wide", "sorting/G-01w_meadow_wide",
	"backgrounds/B-02w_memory_garden_wide",
	"ui/L-13_question",
	"path/D-90_bird", "path/D-91_leaf", "path/D-92_fish_jump", "path/D-93_shooting_star",
	"path/D-66_snowflake", "path/D-71_rocket", "path/D-82_seagull", "path/D-83_parrot", "path/D-84_balloon",
	"path/D-85_tumbleweed", "path/D-86_robin", "path/D-87_dragon", "path/D-88_astronaut", "path/D-89_bee"]

static var _cache: Dictionary[String, Texture2D] = {}
static var _panels: Dictionary[Texture2D, StyleBoxTexture] = {}
static var _used: Dictionary[Texture2D, Rect2] = {}
## used_region looks at a copy about this many pixels across.
const _SCAN_SIDE: float = 160.0

## Which screen last asked for each picture (see release_unused). Counts up once per screen.
static var _screen: int = 0
static var _asked_on: Dictionary[String, int] = {}
## The warmed pictures (_DRAWN): always kept.
static var _kept: Dictionary[String, bool] = {}
## Pictures being loaded in the background for the next screen, and those that are ready for it.
static var _loading: Array[String] = []
static var _ahead: Dictionary[String, Texture2D] = {}
## Whether pictures can load in the background. Not in browsers (the web build has no threads): there
## load_ahead_ready() loads a few at a time instead, so the page keeps moving. Tests change it.
static var threads: bool = OS.has_feature("threads")
## Without threads: how long one call may go on starting pictures (milliseconds).
const _LOAD_SLICE_MS: int = 10


## Loads the pictures that are first needed while drawing (see _DRAWN), so they never show blank, and
## the loading star's, which can't be waited for.
static func warm() -> void:
	for id: String in _DRAWN:
		var path: String = "res://assets/art/" + id + ".png"
		_kept[path] = true
		texture(path)
	_kept[LoadingStar.SHEET] = true
	texture(LoadingStar.SHEET)


## Gets the living pages' shader ready at start-up: the graphics card otherwise prepares it when the
## first living page opens, a long stop in a browser. It is prepared by drawing with it, once as a
## polygon (the Adventure map) and once as a rectangle (the games), each a dot under everything else.
static func warm_shader(tree: SceneTree) -> void:
	var layer: CanvasLayer = CanvasLayer.new()
	layer.name = "WarmShader"
	layer.layer = -100
	var dot: Control = Control.new()
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	make_living(dot)
	var tex: Texture2D = texture(LoadingStar.SHEET)
	dot.draw.connect(func() -> void:
		var corners: PackedVector2Array = PackedVector2Array([Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector2.DOWN])
		dot.draw_polygon(corners, PackedColorArray([Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE]), corners, tex)
		dot.draw_texture_rect(tex, Rect2(0, 0, 1, 1), false))
	layer.add_child(dot)
	tree.root.add_child.call_deferred(layer)
	tree.create_timer(0.5).timeout.connect(layer.queue_free)


## A picture by path, or null when it is missing (callers then fall back to drawing in code).
static func texture(path: String) -> Texture2D:
	_asked_on[path] = _screen
	if _cache.has(path):
		return _cache[path]
	var tex: Texture2D = null
	if _ahead.has(path):
		tex = _ahead[path]
	elif ResourceLoader.exists(path):
		tex = load(path) as Texture2D
	_cache[path] = tex
	return tex


## Starts loading a coming screen's pictures in the background, so it doesn't stop everything to load
## them as it opens. Wait until load_ahead_ready(); a picture not listed still loads when it is asked for.
static func load_ahead(paths: Array[String]) -> void:
	for path: String in paths:
		if _cache.has(path) or _ahead.has(path) or _loading.has(path) or not ResourceLoader.exists(path):
			continue
		if not threads or ResourceLoader.load_threaded_request(path) == OK:
			_loading.append(path)


## Whether every picture asked for by load_ahead() is ready (or failed, and is left out). Call it once
## a frame until it is: without threads, each call loads the next few.
static func load_ahead_ready() -> bool:
	if not threads:
		_load_slice()
		return _loading.is_empty()
	for path: String in _loading.duplicate():
		var status: ResourceLoader.ThreadLoadStatus = ResourceLoader.load_threaded_get_status(path)
		if status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			continue
		_loading.erase(path)
		if status == ResourceLoader.THREAD_LOAD_LOADED:
			_ahead[path] = ResourceLoader.load_threaded_get(path) as Texture2D
	return _loading.is_empty()


## Without threads: loads the next waiting pictures, at least one, until the slice of time is used up.
static func _load_slice() -> void:
	var from: int = Time.get_ticks_msec()
	while not _loading.is_empty():
		var path: String = _loading.pop_front()
		if not _cache.has(path):  # a screen may have asked for it meanwhile
			_ahead[path] = load(path) as Texture2D
		if Time.get_ticks_msec() - from >= _LOAD_SLICE_MS:
			return


## The pictures the current screen has asked for, except the always-kept ones (for
## tools/list_screen_pictures.gd).
static func asked_for() -> Array[String]:
	var found: Array[String] = []
	for path: String in _asked_on:
		if _asked_on[path] == _screen and not _kept.has(path) and _cache.get(path) != null:
			found.append(path)
	found.sort()
	return found


## The animation frames painted for a picture: `<path>_f1.png` … `_f4.png`, where `path` is the
## picture's path without ".png". All four or none: an empty array means draw the single picture.
## (The frames share one canvas, lined up; see tools/cut_sprite_sheet.gd.)
static func frames(path: String) -> Array[Texture2D]:
	var found: Array[Texture2D] = []
	for i: int in FRAME_COUNT:
		var tex: Texture2D = texture("%s_f%d.png" % [path, i + 1])
		if tex == null:
			return [] as Array[Texture2D]
		found.append(tex)
	return found


## A frame of `frames` (wrapping round), or `still` when there are none.
static func frame_of(frames_list: Array[Texture2D], index: int, still: Texture2D) -> Texture2D:
	if frames_list.is_empty():
		return still
	return frames_list[posmod(index, frames_list.size())]


## The part of a picture's frames that any of them paints: one box for all, so trimming to it keeps
## them the same size and in place.
static func used_region_of(frames_list: Array[Texture2D]) -> Rect2:
	var box: Rect2 = Rect2()
	for tex: Texture2D in frames_list:
		box = used_region(tex) if box.size == Vector2.ZERO else box.merge(used_region(tex))
	return box


## A new screen is starting: from now on, pictures it asks for count as in use.
static func begin_screen() -> void:
	_screen += 1


## Lets go of the pictures the current screen has not asked for and nothing else holds (a node, a
## style), so memory doesn't keep growing from screen to screen. Call a moment after the screen
## started (so it has asked for what it draws). Returns how many were let go.
static func release_unused() -> int:
	_ahead.clear()
	var released: int = 0
	for path: String in _cache.keys():
		var tex: Texture2D = _cache[path]
		if _kept.has(path) or int(_asked_on.get(path, -1)) >= _screen:
			continue
		if tex != null and tex.get_reference_count() > _cache_refs(tex) + 1:  # +1: `tex` here
			continue  # still on screen somewhere
		if tex != null:
			_used.erase(tex)
			_panels.erase(tex)
		_cache.erase(path)
		_asked_on.erase(path)
		released += 1
	return released


## How many references to `tex` the caches here hold.
static func _cache_refs(tex: Texture2D) -> int:
	var refs: int = 1  # _cache
	if _used.has(tex):
		refs += 1  # a dictionary key
	if _panels.has(tex):
		refs += 2  # a dictionary key and the style's texture
	return refs


## An Adventure-path picture by asset id, e.g. "D-50_daisy".
## A full-screen background for an area of this shape: on a screen wider than tall, the wide
## version if there is one (".../F-01_evening_park.png" → ".../F-01w_evening_park_wide.png"),
## otherwise the tall picture.
static func background(path: String, area: Vector2) -> Texture2D:
	if area.x > area.y:
		var wide: Texture2D = texture(wide_path(path))
		if wide != null:
			return wide
	return texture(path)


static func wide_path(path: String) -> String:
	var file: String = path.get_file()
	return path.get_base_dir().path_join(file.substr(0, 4) + "w" + file.substr(4).get_basename() + "_wide.png")


static func path_art(id: String) -> Texture2D:
	return texture(PATH_DIR + id + ".png")


## A Space Focus picture by asset id, e.g. "E-03_star_blue".
static func space_art(id: String) -> Texture2D:
	return texture(SPACE_DIR + id + ".png")


## A Stop & Go picture by asset id, e.g. "F-10_green_happy".
static func stopgo_art(id: String) -> Texture2D:
	return texture(STOPGO_DIR + id + ".png")


## An Animal Sorting picture by asset id, e.g. "G-C-cat" or "G-K-red-star".
static func sorting_art(id: String) -> Texture2D:
	return texture(SORTING_DIR + id + ".png")


## A Backwards Memory tile picture by asset id, e.g. "H-01_red_circle_lit".
static func memory_art(id: String) -> Texture2D:
	return texture(MEMORY_DIR + id + ".png")


## A shared interface picture by asset id, e.g. "I-04_yes".
static func ui_art(id: String) -> Texture2D:
	return texture(UI_DIR + id + ".png")


## Draws `tex` over the whole of `area` keeping its shape (cut evenly at the sides or top and
## bottom), like a full-screen background. Returns false (draws nothing) without the picture.
## `tint` passes through; with a living material (`make_living`) it carries its switches instead.
static func draw_cover(canvas: CanvasItem, tex: Texture2D, area: Vector2, tint: Color = Color.WHITE) -> bool:
	if tex == null:
		return false
	var tex_size: Vector2 = tex.get_size()
	var cover: float = maxf(area.x / tex_size.x, area.y / tex_size.y)
	var drawn: Vector2 = tex_size * cover
	canvas.draw_texture_rect(tex, Rect2((area - drawn) / 2.0, drawn), false, tint)
	return true


## Gives a painted game background the Adventure pages' gentle life (living_page.gdshader): leaves
## sway, water flows and glints, cloud shadows drift, white things glitter. All of it runs on the
## graphics card, so the background never needs redrawing. Draw it with `living_tint`.
## Water only flows below `water_from_y` (0..1 of the picture), so a pale blue sky stays sky.
static func make_living(canvas: CanvasItem, water_from_y: float = 0.0) -> void:
	var shader: Shader = load(_LIVING_SHADER) as Shader
	if shader == null:
		return
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = shader
	mat.set_shader_parameter("page_seed", randf() * 10.0)
	# Behind a game, glitter is only a faint hint: many sparkles would read as specks on the sky.
	mat.set_shader_parameter("glitter_scale", 0.35)
	mat.set_shader_parameter("water_from_y", water_from_y)
	mat.set_shader_parameter("shade_sky", 0.0)  # no cloud shadows drifting over the open sky
	canvas.material = mat


## The switches the living shader reads from the drawing colour: cloud shadows on or off, and how
## much white things glitter (snow 1.0; most places 0.4; exactly 0.8 means candy land).
## Water that is ice (snow) stays still.
static func living_tint(clouds: bool = true, glitter: float = 0.4, water_flows: bool = true) -> Color:
	return Color(1.0 if water_flows else 0.0, 1.0 if clouds else 0.0, glitter, 1.0)


## Draws `tex` as large as fits in a square of `box` around `center`, keeping its shape.
static func draw_fit(canvas: CanvasItem, tex: Texture2D, center: Vector2, box: float, tint: Color = Color.WHITE) -> void:
	if tex == null:
		return
	var tex_size: Vector2 = tex.get_size()
	var fit: float = box / maxf(tex_size.x, tex_size.y)
	var drawn: Vector2 = tex_size * fit
	canvas.draw_texture_rect(tex, Rect2(center - drawn * 0.5, drawn), false, tint)


## Draws the flat "?" of an empty place (the calm storybook look) in the middle of `box`: `color` is
## the area's. Drawn twice a hair apart, so it reads bold.
static func draw_question(canvas: Control, box: Rect2, color: Color) -> void:
	var font: Font = canvas.get_theme_default_font()
	var font_size: int = int(minf(box.size.y * 0.7, box.size.x * 0.9))
	var glyph: Vector2 = font.get_string_size("?", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	var at: Vector2 = box.get_center() + Vector2(-glyph.x / 2.0, font.get_ascent(font_size) - glyph.y / 2.0)
	for nudge: float in [0.0, maxf(1.0, font_size * 0.04)]:
		canvas.draw_string(font, at + Vector2(nudge, 0), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)


## Draws `tex` `width` wide with the point `anchor` (0..1 of the picture's size) on `at`.
static func draw_anchored(canvas: CanvasItem, tex: Texture2D, at: Vector2, anchor: Vector2, width: float,
		tint: Color = Color.WHITE) -> void:
	if tex == null:
		return
	var tex_size: Vector2 = tex.get_size()
	var drawn: Vector2 = Vector2(width, width * tex_size.y / tex_size.x)
	canvas.draw_texture_rect(tex, Rect2(at - anchor * drawn, drawn), false, tint)


## Draws a painted card or panel `tex` filling `rect` without squashing it: its corners and border
## keep their shape (`margin`: share of the picture's shorter side) and only the middle stretches.
## The picture's transparent margin is left out. Returns false (draws nothing) without the picture.
static func draw_panel(canvas: CanvasItem, tex: Texture2D, rect: Rect2, margin: float = 0.22) -> bool:
	if tex == null:
		return false
	if not _panels.has(tex):
		var box: StyleBoxTexture = StyleBoxTexture.new()
		box.texture = tex
		var used: Rect2 = used_region(tex)
		box.region_rect = used
		var edge: float = minf(used.size.x, used.size.y) * margin
		box.set_texture_margin_all(edge)
		_panels[tex] = box
	var panel: StyleBoxTexture = _panels[tex]
	# Scaled as a whole so the border is as thick, relative to the card, as in the picture.
	var k: float = minf(rect.size.x, rect.size.y) / minf(panel.region_rect.size.x, panel.region_rect.size.y)
	canvas.draw_set_transform(rect.position, 0.0, Vector2(k, k))
	canvas.draw_style_box(panel, Rect2(Vector2.ZERO, rect.size / k))
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)
	return true


## The painted part of `tex` (without its transparent margin and faint soft edges), in the
## picture's pixels. Found once per picture on a small copy (about 160 px across, so a big
## picture costs no more than a small one), then widened by one step of the copy so the painted
## part is never cut.
static func used_region(tex: Texture2D) -> Rect2:
	if not _used.has(tex):
		_used[tex] = _find_used_region(tex)
	return _used[tex]


static func _find_used_region(tex: Texture2D) -> Rect2:
	var whole: Rect2 = Rect2(Vector2.ZERO, tex.get_size())
	var source: Image = tex.get_image()
	if source == null:
		return whole
	# A copy: the texture may hand out a shared image, which other code still reads at full size.
	var image: Image = source.duplicate() as Image
	if image.is_compressed():
		image.decompress()
	var full_w: int = image.get_width()
	var full_h: int = image.get_height()
	var step: int = maxi(1, ceili(float(maxi(full_w, full_h)) / _SCAN_SIDE))
	var w: int = maxi(1, full_w / step)
	var h: int = maxi(1, full_h / step)
	image.resize(w, h, Image.INTERPOLATE_NEAREST)
	var low: Vector2i = Vector2i(w, h)
	var high: Vector2i = Vector2i(-1, -1)
	for y: int in h:
		for x: int in w:
			if image.get_pixel(x, y).a > 0.5:
				low = Vector2i(mini(low.x, x), mini(low.y, y))
				high = Vector2i(maxi(high.x, x), maxi(high.y, y))
	if high.x < 0:
		return whole
	# Back to the picture's own pixels (it may be smaller than the file: size-capped on import).
	var k: Vector2 = tex.get_size() / Vector2(full_w, full_h) * float(step)
	var top_left: Vector2 = (Vector2(low) - Vector2.ONE) * k
	var bottom_right: Vector2 = (Vector2(high) + Vector2(2, 2)) * k
	return Rect2(top_left, bottom_right - top_left).intersection(whole)


## A panel (the games' "You did it!" box) on the painted cream card (I-10), with dark text on it.
static func dress_summary_panel(panel: PanelContainer) -> void:
	var tex: Texture2D = ui_art("I-10_summary_panel")
	if panel == null or tex == null:
		return
	var box: StyleBoxTexture = StyleBoxTexture.new()
	box.texture = tex
	box.region_rect = used_region(tex)
	box.set_texture_margin_all(minf(box.region_rect.size.x, box.region_rect.size.y) * 0.12)
	box.set_content_margin_all(44.0)
	panel.add_theme_stylebox_override("panel", box)
	for child: Node in panel.find_children("*", "Label", true, false):
		(child as Label).add_theme_color_override("font_color", Color(0.3, 0.2, 0.14))
