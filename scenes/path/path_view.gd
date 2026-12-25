class_name PathView
extends Control
## Draws the child's Adventure path: painted pages going up through the lands (meadow, forest, beach…),
## one stop per game on their stone pads. Finished stops have a green tick, the current stop's pad
## glows, the next few show their game dimmed, and the path fades into mist further on. A treasure
## sits beside every 5th stop. The first stop is at the bottom.
## Uses the painted art in assets/art/path/ (docs/art/art-asset-list.md group D).
## Used in PathMap (inside a ScrollContainer). The parent area's small picture of it is SmallPath.

## Emitted when the child taps the current stop.
signal current_stop_pressed

## A mouse drag glides on after letting go, slowing down by this much each second.
const _GLIDE_SLOWDOWN: float = 5.0
const _TAP_SLOP: float = 24.0

## The pads are seen from above at an angle: height / width.
const _PAD_SQUASH: float = 0.72
## Parts of a page that fade: the top page's top and, when narrower than the map, the sides.
const _PAGE_FADE_TOP: float = 0.06
const _PAGE_FADE_SIDE: float = 0.08
## The warm glow around the current stop's pad.
const _GLOW: Color = Color(1.0, 0.84, 0.35)

## The child's path (games at each stop, skipped stops); null until setup().
var _path: Adventure = null
var _seed: int = 0
## Where everything goes (pages, stops, trail); remade when the path or the width changes.
## Null until setup().
var _layout: PathLayout = null
var _time: float = 0.0
var _press_at: Vector2 = Vector2.INF
## Mouse dragging the map (touch screens drag through the ScrollContainer itself).
var _dragging: bool = false
var _drag_rest: float = 0.0
var _glide: float = 0.0
## The pages are drawn once on this layer (behind everything else) with the living_page shader,
## which moves their water and leaves.
var _page_layer: Control
## Under the pages, on a screen wider than a page: each page's soft, still copy (SoftArt) stretched
## across the whole width, so the page fades into its own land instead of a bare edge.
var _side_layer: Control
## The pages the sides are drawn for (on screen, and one more each way); redrawn when it changes.
var _side_pages: Vector2i = Vector2i(-1, -1)
## How far a side strip's top fades in over the strip above it (a part of the strip's height).
const _SIDE_FADE: float = 0.12
## Every stop's place (_layout.stop_point), kept while the layout stays.
var _stops: PackedVector2Array = PackedVector2Array()
## Stops this far off the screen are still drawn: what stands and flies beside them reaches further
## than the stop itself.
const _STOP_REACH: float = 320.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS
	clip_contents = true
	_side_layer = Control.new()
	_side_layer.name = "SoftSides"
	_side_layer.show_behind_parent = true
	_side_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_side_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_side_layer.hide()
	_side_layer.draw.connect(_draw_sides)
	add_child(_side_layer, false, Node.INTERNAL_MODE_FRONT)
	_page_layer = Control.new()
	_page_layer.name = "Pages"
	_page_layer.show_behind_parent = true
	_page_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_page_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	var living: ShaderMaterial = ShaderMaterial.new()
	living.shader = preload("res://scenes/path/living_page.gdshader")
	_page_layer.material = living
	_page_layer.draw.connect(_draw_pages)
	add_child(_page_layer, false, Node.INTERNAL_MODE_FRONT)
	# The pages' shader moves what it reads a little, so at an edge it can read just past the picture.
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED


func _ready() -> void:
	resized.connect(_rebuild)


## Shows a child's path (GameState.adventure_view). Call again with a new
## Adventure after the child moves on.
func setup(path: Adventure) -> void:
	_path = path
	_seed = path.path_seed
	_rebuild()


func current_step() -> int:
	return _layout.current


## Where the path's pages, stops and trail are (in this control's coordinates); null until setup().
func layout() -> PathLayout:
	return _layout


## The layer the painted pages are drawn on (with the living_page shader).
func page_layer() -> Control:
	return _page_layer


func _rebuild() -> void:
	if _path == null:
		return  # nothing to show yet
	_layout = PathLayout.new(_path.current(), size.x if size.x > 1.0 else 720.0)
	_stops.clear()
	for step: int in _layout.last + 1:
		_stops.append(_layout.stop_point(step))
	custom_minimum_size.y = _layout.content_height()
	_side_layer.visible = _layout.page_left > 1.0
	_side_layer.queue_redraw()
	_page_layer.queue_redraw()
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	if not _dragging and absf(_glide) > 10.0:
		_scroll_by(_glide * delta)
		_glide *= exp(-_GLIDE_SLOWDOWN * delta)
	if is_visible_in_tree():
		queue_redraw()
		if _side_layer.visible and side_pages() != _side_pages:
			_side_layer.queue_redraw()


# --- Input ---------------------------------------------------------------------------------------

func _gui_input(event: InputEvent) -> void:
	if _path == null:
		return
	var motion: InputEventMouseMotion = event as InputEventMouseMotion
	if motion != null:
		_drag(motion)
		return
	var button: InputEventMouseButton = event as InputEventMouseButton
	if button == null or button.button_index != MOUSE_BUTTON_LEFT:
		return
	# A tap, not the end of a drag to scroll: press and release close together, on the stop.
	if button.pressed:
		_press_at = button.position
		_glide = 0.0
	elif _dragging:
		_dragging = false
		mouse_default_cursor_shape = Control.CURSOR_ARROW
		accept_event()
	elif _press_at.distance_to(button.position) < _TAP_SLOP \
			and button.position.distance_to(_layout.stop_point(_layout.current)) < _layout.stop_radius(_layout.current) * 1.4:
		current_stop_pressed.emit()
	if not button.pressed:
		_press_at = Vector2.INF


## Dragging with the mouse (button held) moves the map, so the road ahead can be looked at.
## Touch screens are left to the ScrollContainer, which drags them itself.
func _drag(motion: InputEventMouseMotion) -> void:
	if DisplayServer.is_touchscreen_available() or _press_at == Vector2.INF \
			or (motion.button_mask & MOUSE_BUTTON_MASK_LEFT) == 0:
		return
	if not _dragging:
		if motion.position.distance_to(_press_at) < _TAP_SLOP:
			return
		_dragging = true
		mouse_default_cursor_shape = Control.CURSOR_DRAG
	_scroll_by(-motion.relative.y)
	_glide = -motion.velocity.y
	accept_event()


## Scrolls the map (in the ScrollContainer around it) by `amount` pixels, keeping the fractions.
func _scroll_by(amount: float) -> void:
	var scroll: ScrollContainer = get_parent() as ScrollContainer
	if scroll == null:
		_glide = 0.0
		return
	_drag_rest += amount
	var whole: int = int(_drag_rest)
	_drag_rest -= whole
	var before: int = scroll.scroll_vertical
	scroll.scroll_vertical = before + whole
	if whole != 0 and scroll.scroll_vertical == before:
		_glide = 0.0  # at the top or bottom end


# --- Drawing -------------------------------------------------------------------------------------

func _draw() -> void:
	if _path == null:
		return  # not set up yet
	# Only what is near the screen: the path is many screens long, and drawing all of it in every
	# frame is too much for a browser.
	var shown: Rect2 = shown_area()
	PageLife.draw(self, _layout, _seed, _time, shown)
	var near: Vector2i = stops_near(shown)
	if near.y >= near.x:
		PathPieces.draw_beside_trail(self, _path, near.x, _stops.slice(near.x, near.y + 1), _layout.width, 1.0, _time)
	for step: int in range(near.y, near.x - 1, -1):
		_draw_stop(step, _stops[step])
	PathPieces.draw_mist(self, _stops[-1], _layout.width, 1.0)


## The part of the map on the screen now (in this control's coordinates).
func shown_area() -> Rect2:
	return get_global_transform().affine_inverse() * get_viewport_rect()


## The first and last stop on or near the part `shown` (last < first when there is none).
func stops_near(shown: Rect2) -> Vector2i:
	var first: int = _stops.size()
	var last: int = -1
	for step: int in _stops.size():
		var y: float = _stops[step].y
		if y > shown.position.y - _STOP_REACH and y < shown.end.y + _STOP_REACH:
			first = mini(first, step)
			last = step
	return Vector2i(first, last)


## A stop on a painted pad: the pad is already there, so only its state and game go on top.
func _draw_stop(step: int, point: Vector2) -> void:
	var radius: float = _layout.stop_radius(step)
	var icon: String = str(GameCatalog.find(_path.game_at(step))["icon"])
	match _path.stop_state(step):
		Adventure.StopState.SKIPPED:
			PathPieces.draw_icon(self, icon, point, radius * 1.1, 0.5)
		Adventure.StopState.PLAYED:
			PathPieces.draw_icon(self, icon, point, radius * 1.25)
			PathPieces.draw_art(self, "D-23_badge_done", point + Vector2(radius * 0.8, -radius * 0.5), radius * 0.8)
		Adventure.StopState.CURRENT:
			# A soft warm glow around the pad; the child's picture stands on it (PathMap).
			var pulse: float = 0.5 + 0.5 * sin(_time * 3.0)
			_draw_pad_fill(point, radius * 1.5, Color(_GLOW, 0.18 + 0.12 * pulse))
			_draw_pad_fill(point, radius * 1.32, Color(_GLOW, 0.22 + 0.12 * pulse))
		Adventure.StopState.COMING_UP:
			PathPieces.draw_icon(self, icon, point, radius * 1.1, 0.55)
		Adventure.StopState.LOCKED:
			pass


## A flat disc lying on a pad (squashed like the pads, seen at an angle).
func _draw_pad_fill(center: Vector2, radius: float, color: Color) -> void:
	draw_set_transform(center, 0.0, Vector2(1.0, _PAD_SQUASH))
	draw_circle(Vector2.ZERO, radius, color)
	draw_set_transform_matrix(Transform2D.IDENTITY)


## The soft, still copy (SoftArt) of the first painted page of a page's land, for the sides: one
## per land (only its colours show at the sides), so even a long path makes few; null without it.
func side_texture(page: int) -> Texture2D:
	if _layout == null:
		return null
	var land: String = str(_layout.page_entry(page).get("land", ""))
	for entry: Dictionary in PathLayout.PAGES:
		if str(entry.get("land", "")) == land:
			var tex: Texture2D = Art.path_art(str(entry["id"]))
			if tex != null:
				return SoftArt.background(tex.resource_path, _layout.page_size)
	return null


## The pages on screen, and one more each way (first, last); the soft sides are made only for these.
func side_pages() -> Vector2i:
	if _layout == null:
		return Vector2i(-1, -1)
	var shown: Rect2 = shown_area()
	var low: int = _layout.pages
	var high: int = -1
	for page: int in _layout.pages:
		if _layout.page_rect(page).intersects(shown):
			low = mini(low, page)
			high = maxi(high, page)
	if high < 0:
		return Vector2i(0, 0)
	return Vector2i(maxi(0, low - 1), mini(_layout.pages - 1, high + 1))


## Where page `page`'s soft sides go: the whole width, from the page's bottom up to the page above
## it, so the join between two pages has sides too.
func side_rect(page: int) -> Rect2:
	var rect: Rect2 = _layout.page_rect(page)
	var top: float = rect.position.y
	if page + 1 < _layout.pages:
		top = minf(top, _layout.page_rect(page + 1).end.y)
	return Rect2(0.0, top, size.x, rect.end.y - top)


## Every page's side strip (side_rect).
func side_rects() -> Array[Rect2]:
	var out: Array[Rect2] = []
	for page: int in _layout.pages:
		out.append(side_rect(page))
	return out


## The soft sides: the soft copy across the whole width behind each page near the screen (mirrored as
## the page is), and the first page's again, upside down, below it (as _draw_pages does).
func _draw_sides() -> void:
	if not _side_layer.visible:
		return
	_side_pages = side_pages()
	var first: Rect2 = _layout.page_rect(0)
	var below: Texture2D = side_texture(0) if _side_pages.x == 0 else null
	if below != null:
		# Upside down: the picture's region read bottom to top.
		var whole: Vector2 = below.get_size()
		_side_layer.draw_texture_rect_region(below, Rect2(0.0, first.end.y, size.x, first.size.y),
			Rect2(0.0, whole.y, whole.x, -whole.y))
	# From the top down, so each lower strip's soft top lies over the strip above it. Every other
	# strip is upside down, so two strips of one land meet along the same edge of the picture.
	for page: int in range(_side_pages.y, _side_pages.x - 1, -1):
		var soft: Texture2D = side_texture(page)
		if soft != null:
			_draw_side_strip(soft, side_rect(page), page % 2 == 1)


## One side strip: `tex` across `rect` (upside down if `flip`), its top fading in over the strip above.
func _draw_side_strip(tex: Texture2D, rect: Rect2, flip: bool) -> void:
	var fade: float = rect.size.y * _SIDE_FADE
	# The fade lies wholly over the strip above: from the strip's top on, it is fully there.
	var ys: Array[float] = [rect.position.y - fade, rect.position.y, rect.end.y]
	var vs: Array[float] = [0.0, fade / (rect.size.y + fade), 1.0]
	for band: int in 2:
		var points: PackedVector2Array = PackedVector2Array([Vector2(0, ys[band]), Vector2(size.x, ys[band]),
			Vector2(size.x, ys[band + 1]), Vector2(0, ys[band + 1])])
		var uvs: PackedVector2Array = PackedVector2Array()
		for k: int in 4:
			var v: float = vs[band] if k < 2 else vs[band + 1]
			uvs.append(Vector2(1.0 if k == 1 or k == 2 else 0.0, 1.0 - v if flip else v))
		var alpha_top: float = 0.0 if band == 0 else 1.0
		var colors: PackedColorArray = PackedColorArray([Color(1, 1, 1, alpha_top), Color(1, 1, 1, alpha_top),
			Color.WHITE, Color.WHITE])
		_side_layer.draw_polygon(points, colors, uvs, tex)


## The painted pages (on the page layer, redrawn only when the layout changes: the shader
## moves them). Below the first page (the room kept for Go!) its bottom shows again, mirrored, so the land goes on.
func _draw_pages() -> void:
	if _layout == null:
		return
	var layer: Control = _page_layer
	var sides: bool = _layout.page_left > 1.0
	var first: Rect2 = _layout.page_rect(0)
	var first_tex: Texture2D = Art.path_art(_layout.page_art(0))
	layer.draw_set_transform(Vector2(0, first.end.y), 0.0, Vector2(1, -1))
	_draw_faded(first_tex, Rect2(Vector2(first.position.x, -first.size.y), first.size), 0.0, 0.0, sides, false,
		_layout.page_entry(0))
	layer.draw_set_transform_matrix(Transform2D.IDENTITY)
	for page: int in _layout.pages:
		var rect: Rect2 = _layout.page_rect(page)
		_draw_faded(Art.path_art(_layout.page_art(page)), rect,
			_PAGE_FADE_TOP if page == _layout.pages - 1 else 0.0, 0.0, sides, _layout.page_mirrored(page), _layout.page_entry(page))
	# The joins: painted with the lower page as it is and the upper one turned to match, so a join
	# is mirrored with its lower page.
	for page: int in _layout.pages - 1:
		var lower: Rect2 = _layout.page_rect(page)
		var top: float = _layout.page_rect(page + 1).end.y - PathLayout.SEAM_BLEND * _layout.page_size.y
		var bottom: float = lower.position.y + PathLayout.SEAM_BLEND * _layout.page_size.y
		var part: float = (bottom - top) / _layout.page_size.y
		var fade: float = PathLayout.SEAM_BLEND / part
		var from: float = 1.0 - PathLayout.SEAM_KEEP - PathLayout.SEAM_BLEND - PathLayout.SEAM_GAP
		_draw_faded(Art.path_art(_layout.seam_art(page)), Rect2(lower.position.x, top, lower.size.x, bottom - top),
			fade, fade, sides, _layout.page_mirrored(page), _layout.page_entry(page), Vector2(from, from + part))


## Draws `tex` in `rect` (mirrored left to right if `mirror`), fading out over the given parts of
## its height at its top and bottom, and at its left and right edges if `fade_sides`.
func _draw_faded(tex: Texture2D, rect: Rect2, fade_top: float, fade_bottom: float, fade_sides: bool,
		mirror: bool, entry: Dictionary, rows: Vector2 = Vector2(0.0, 1.0)) -> void:
	# The living_page shader reads switches from the vertex colour (red: the water flows; green:
	# cloud shadows drift over it, not in space; blue: how much white things glitter, 0.8 exactly
	# for candy land, where chocolate flows and cotton-candy trees sway).
	var flows: float = 0.0 if entry.get("still_water", false) else 1.0
	var land: String = str(entry.get("land", ""))
	var clouds: float = 0.0 if land == "Space" else 1.0
	var glitter: float = 1.0 if land == "Snow" else (0.8 if land == "Candy" else 0.4)
	var xs: Array[float] = [0.0, 1.0]
	if fade_sides:
		xs = [0.0, _PAGE_FADE_SIDE, 1.0 - _PAGE_FADE_SIDE, 1.0]
	var ys: Array[float] = [0.0]
	if fade_top > 0.0:
		ys.append(fade_top)
	if fade_bottom > 0.0:
		ys.append(1.0 - fade_bottom)
	ys.append(1.0)
	for row: int in ys.size() - 1:
		for col: int in xs.size() - 1:
			var corners: Array[Vector2] = [Vector2(xs[col], ys[row]), Vector2(xs[col + 1], ys[row]),
				Vector2(xs[col + 1], ys[row + 1]), Vector2(xs[col], ys[row + 1])]
			var points: PackedVector2Array = PackedVector2Array()
			var colors: PackedColorArray = PackedColorArray()
			var uvs: PackedVector2Array = PackedVector2Array()
			for corner: Vector2 in corners:
				points.append(rect.position + corner * rect.size)
				var v: float = lerpf(rows.x, rows.y, corner.y)
				uvs.append(Vector2(1.0 - corner.x if mirror else corner.x, v))
				var edge: bool = (fade_top > 0.0 and corner.y == 0.0) or (fade_bottom > 0.0 and corner.y == 1.0) \
						or (fade_sides and (corner.x == 0.0 or corner.x == 1.0))
				colors.append(Color(flows, clouds, glitter, 0.0 if edge else 1.0))
			_page_layer.draw_polygon(points, colors, uvs, tex)