class_name PathView
extends Control
## Draws the Adventure path: a winding trail going up through lands (meadow, forest, beach,
## snow, space), one stop per game. Finished stops are gold, the current stop is big, in its game's
## colour and gently pulsing, the next few show their game dimmed, and the trail fades into mist
## further on. A treasure sits beside every 5th stop. The first stop is at the bottom.
## Uses the painted art in assets/art/path/ (docs/art/art-asset-list.md group D).
## Used full size in PathMap (inside a ScrollContainer) and small, read-only, in the parent area.

## Emitted when the child taps the current stop.
signal current_stop_pressed

## A mouse drag glides on after letting go, slowing down by this much each second.
const _GLIDE_SLOWDOWN: float = 5.0
const _GOLD: Color = Color(1.0, 0.8, 0.25)
const _STONE: Color = Color(0.86, 0.84, 0.8)
const _TAP_SLOP: float = 24.0

## The pads are seen from above at an angle: height / width.
const _PAD_SQUASH: float = 0.72
## Parts of a page that fade: the top page's top and, when narrower than the map, the sides.
const _PAGE_FADE_TOP: float = 0.06
const _PAGE_FADE_SIDE: float = 0.08
## The warm glow around the current stop's pad.
const _GLOW: Color = Color(1.0, 0.84, 0.35)

## Small, read-only version (parent area): fewer stops, smaller drawing.
var compact: bool = false

## The child's path (games at each stop, skipped stops); null until setup().
var _path: Adventure = null
var _seed: int = 0
## Where everything goes (pages, stops, trail); remade when the path or the width changes.
## Before setup() it is an empty one that loads no pictures.
var _layout: PathLayout = PathLayout.new(0, true, 720.0, _no_art)
var _time: float = 0.0
var _press_at: Vector2 = Vector2.INF
## Mouse dragging the map (touch screens drag through the ScrollContainer itself).
var _dragging: bool = false
var _drag_rest: float = 0.0
var _glide: float = 0.0
var _textures: Dictionary[String, Texture2D] = {}
## The pages are drawn once on this layer (behind everything else) with the living_page shader,
## which moves their water and leaves.
var _page_layer: Control


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS
	clip_contents = true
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
	# The trail strip picture repeats along the trail.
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


## Where the path's pages, stops and trail are (in this control's coordinates).
func layout() -> PathLayout:
	return _layout


static func _no_art(_id: String) -> Vector2:
	return Vector2.ZERO


## The layer the painted pages are drawn on (with the living_page shader).
func page_layer() -> Control:
	return _page_layer


func _rebuild() -> void:
	var width: float = size.x if size.x > 1.0 else 720.0
	if _path == null:
		_layout = PathLayout.new(0, true, width, _no_art)  # nothing to show yet: load no pictures
	else:
		_layout = PathLayout.new(_path.current(), compact, width)
	custom_minimum_size.y = _layout.content_height()
	_page_layer.queue_redraw()
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	if not _dragging and absf(_glide) > 10.0:
		_scroll_by(_glide * delta)
		_glide *= exp(-_GLIDE_SLOWDOWN * delta)
	if is_visible_in_tree():
		queue_redraw()


# --- Input ---------------------------------------------------------------------------------------

func _gui_input(event: InputEvent) -> void:
	if compact:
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
# Painted art (Art.path_art) where it exists; each piece falls back to simple shapes without it.

func _draw() -> void:
	if _path == null:
		return  # not set up yet
	if _layout.pages == 0:
		_draw_ground()
	_draw_decorations()
	if _layout.pages == 0:
		_draw_trail()
	_draw_page_life()
	_draw_extras()
	_draw_land_signs()
	for step: int in range(_layout.first, _layout.last + 1):
		if PathPlanner.is_treasure(step):
			_draw_treasure(step)
	if _layout.first == 0:
		_draw_art_or_code("D-24_start_flag", "1f3c1", _layout.stop_point(0) + Vector2(0, 120.0 * _layout.scale), 100.0 * _layout.scale)
	for step: int in range(_layout.last, _layout.first - 1, -1):
		_draw_stop(step)
	_draw_mist()


## The (fractional) stop at a height of this control.
func _step_at_y(y: float) -> float:
	var step: int = _layout.first
	while step > -100 and y > _layout.stop_y(step):
		step -= 1
	while step < _layout.last + 100 and y < _layout.stop_y(step + 1):
		step += 1
	var low: float = _layout.stop_y(step)
	var high: float = _layout.stop_y(step + 1)
	return step + (low - y) / maxf(low - high, 0.001)


## The height of a (fractional) stop.
func _y_at_step(stepf: float) -> float:
	var step: int = floori(stepf)
	return lerpf(_layout.stop_y(step), _layout.stop_y(step + 1), stepf - step)


## Lands change half-way between the last stop of one and the first stop of the next.
func _land_of_step(stepf: float) -> int:
	return maxi(0, floori((stepf + 0.5) / PathPlanner.LAND_LENGTH))


func _land(land_number: int) -> Dictionary:
	return PathPlanner.LANDS[land_number % PathPlanner.LANDS.size()]


## Height of the border below land `land_number` (land 0 has none: it starts below the bottom).
func _land_border_y(land_number: int) -> float:
	return _y_at_step(land_number * PathPlanner.LAND_LENGTH - 0.5)


func _draw_ground() -> void:
	var height: float = _layout.content_height()
	var bottom_land: int = _land_of_step(_step_at_y(height))
	var top_land: int = _land_of_step(_step_at_y(0.0))
	if Art.path_art(str(_land(bottom_land)["ground"])) == null:
		_draw_ground_colours()
		return
	# Each land's ground repeats upwards from its lower border; the next land is drawn over any
	# overhang, then a transition strip hides the border between the two.
	for land_number: int in range(bottom_land, top_land + 1):
		var tex: Texture2D = Art.path_art(str(_land(land_number)["ground"]))
		var low: float = height if land_number == bottom_land else _land_border_y(land_number)
		var high: float = 0.0 if land_number == top_land else _land_border_y(land_number + 1)
		_draw_tiles(tex, low, high)
	for land_number: int in range(bottom_land + 1, top_land + 1):
		var strip: Texture2D = Art.path_art(str(_land(land_number - 1)["transition"]))
		if strip != null:
			_draw_transition(strip, _land_border_y(land_number))


## Part of the transition strip, at its top and at its bottom, that fades into the land around it.
const _TRANSITION_FADE: float = 0.25


## The strip that blends one land into the next, centred on the border at `border_y`. Its top and
## bottom fade out so it has no hard edge against the lands' own ground.
func _draw_transition(strip: Texture2D, border_y: float) -> void:
	var height: float = _layout.width * strip.get_size().y / strip.get_size().x
	var top: float = border_y - height * 0.5
	# Rows of the strip (0..1, top to bottom) and how opaque each is.
	var rows: Array[float] = [0.0, _TRANSITION_FADE, 1.0 - _TRANSITION_FADE, 1.0]
	var alphas: Array[float] = [0.0, 1.0, 1.0, 0.0]
	for i: int in 3:
		var y0: float = top + rows[i] * height
		var y1: float = top + rows[i + 1] * height
		var c0: Color = Color(1, 1, 1, alphas[i])
		var c1: Color = Color(1, 1, 1, alphas[i + 1])
		draw_polygon(
			PackedVector2Array([Vector2(0, y0), Vector2(_layout.width, y0), Vector2(_layout.width, y1), Vector2(0, y1)]),
			PackedColorArray([c0, c0, c1, c1]),
			PackedVector2Array([Vector2(0, rows[i]), Vector2(1, rows[i]), Vector2(1, rows[i + 1]), Vector2(0, rows[i + 1])]),
			strip)


## Repeats `tex` (full width) from `low` up to `high`. Every other copy is mirrored top to bottom,
## so copies always meet along matching edges, even if the picture doesn't tile perfectly.
func _draw_tiles(tex: Texture2D, low: float, high: float) -> void:
	if tex == null:
		return
	var tile: Vector2 = Vector2(_layout.width, _layout.width * tex.get_size().y / tex.get_size().x)
	var y: float = low
	var mirrored: bool = false
	while y > high:
		if mirrored:
			# Upside down: flip the drawing around the copy's bottom edge.
			draw_set_transform(Vector2(0, y), 0.0, Vector2(1, -1))
			draw_texture_rect(tex, Rect2(Vector2.ZERO, tile), false)
			draw_set_transform(Vector2.ZERO)
		else:
			draw_texture_rect(tex, Rect2(Vector2(0, y - tile.y), tile), false)
		mirrored = not mirrored
		y -= tile.y


## Ground colour at a (fractional) stop: each land goes from its "low" to its "high" colour and
## blends into the next land around its last stop. Used only without ground pictures.
func _ground_at(stepf: float) -> Color:
	var land_length: float = float(PathPlanner.LAND_LENGTH)
	var land: int = maxi(0, floori(stepf / land_length))
	var t: float = clampf(stepf / land_length - land, 0.0, 1.0)
	var here: Dictionary = _land(land)
	var color: Color = (here["low"] as Color).lerp(here["high"], t)
	if t > 0.85:
		var next: Dictionary = _land(land + 1)
		color = color.lerp(next["low"], (t - 0.85) / 0.15)
	return color


func _draw_ground_colours() -> void:
	var height: float = _layout.content_height()
	var strip: float = _layout.spacing / 4.0
	var y: float = height
	while y > -strip:
		var top: float = y - strip
		var c_bottom: Color = _ground_at(_step_at_y(y))
		var c_top: Color = _ground_at(_step_at_y(top))
		draw_polygon(
			PackedVector2Array([Vector2(0, top), Vector2(_layout.width, top), Vector2(_layout.width, y), Vector2(0, y)]),
			PackedColorArray([c_top, c_top, c_bottom, c_bottom]))
		y = top


## Two or three pictures beside the trail per stop, always in the same places for the same child.
func _draw_decorations() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	for step: int in range(_layout.first - 1, _layout.last + 2):
		if step < _layout.pages * PathLayout.PAGE_STOPS:
			continue  # the painted pages have their own scenery
		var land: Dictionary = PathPlanner.land_at(maxi(0, step))
		var decor: Array = land["decor"]
		rng.seed = hash([_seed, step, "decor"])
		var trail_x: float = PathPlanner.trail_x(step, _layout.width)
		var base_y: float = _layout.stop_point(step).y
		for i: int in 3:
			# The painted pictures leave a margin around the subject, so their box is a bit bigger.
			var pic_size: float = rng.randf_range(80.0, 124.0) * _layout.scale
			var y: float = base_y + rng.randf_range(-0.5, 0.5) * _layout.spacing
			var left: bool = rng.randf() < 0.5
			var low: float = pic_size * 0.45
			var high: float = trail_x - 110.0 * _layout.scale - pic_size * 0.4
			if not left:
				low = trail_x + 110.0 * _layout.scale + pic_size * 0.4
				high = _layout.width - pic_size * 0.45
			var id: String = str(decor[rng.randi_range(0, decor.size() - 1)])
			if high <= low:
				continue
			var center: Vector2 = Vector2(rng.randf_range(low, high), y)
			var phase: float = rng.randf() * TAU
			var motion: Transform2D = _decor_motion(id, center, pic_size, _time + phase)
			draw_set_transform_matrix(motion)
			Art.draw_fit(self, Art.path_art(id), center, pic_size, Color(1, 1, 1, _decor_alpha(id, _time + phase)))
			draw_set_transform_matrix(Transform2D.IDENTITY)


## Now-and-then visitors over the path, by land: a bird flying across (meadow, forest), leaves
## drifting down (forest), a fish leaping (beach), a shooting star (space). Each stop has its own
## timing, so they never all move at once.
func _draw_extras() -> void:
	var width: float = _layout.width
	for step: int in range(_layout.first, _layout.last + 1):
		var land: String = str(PathPlanner.land_at(maxi(0, step))["name"])
		var base: Vector2 = _layout.stop_point(step)
		var t: float = _time + float(step) * 2.7
		if (land == "Meadow" or land == "Forest") and step % 2 == 0:
			var cycle: float = fmod(t, 11.0) / 4.5
			if cycle < 1.0:
				var at: Vector2 = Vector2(lerpf(-0.1, 1.1, cycle) * width, base.y - _layout.spacing * 0.35 + sin(t * 3.0) * 10.0 * _layout.scale)
				var flap: float = 0.75 + 0.25 * sin(t * 14.0)
				draw_set_transform(at, sin(t * 3.0) * 0.08, Vector2(1.0, flap))
				Art.draw_fit(self, Art.path_art("D-90_bird"), Vector2.ZERO, 70.0 * _layout.scale)
				draw_set_transform_matrix(Transform2D.IDENTITY)
		if land == "Forest":
			for k: int in 2:
				var fall: float = fmod(t * 0.12 + float(k) * 0.5, 1.0)
				var x: float = width * (0.15 + 0.7 * fmod(float(step) * 0.37 + float(k) * 0.45, 1.0)) + sin(fall * 9.0) * 26.0 * _layout.scale
				var at: Vector2 = Vector2(x, base.y - _layout.spacing * 0.5 + fall * _layout.spacing)
				draw_set_transform(at, fall * 7.0 + k, Vector2.ONE)
				Art.draw_fit(self, Art.path_art("D-91_leaf"), Vector2.ZERO, 40.0 * _layout.scale, Color(1, 1, 1, sin(fall * PI)))
				draw_set_transform_matrix(Transform2D.IDENTITY)
		if land == "Beach":
			var jump: float = fmod(t, 6.0) / 1.2
			if jump < 1.0:
				var side: float = -1.0 if step % 2 == 0 else 1.0
				var x: float = clampf(base.x + side * 190.0 * _layout.scale, 50.0 * _layout.scale, width - 50.0 * _layout.scale)
				var at: Vector2 = Vector2(x + (jump - 0.5) * 80.0 * _layout.scale, base.y + _layout.spacing * 0.25 - sin(jump * PI) * 90.0 * _layout.scale)
				draw_set_transform(at, (jump - 0.5) * 1.6, Vector2(side * -1.0, 1.0))
				Art.draw_fit(self, Art.path_art("D-92_fish_jump"), Vector2.ZERO, 70.0 * _layout.scale)
				draw_set_transform_matrix(Transform2D.IDENTITY)
		if land == "Space":
			var streak: float = fmod(t, 8.0) / 1.4
			if streak < 1.0:
				var start: Vector2 = Vector2(width * 0.85, base.y - _layout.spacing * 0.45)
				var at: Vector2 = start + Vector2(-0.6 * width, 0.3 * _layout.spacing) * streak
				draw_set_transform(at, -0.45, Vector2.ONE)
				Art.draw_fit(self, Art.path_art("D-93_shooting_star"), Vector2.ZERO, 150.0 * _layout.scale,
					Color(1, 1, 1, sin(streak * PI)))
				draw_set_transform_matrix(Transform2D.IDENTITY)


## Each decoration's small idle movement (a transform around its own pivot), so the path feels
## alive: plants sway from their base, animals waddle or walk, things in the sky float. Slow and
## small on purpose: it is scenery beside the trail, not something to tap.
func _decor_motion(id: String, center: Vector2, pic_size: float, t: float) -> Transform2D:
	var base: Vector2 = center + Vector2(0, pic_size * 0.4)  # bottom middle: plants and animals stand there
	match id:
		"D-54_butterfly":
			# Wanders in a loop and flaps (its width squeezes fast).
			var wander: Vector2 = Vector2(sin(t * 0.7) * 22.0, sin(t * 1.3) * 12.0) * _layout.scale
			return _around(center, 0.0, Vector2(0.7 + 0.3 * absf(sin(t * 9.0)), 1.0), wander)
		"D-62_crab":
			return _around(base, sin(t * 6.0) * 0.06, Vector2.ONE, Vector2(sin(t * 0.9) * 18.0 * _layout.scale, 0))
		"D-68_penguin":
			return _around(base, sin(t * 4.0) * 0.1, Vector2.ONE, Vector2.ZERO)
		"D-58_bear_cub", "D-59_owl_stump", "D-65_snowman":
			# Breathing.
			return _around(base, 0.0, Vector2(1.0, 1.0 + sin(t * 1.8) * 0.035), Vector2.ZERO)
		"D-63_wave_splash", "D-64_fish_rock_pool":
			var swell: float = 1.0 + sin(t * 1.6) * 0.06
			return _around(base, 0.0, Vector2(swell, swell), Vector2.ZERO)
		"D-66_snowflake":
			return _around(center, t * 0.5, Vector2.ONE, Vector2(sin(t * 0.8) * 10.0, sin(t * 0.5) * 8.0) * _layout.scale)
		"D-70_star":
			var twinkle: float = 1.0 + sin(t * 2.4) * 0.12
			return _around(center, sin(t * 0.6) * 0.15, Vector2(twinkle, twinkle), Vector2.ZERO)
		"D-71_rocket", "D-69_ringed_planet", "D-72_earth":
			return _around(center, sin(t * 0.9) * 0.05, Vector2.ONE, Vector2(0, sin(t * 1.4) * 8.0 * _layout.scale))
		"D-50_daisy", "D-53_red_mushroom", "D-57_brown_mushroom", "D-61_sea_shell":
			return _around(base, sin(t * 1.5) * 0.06, Vector2.ONE, Vector2.ZERO)
		_:
			# Trees and bushes: a gentle sway in the wind.
			return _around(base, sin(t * 0.8) * 0.025, Vector2.ONE, Vector2.ZERO)


## Stars and splashes fade a little as they move; everything else stays solid.
func _decor_alpha(id: String, t: float) -> float:
	if id == "D-70_star":
		return 0.75 + 0.25 * sin(t * 2.4)
	return 1.0


## Rotate by `angle` and scale by `scale` around `pivot`, then move by `shift`.
static func _around(pivot: Vector2, angle: float, scale: Vector2, shift: Vector2) -> Transform2D:
	return Transform2D(angle, scale, 0.0, pivot + shift) * Transform2D(0.0, -pivot)


## The trail: the land's painted strip laid along the curve (it changes with the land), or a
## plain coloured line without the pictures.
func _draw_trail() -> void:
	var points: PackedVector2Array = _layout.curve.tessellate(5, 3.0)
	if points.size() < 2:
		return
	if Art.path_art(str(_land(0)["trail"])) == null:
		_draw_trail_colour(points)
		return
	var run_start: int = 0
	var run_land: int = _land_of_step(_step_at_y(points[0].y))
	for i: int in range(1, points.size()):
		var land_number: int = _land_of_step(_step_at_y(points[i].y))
		if land_number != run_land or i == points.size() - 1:
			_draw_trail_run(points.slice(run_start, i + 1), Art.path_art(str(_land(run_land)["trail"])))
			run_start = i
			run_land = land_number


## The part of the strip pictures that holds the path, top to bottom (0..1).
const _TRAIL_BAND: Vector2 = Vector2(0.24, 0.76)
const _TRAIL_WIDTH: float = 96.0


## Lays the strip picture along `points` as one triangle strip, repeating along its length.
func _draw_trail_run(points: PackedVector2Array, tex: Texture2D) -> void:
	if tex == null or points.size() < 2:
		return
	var half: float = _TRAIL_WIDTH * _layout.scale * 0.5
	# One copy of the picture covers this length of trail (it keeps its shape).
	var band_px: float = tex.get_size().y * (_TRAIL_BAND.y - _TRAIL_BAND.x)
	var repeat_length: float = tex.get_size().x * (half * 2.0) / band_px
	var verts: PackedVector2Array = PackedVector2Array()
	var uvs: PackedVector2Array = PackedVector2Array()
	var colors: PackedColorArray = PackedColorArray()
	var indices: PackedInt32Array = PackedInt32Array()
	var along: float = 0.0
	for i: int in points.size():
		var before: Vector2 = points[maxi(0, i - 1)]
		var after: Vector2 = points[mini(points.size() - 1, i + 1)]
		var normal: Vector2 = (after - before).normalized().orthogonal()
		if i > 0:
			along += points[i].distance_to(points[i - 1])
		var u: float = along / repeat_length
		verts.append(points[i] + normal * half)
		verts.append(points[i] - normal * half)
		uvs.append(Vector2(u, _TRAIL_BAND.x))
		uvs.append(Vector2(u, _TRAIL_BAND.y))
		colors.append(Color.WHITE)
		colors.append(Color.WHITE)
		if i > 0:
			var k: int = i * 2
			indices.append_array(PackedInt32Array([k - 2, k - 1, k, k - 1, k + 1, k]))
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), indices, verts, colors, uvs,
		PackedInt32Array(), PackedFloat32Array(), tex.get_rid())


func _draw_trail_colour(points: PackedVector2Array) -> void:
	var trail: Color = PathPlanner.land_at(_layout.current)["trail_color"]
	draw_polyline(points, trail.darkened(0.25), 86.0 * _layout.scale, true)
	draw_polyline(points, trail, 66.0 * _layout.scale, true)
	# Little stepping stones along the middle.
	var length: float = _layout.curve.get_baked_length()
	var gap: float = 46.0 * _layout.scale
	var offset: float = gap * 0.5
	while offset < length:
		draw_circle(_layout.curve.sample_baked(offset, true), 6.0 * _layout.scale, trail.lightened(0.3))
		offset += gap


## Where the blank board sits on the sign picture (0..1 of its size).
const _SIGN_BOARD_CENTER: Vector2 = Vector2(0.5, 0.4)
const _SIGN_WIDTH: float = 260.0


## A wooden sign with the land's picture and name where a land starts.
func _draw_land_signs() -> void:
	var sign_tex: Texture2D = Art.path_art("D-40_sign")
	for step: int in range(_layout.first, _layout.last + 1):
		if step % PathPlanner.LAND_LENGTH != 0:
			continue
		var land: Dictionary = PathPlanner.land_at(step)
		var point: Vector2 = _layout.stop_point(step)
		var side: float = -1.0 if point.x > _layout.width * 0.5 else 1.0
		var center: Vector2 = point + Vector2(side * 190.0 * _layout.scale, -70.0 * _layout.scale)
		if sign_tex != null:
			Art.draw_anchored(self, sign_tex, center, _SIGN_BOARD_CENTER, _SIGN_WIDTH * _layout.scale)
		else:
			var board: Rect2 = Rect2(center - Vector2(110, 44) * _layout.scale, Vector2(220, 88) * _layout.scale)
			draw_rect(Rect2(center.x - 7.0 * _layout.scale, center.y, 14.0 * _layout.scale, 110.0 * _layout.scale), Color(0.45, 0.3, 0.17))
			var box: StyleBoxFlat = StyleBoxFlat.new()
			box.bg_color = Color(0.72, 0.5, 0.28)
			box.border_color = Color(0.45, 0.3, 0.17)
			box.set_border_width_all(int(5 * _layout.scale))
			box.set_corner_radius_all(int(16 * _layout.scale))
			draw_style_box(box, board)
		# Only the land's picture on the sign (no name: the children can't read yet).
		var icon: Texture2D = Art.path_art(str(land["icon"])) if not str(land["icon"]).is_empty() else null
		if icon == null:
			icon = _texture(str(land.get("icon_code", "2b50")))
		Art.draw_fit(self, icon, center, 84.0 * _layout.scale)


func _draw_treasure(step: int) -> void:
	var point: Vector2 = _layout.stop_point(step)
	var side: float = 1.0 if point.x < _layout.width * 0.5 else -1.0
	var center: Vector2 = point + Vector2(side * 135.0 * _layout.scale, 10.0 * _layout.scale)
	var state: Adventure.StopState = _path.stop_state(step)
	match state:
		Adventure.StopState.PLAYED, Adventure.StopState.SKIPPED:
			# Found: open and glowing, with a few sparkles going round.
			_draw_art_or_code("D-31_treasure_open", "1f381", center, 112.0 * _layout.scale)
			for i: int in 3:
				var angle: float = _time * 0.8 + i * TAU / 3.0
				_draw_art_or_code("D-32_sparkle", "2b50", center + Vector2(cos(angle), sin(angle)) * 66.0 * _layout.scale, 40.0 * _layout.scale)
		Adventure.StopState.CURRENT, Adventure.StopState.COMING_UP, Adventure.StopState.LOCKED:
			var bob: float = sin(_time * 2.0 + step) * 5.0 * _layout.scale
			var alpha: float = 0.6 if state == Adventure.StopState.LOCKED else 1.0
			_draw_art_or_code("D-30_treasure_closed", "1f381", center + Vector2(0, bob), 112.0 * _layout.scale, alpha)


## The stone pictures: where the middle of the stone is (0..1 of the picture) and the stone's
## outer radius as a part of the picture's width.
const _STOP_ART: Dictionary[String, Array] = {
	"D-20_stop_locked": [Vector2(0.49, 0.517), 0.364],
	"D-21_stop_current": [Vector2(0.482, 0.487), 0.358],
	"D-22_stop_finished": [Vector2(0.479, 0.491), 0.364],
}
## The empty middle of the rings, as a part of the stone's radius.
const _RING_HOLE: float = 0.74
const _FINISHED_FILL: Color = Color(1.0, 0.93, 0.72)


func _draw_stop(step: int) -> void:
	var point: Vector2 = _layout.stop_point(step)
	var radius: float = _layout.stop_radius(step)
	var game: Dictionary = GameCatalog.find(_path.game_at(step))
	if _layout.is_painted(step):
		_draw_pad_stop(step, point, radius, game)
		return
	var state: Adventure.StopState = _path.stop_state(step)
	match state:
		Adventure.StopState.SKIPPED:
			if not _draw_stop_art("D-20_stop_locked", point, radius, Color.TRANSPARENT):
				draw_circle(point, radius, _STONE)
			_draw_picture(str(game["icon"]), point, radius * 1.1, 0.5)
		Adventure.StopState.PLAYED:
			if _draw_stop_art("D-22_stop_finished", point, radius, _FINISHED_FILL):
				_draw_picture(str(game["icon"]), point, radius * 1.3)
				_draw_art_or_code("D-23_badge_done", "", point + Vector2(radius * 0.72, -radius * 0.72), radius * 0.95)
				return
			var shadow: Vector2 = Vector2(0, 8.0 * _layout.scale)
			draw_circle(point + shadow, radius, Color(0, 0, 0, 0.18))
			draw_circle(point, radius, _GOLD.darkened(0.15))
			draw_circle(point, radius * 0.86, _GOLD)
			_draw_picture(str(game["icon"]), point, radius * 1.1)
			_draw_check(point + Vector2(radius * 0.7, -radius * 0.7), radius * 0.38)
		Adventure.StopState.CURRENT:
			var pulse: float = 1.0 + sin(_time * 3.0) * 0.06
			if _draw_stop_art("D-21_stop_current", point, radius * pulse, game["color"]):
				_draw_picture(str(game["icon"]), point, radius * 1.35 * pulse)
				return
			draw_circle(point, radius * 1.35 * pulse, Color(1, 1, 1, 0.25))
			draw_circle(point + Vector2(0, 8.0 * _layout.scale), radius, Color(0, 0, 0, 0.22))
			draw_circle(point, radius * pulse, Color.WHITE)
			draw_circle(point, radius * 0.88 * pulse, game["color"])
			_draw_picture(str(game["icon"]), point, radius * 1.15 * pulse)
		Adventure.StopState.COMING_UP, Adventure.StopState.LOCKED:
			if not _draw_stop_art("D-20_stop_locked", point, radius, Color.TRANSPARENT):
				draw_circle(point + Vector2(0, 8.0 * _layout.scale), radius, Color(0, 0, 0, 0.15))
				draw_circle(point, radius, _STONE.darkened(0.12))
				draw_circle(point, radius * 0.86, _STONE)
			if state == Adventure.StopState.COMING_UP:
				_draw_picture(str(game["icon"]), point, radius * 1.1, 0.5)


## A stop on a painted pad: the pad is already there, so only its state and game go on top.
func _draw_pad_stop(step: int, point: Vector2, radius: float, game: Dictionary) -> void:
	var icon: String = str(game["icon"])
	match _path.stop_state(step):
		Adventure.StopState.SKIPPED:
			_draw_picture(icon, point, radius * 1.1, 0.5)
		Adventure.StopState.PLAYED:
			_draw_picture(icon, point, radius * 1.25)
			_draw_art_or_code("D-23_badge_done", "", point + Vector2(radius * 0.8, -radius * 0.5), radius * 0.8)
		Adventure.StopState.CURRENT:
			# A soft warm glow around the pad; the child's picture stands on it (PathMap).
			var pulse: float = 0.5 + 0.5 * sin(_time * 3.0)
			_draw_pad_fill(point, radius * 1.5, Color(_GLOW, 0.18 + 0.12 * pulse))
			_draw_pad_fill(point, radius * 1.32, Color(_GLOW, 0.22 + 0.12 * pulse))
		Adventure.StopState.COMING_UP:
			_draw_picture(icon, point, radius * 1.1, 0.55)
		Adventure.StopState.LOCKED:
			pass


## A flat disc lying on a pad (squashed like the pads, seen at an angle).
func _draw_pad_fill(center: Vector2, radius: float, color: Color) -> void:
	draw_set_transform(center, 0.0, Vector2(1.0, _PAD_SQUASH))
	draw_circle(Vector2.ZERO, radius, color)
	draw_set_transform_matrix(Transform2D.IDENTITY)


## The painted pages (on the page layer, redrawn only when the layout changes: the shader moves them). Below the first page (the room kept
## for Go!) its bottom shows again, mirrored, so the land goes on.
func _draw_pages() -> void:
	if _layout.pages == 0:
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
			_PAGE_FADE_TOP if page == _layout.pages - 1 else 0.0, PathLayout.PAGE_OVERLAP if page > 0 and not _layout.has_seams() else 0.0,
			sides, _layout.page_mirrored(page), _layout.page_entry(page))
	if not _layout.has_seams():
		return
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


# --- Page life -----------------------------------------------------------------------------------
# Small things moving over the painted pages (the shader moves their water and leaves): smoke from
# chimneys, flickering windows and lamps, and by land: butterflies, seeds and birds (meadow),
# sunbeams and fireflies (forest), gulls and sea glints (beach), snow (snow), embers and warm air
# (volcano, desert), soap bubbles (candy), twinkles and shooting stars (space). The joins between
# pages live too. Each page has its own timing, so pages never move in step.

const _SMOKE: Color = Color(0.96, 0.96, 0.98)
const _LAMP: Color = Color(1.0, 0.78, 0.38)
const _FIREFLY: Color = Color(0.92, 1.0, 0.55)


func _draw_page_life() -> void:
	for page: int in _layout.pages:
		var rect: Rect2 = _life_rect(page)
		if rect.end.y < -50.0 or rect.position.y > size.y + 50.0:
			continue
		var entry: Dictionary = _layout.page_entry(page)
		var unit: float = rect.size.x / 720.0
		var t: float = _time + page * 3.7
		for at: Vector2 in entry.get("smoke", []):
			_draw_smoke(_layout.page_point(page, at), unit, t)
		var lights: Array = entry.get("lights", [])
		for i: int in lights.size():
			_draw_lamp(_layout.page_point(page, lights[i]), unit, t + i * 1.9)
		if entry.has("beams"):
			_draw_beams(page, entry["beams"], unit, t)
		var water: Array = entry.get("water", [])
		for i: int in water.size():
			_draw_fish(_layout.page_point(page, water[i]), unit, t + i * 2.3, page * 7 + i)
		var lava: Array = entry.get("lava", [])
		for i: int in lava.size():
			_draw_lava_bubbles(_layout.page_point(page, lava[i]), unit, t + i * 1.7, page * 5 + i)
		match str(entry["land"]):
			"Meadow":
				_draw_butterflies(page, unit, t)
				_draw_seeds(page, unit, t)
				_draw_birds(page, unit, t, 2, "D-90_bird", 84.0)
				_draw_leaves(page, unit, t, 3)
				_draw_floater(page, unit, t, "D-84_balloon", 150.0)
			"Forest":
				_draw_fireflies(page, unit, t)
				_draw_birds(page, unit, t, 2, "D-90_bird", 84.0)
				_draw_leaves(page, unit, t, 6)
			"Beach":
				_draw_birds(page, unit, t, 3, "D-82_seagull", 120.0)
				_draw_twinkles(page, unit, t, 8)
			"Jungle":
				_draw_butterflies(page, unit, t)
				_draw_fireflies(page, unit, t)
				_draw_birds(page, unit, t, 2, "D-83_parrot", 135.0)
			"Snow":
				_draw_drift(page, unit, t, 44, Color(1, 1, 1), Vector2(0.15, 1.0), 5.0)
				_draw_flakes(page, unit, t)
				_draw_twinkles(page, unit, t, 10)
				_draw_birds(page, unit, t, 2, "D-86_robin", 90.0)
			"Volcano":
				_draw_drift(page, unit, t, 30, Color(1.0, 0.6, 0.2), Vector2(0.1, -1.0), 3.5)
				_draw_heat(page, unit, t)
				_draw_birds(page, unit, t, 1, "D-87_dragon", 190.0)
			"Desert":
				_draw_drift(page, unit, t, 18, Color(1.0, 0.9, 0.7), Vector2(1.0, 0.05), 3.0)
				_draw_heat(page, unit, t)
				_draw_tumbleweeds(page, unit, t)
			"Candy":
				_draw_drift(page, unit, t, 14, Color(1.0, 0.75, 0.9), Vector2(0.05, -1.0), 5.0)
				_draw_bubbles(page, unit, t)
				_draw_butterflies(page, unit, t)
				_draw_bees(page, unit, t)
			"Space":
				_draw_twinkles(page, unit, t)
				_draw_shooting_star(page, unit, t)
				_draw_rocket(page, unit, t)
				_draw_floater(page, unit, t, "D-88_astronaut", 120.0)

## Puffs rising from a chimney, growing and fading, leaning in the wind.
func _draw_smoke(chimney: Vector2, unit: float, t: float) -> void:
	for i: int in 5:
		var k: float = fmod(t * 0.16 + i / 5.0, 1.0)
		var at: Vector2 = chimney + Vector2(sin(k * 5.0 + i) * 8.0 + k * 34.0, -k * 150.0) * unit
		var radius: float = (7.0 + k * 22.0) * unit
		var alpha: float = 0.5 * sin(k * PI)
		draw_circle(at, radius * 1.5, Color(_SMOKE, alpha * 0.35))
		draw_circle(at, radius, Color(_SMOKE, alpha))


## A warm glow on a window or lamp that breathes and now and then flickers.
func _draw_lamp(at: Vector2, unit: float, t: float) -> void:
	var flicker: float = 0.75 + 0.15 * sin(t * 2.1) + 0.1 * sin(t * 13.0) * sin(t * 2.9)
	draw_circle(at, 34.0 * unit, Color(_LAMP, 0.09 * flicker))
	draw_circle(at, 20.0 * unit, Color(_LAMP, 0.16 * flicker))


## Soft light rays from a corner of the page, slowly brightening and fading.
func _draw_beams(page: int, corner: Vector2, unit: float, t: float) -> void:
	var source: Vector2 = _layout.page_point(page, corner)
	var side: float = -1.0 if source.x > _layout.page_rect(page).get_center().x else 1.0
	for i: int in 3:
		var angle: float = 0.55 + i * 0.22
		var direction: Vector2 = Vector2(side * sin(angle), cos(angle))
		var across: Vector2 = Vector2(direction.y, -direction.x)
		var length: float = (420.0 + i * 90.0) * unit
		var width: float = (26.0 + i * 12.0) * unit
		var alpha: float = 0.07 + 0.06 * sin(t * 0.5 + i * 2.1)
		var far: Vector2 = source + direction * length
		draw_polygon(
			PackedVector2Array([source - across * width * 0.3, source + across * width * 0.3,
				far + across * width, far - across * width]),
			PackedColorArray([Color(1, 0.95, 0.7, alpha), Color(1, 0.95, 0.7, alpha),
				Color(1, 0.95, 0.7, 0.0), Color(1, 0.95, 0.7, 0.0)]))


## A random but fixed spot on a page's sides (not on the path in the middle).
func _side_spot(rng: RandomNumberGenerator) -> Vector2:
	var x: float = rng.randf_range(0.04, 0.3)
	if rng.randf() < 0.5:
		x = 1.0 - x
	# With joins, the painted join above a page lives too.
	return Vector2(x, rng.randf_range(-PathLayout.SEAM_GAP * 0.9 if _layout.has_seams() else 0.08, 0.92))


## Where page `page`'s life moves: the page, and with joins the join above it too.
func _life_rect(page: int) -> Rect2:
	var rect: Rect2 = _layout.page_rect(page)
	if _layout.has_seams() and page < _layout.pages - 1:
		rect = rect.grow_side(SIDE_TOP, _layout.page_size.y * PathLayout.SEAM_GAP)
	return rect


func _draw_butterflies(page: int, unit: float, t: float) -> void:
	var tex: Texture2D = Art.path_art("D-54_butterfly")
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash([_seed, page, "butterflies"])
	for i: int in 4:
		var home: Vector2 = _layout.page_point(page, _side_spot(rng))
		var phase: float = rng.randf() * TAU
		var wander: Vector2 = Vector2(sin(t * 0.45 + phase) * 70.0, sin(t * 0.8 + phase) * 40.0) * unit
		var flap: float = 0.35 + 0.65 * absf(sin(t * 10.0 + phase))
		draw_set_transform(home + wander, sin(t * 0.45 + phase) * 0.3, Vector2(flap, 1.0))
		Art.draw_fit(self, tex, Vector2.ZERO, 58.0 * unit)
		draw_set_transform_matrix(Transform2D.IDENTITY)


## Dandelion seeds drifting across in the breeze.
func _draw_seeds(page: int, unit: float, t: float) -> void:
	var rect: Rect2 = _life_rect(page)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash([_seed, page, "seeds"])
	for i: int in 6:
		var y: float = rng.randf_range(0.1, 0.9)
		var speed: float = rng.randf_range(0.03, 0.06)
		var k: float = fmod(t * speed + rng.randf(), 1.0)
		var at: Vector2 = rect.position + Vector2(k * rect.size.x, y * rect.size.y + sin(t * 1.5 + i) * 18.0 * unit)
		var alpha: float = 0.8 * sin(k * PI)
		draw_circle(at, 4.0 * unit, Color(1, 1, 1, alpha))
		draw_circle(at, 8.0 * unit, Color(1, 1, 1, alpha * 0.25))


## Little things drifting through a page in a `direction`: snowflakes falling, embers or candy
## bubbles rising, sand blowing across. Each one fades in and out along its way.
func _draw_drift(page: int, unit: float, t: float, count: int, color: Color, direction: Vector2,
		radius: float, key: String = "drift") -> void:
	var rect: Rect2 = _life_rect(page)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash([_seed, page, key])
	var travel: Vector2 = direction.normalized() * rect.size.y * 0.35
	for i: int in count:
		var start: Vector2 = rect.position + Vector2(rng.randf(), rng.randf()) * rect.size
		var speed: float = rng.randf_range(0.08, 0.16)
		var k: float = fmod(t * speed + rng.randf(), 1.0)
		var sway: Vector2 = Vector2(sin(t * 1.3 + i * 1.7), 0.0) * 14.0 * unit
		var at: Vector2 = start + travel * k + sway
		var alpha: float = sin(k * PI)
		var size: float = radius * unit * rng.randf_range(0.7, 1.3)
		if color.s < 0.1:
			# White flakes get a soft blue shadow, so they show over the white snow.
			draw_circle(at + Vector2(1.5, 2.5) * unit, size * 1.15, Color(0.35, 0.48, 0.7, alpha * 0.45))
		draw_circle(at, size * 2.2, Color(color, alpha * 0.2))
		draw_circle(at, size, Color(color, alpha * 0.85))


## Stars twinkling here and there (space), or glints on sea and snow.
func _draw_twinkles(page: int, unit: float, t: float, count: int = 14) -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash([_seed, page, "twinkles"])
	for i: int in count:
		var at: Vector2 = _layout.page_point(page, _side_spot(rng))
		var phase: float = rng.randf() * TAU
		var shine: float = clampf(sin(t * 1.8 + phase) * 1.6 - 0.4, 0.0, 1.0)
		var arm: float = 20.0 * unit * shine
		draw_line(at - Vector2(arm, 0), at + Vector2(arm, 0), Color(1, 1, 0.9, shine), 2.0 * unit)
		draw_line(at - Vector2(0, arm), at + Vector2(0, arm), Color(1, 1, 0.9, shine), 2.0 * unit)
		draw_circle(at, 3.0 * unit, Color(1, 1, 1, shine))


## Birds and other flyers (a painted picture facing right: bird, seagull, parrot, robin, dragon)
## crossing the page now and then, flapping and gliding.
func _draw_birds(page: int, unit: float, t: float, count: int, art: String, box: float) -> void:
	var tex: Texture2D = Art.path_art(art)
	if tex == null:
		return
	var rect: Rect2 = _life_rect(page)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash([_seed, page, "birds"])
	for i: int in count:
		var y: float = rng.randf_range(0.1, 0.85)
		var speed: float = rng.randf_range(0.05, 0.08)
		var phase: float = rng.randf()
		var leftwards: bool = rng.randf() < 0.5
		# Each one is over the page about half the time; the rest it is away.
		var k: float = fmod(t * speed + phase, 1.0) * 2.0 - 0.5
		if k < -0.15 or k > 1.15:
			continue
		var x: float = 1.0 - k if leftwards else k
		var at: Vector2 = rect.position + Vector2(x * rect.size.x, y * rect.size.y + sin(k * 9.0 + i) * 40.0 * unit)
		var gliding: bool = sin(t * 0.9 + i * 3.0) > 0.4
		var flap: float = 0.85 if gliding else 0.6 + 0.4 * absf(sin(t * 9.0 + i * 2.0))
		# Flipped to fly left. Wings beat as it squeezes up and down.
		draw_set_transform(at, sin(k * 9.0 + i) * 0.12, Vector2(-1.0 if leftwards else 1.0, flap))
		Art.draw_fit(self, tex, Vector2.ZERO, box * unit)
		draw_set_transform_matrix(Transform2D.IDENTITY)


## Something drifting slowly across the page and back, bobbing and tilting: a hot-air balloon over
## the meadow, an astronaut over the moon.
func _draw_floater(page: int, unit: float, t: float, art: String, box: float) -> void:
	var tex: Texture2D = Art.path_art(art)
	if tex == null:
		return
	var rect: Rect2 = _life_rect(page)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash([_seed, page, art])
	var y: float = rng.randf_range(0.15, 0.6)
	var speed: float = rng.randf_range(0.025, 0.035)
	var k: float = fmod(t * speed + rng.randf(), 1.0) * 1.5 - 0.25
	if k < -0.2 or k > 1.2:
		return
	var leftwards: bool = page % 2 == 1
	var x: float = 1.0 - k if leftwards else k
	var at: Vector2 = rect.position + Vector2(x * rect.size.x, y * rect.size.y + sin(t * 0.8) * 25.0 * unit)
	draw_set_transform(at, sin(t * 0.6 + page) * 0.12, Vector2.ONE)
	Art.draw_fit(self, tex, Vector2.ZERO, box * unit)
	draw_set_transform_matrix(Transform2D.IDENTITY)


## Tumbleweeds rolling and bouncing across the desert in the wind.
func _draw_tumbleweeds(page: int, unit: float, t: float) -> void:
	var tex: Texture2D = Art.path_art("D-85_tumbleweed")
	if tex == null:
		return
	var rect: Rect2 = _life_rect(page)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash([_seed, page, "tumbleweed"])
	for i: int in 2:
		var y: float = rng.randf_range(0.2, 0.9)
		var k: float = fmod(t * rng.randf_range(0.07, 0.1) + rng.randf(), 1.0) * 1.6 - 0.3
		if k < -0.15 or k > 1.15:
			continue
		var box: float = rng.randf_range(80.0, 105.0) * unit
		var bounce: float = absf(sin(t * 3.2 + i)) * 26.0 * unit
		var at: Vector2 = rect.position + Vector2(k * rect.size.x, y * rect.size.y) - Vector2(0, bounce)
		# Rolls: turns as far as it travels.
		draw_set_transform(at, k * rect.size.x / (box * 0.5), Vector2.ONE)
		Art.draw_fit(self, tex, Vector2.ZERO, box)
		draw_set_transform_matrix(Transform2D.IDENTITY)


## Bees buzzing around the candy, wandering in loops and facing the way they go.
func _draw_bees(page: int, unit: float, t: float) -> void:
	var tex: Texture2D = Art.path_art("D-89_bee")
	if tex == null:
		return
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash([_seed, page, "bees"])
	for i: int in 2:
		var home: Vector2 = _layout.page_point(page, _side_spot(rng))
		var phase: float = rng.randf() * TAU
		var wander: Vector2 = Vector2(sin(t * 0.7 + phase) * 90.0, sin(t * 1.4 + phase) * 35.0) * unit
		var going_left: bool = cos(t * 0.7 + phase) < 0.0
		var buzz: Vector2 = Vector2(0, sin(t * 30.0 + phase) * 1.5) * unit
		draw_set_transform(home + wander + buzz, sin(t * 1.4 + phase) * 0.15, Vector2(-1.0 if going_left else 1.0, 1.0))
		Art.draw_fit(self, tex, Vector2.ZERO, 70.0 * unit)
		draw_set_transform_matrix(Transform2D.IDENTITY)


## Autumn leaves (the painted leaf) tumbling down through the page, swinging side to side.
func _draw_leaves(page: int, unit: float, t: float, count: int) -> void:
	var tex: Texture2D = Art.path_art("D-91_leaf")
	if tex == null:
		return
	var rect: Rect2 = _life_rect(page)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash([_seed, page, "leaves"])
	for i: int in count:
		var start: Vector2 = rect.position + Vector2(rng.randf(), rng.randf_range(-0.1, 0.6)) * rect.size
		var k: float = fmod(t * rng.randf_range(0.06, 0.1) + rng.randf(), 1.0)
		var swing: float = sin(t * 1.6 + i * 2.1)
		var at: Vector2 = start + Vector2(swing * 40.0 * unit + k * 60.0 * unit, k * rect.size.y * 0.4)
		var alpha: float = clampf(sin(k * PI) * 1.5, 0.0, 1.0)
		draw_set_transform(at, swing * 0.8 + t * 0.4, Vector2(0.6 + 0.4 * cos(t * 2.3 + i), 1.0))
		Art.draw_fit(self, tex, Vector2.ZERO, 40.0 * unit, Color(1, 1, 1, alpha))
		draw_set_transform_matrix(Transform2D.IDENTITY)


## Big painted snowflakes close by, spinning as they fall.
func _draw_flakes(page: int, unit: float, t: float) -> void:
	var tex: Texture2D = Art.path_art("D-66_snowflake")
	if tex == null:
		return
	var rect: Rect2 = _life_rect(page)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash([_seed, page, "flakes"])
	for i: int in 9:
		var start: Vector2 = rect.position + Vector2(rng.randf(), rng.randf_range(-0.1, 0.7)) * rect.size
		var k: float = fmod(t * rng.randf_range(0.07, 0.12) + rng.randf(), 1.0)
		var at: Vector2 = start + Vector2(sin(t * 1.1 + i) * 30.0 * unit + k * 50.0 * unit, k * rect.size.y * 0.35)
		var alpha: float = clampf(sin(k * PI) * 1.4, 0.0, 1.0)
		draw_set_transform(at, t * (0.6 + i * 0.07), Vector2.ONE)
		Art.draw_fit(self, tex, Vector2.ZERO, rng.randf_range(26.0, 40.0) * unit, Color(1, 1, 1, alpha))
		draw_set_transform_matrix(Transform2D.IDENTITY)


## Now and then a fish (the painted fish) leaps out of the water in an arc, with splash rings
## where it leaves and where it lands.
func _draw_fish(at: Vector2, unit: float, t: float, key: int) -> void:
	var tex: Texture2D = Art.path_art("D-92_fish_jump")
	if tex == null:
		return
	var every: float = 4.0 + float(key % 3)
	var round_number: int = floori(t / every)
	var since: float = t - round_number * every
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash([_seed, key, round_number])
	var side: float = -1.0 if rng.randf() < 0.5 else 1.0
	var start: Vector2 = at + Vector2(rng.randf_range(-20.0, 20.0), rng.randf_range(-15.0, 15.0)) * unit
	var reach: float = 70.0 * unit * side
	var jump: float = 0.9
	if since < jump:
		var k: float = since / jump
		var pos: Vector2 = start + Vector2(reach * k, -sin(k * PI) * 75.0 * unit)
		draw_set_transform(pos, (k - 0.5) * 1.6 * side, Vector2(side, 1.0))
		Art.draw_fit(self, tex, Vector2.ZERO, 60.0 * unit)
		draw_set_transform_matrix(Transform2D.IDENTITY)
	# Rings spreading where the fish left and where it came back.
	for ring: int in 2:
		var since_ring: float = since - (0.0 if ring == 0 else jump)
		if since_ring < 0.0 or since_ring > 1.2:
			continue
		var k: float = since_ring / 1.2
		var centre: Vector2 = start + Vector2(reach if ring == 1 else 0.0, 0.0)
		draw_set_transform(centre, 0.0, Vector2(1.0, 0.45))
		draw_arc(Vector2.ZERO, (8.0 + k * 34.0) * unit, 0.0, TAU, 28, Color(1, 1, 1, 0.75 * (1.0 - k)), 3.0 * unit, true)
		draw_set_transform_matrix(Transform2D.IDENTITY)


## Lava bubbles swelling and popping, with a little ring and a spark.
func _draw_lava_bubbles(at: Vector2, unit: float, t: float, key: int) -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash([_seed, key, "lava"])
	for i: int in 4:
		var offset: Vector2 = Vector2(rng.randf_range(-35.0, 35.0), rng.randf_range(-25.0, 25.0)) * unit
		var cycle: float = rng.randf_range(1.6, 2.6)
		var k: float = fmod(t / cycle + rng.randf(), 1.0)
		var centre: Vector2 = at + offset
		if k < 0.75:
			var grow: float = k / 0.75
			var radius: float = (4.0 + grow * 13.0) * unit
			draw_circle(centre, radius, Color(1.0, 0.55, 0.12, 0.9))
			draw_circle(centre + Vector2(-radius * 0.3, -radius * 0.3), radius * 0.35, Color(1.0, 0.92, 0.5, 0.9))
		else:
			var pop: float = (k - 0.75) / 0.25
			draw_arc(centre, (14.0 + pop * 16.0) * unit, 0.0, TAU, 20, Color(1.0, 0.75, 0.3, 1.0 - pop), 3.0 * unit, true)
			draw_circle(centre + Vector2(0, -pop * 30.0 * unit), 3.5 * unit, Color(1.0, 0.85, 0.4, 1.0 - pop))


## Wavy warm air rising off hot ground (volcano, desert): faint ripples that rise and fade.
func _draw_heat(page: int, unit: float, t: float) -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash([_seed, page, "heat"])
	for i: int in 5:
		var home: Vector2 = _layout.page_point(page, _side_spot(rng))
		var k: float = fmod(t * 0.25 + rng.randf(), 1.0)
		var alpha: float = 0.22 * sin(k * PI)
		var points: PackedVector2Array = PackedVector2Array()
		for j: int in 9:
			var dy: float = -k * 70.0 - j * 7.0
			points.append(home + Vector2(sin(j * 0.9 + t * 4.0) * 7.0, dy) * unit)
		draw_polyline(points, Color(1, 0.95, 0.85, alpha), 3.0 * unit, true)


## Soap bubbles floating up (candy): a thin shiny ring with a highlight, wobbling as it rises.
func _draw_bubbles(page: int, unit: float, t: float) -> void:
	var rect: Rect2 = _life_rect(page)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash([_seed, page, "bubbles"])
	var tints: Array[Color] = [Color(1.0, 0.8, 0.95), Color(0.8, 0.9, 1.0), Color(0.85, 1.0, 0.9)]
	for i: int in 7:
		var start: Vector2 = rect.position + Vector2(rng.randf(), rng.randf_range(0.3, 1.0)) * rect.size
		var k: float = fmod(t * rng.randf_range(0.05, 0.09) + rng.randf(), 1.0)
		var at: Vector2 = start + Vector2(sin(t * 1.2 + i) * 18.0 * unit, -k * rect.size.y * 0.3)
		var radius: float = rng.randf_range(14.0, 26.0) * unit
		var alpha: float = sin(k * PI)
		var tint: Color = tints[i % tints.size()]
		draw_circle(at, radius, Color(tint, 0.14 * alpha))
		draw_arc(at, radius, 0.0, TAU, 24, Color(tint, 0.7 * alpha), 2.0 * unit, true)
		draw_circle(at + Vector2(-radius * 0.35, -radius * 0.35), radius * 0.2, Color(1, 1, 1, 0.8 * alpha))


## Now and then a little rocket (the painted one) zooms up across the page, wobbling (space).
func _draw_rocket(page: int, unit: float, t: float) -> void:
	var tex: Texture2D = Art.path_art("D-71_rocket")
	if tex == null:
		return
	var rect: Rect2 = _life_rect(page)
	var every: float = 11.0
	var round_number: int = floori((t + page * 3.0) / every)
	var k: float = ((t + page * 3.0) - round_number * every) / 4.5
	if k > 1.0:
		return
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash([_seed, page, "rocket", round_number])
	var from_left: bool = rng.randf() < 0.5
	var start: Vector2 = rect.position + Vector2(-0.1 if from_left else 1.1, rng.randf_range(0.55, 0.9)) * rect.size
	var travel: Vector2 = Vector2(rect.size.x * (1.2 if from_left else -1.2), -rect.size.y * rng.randf_range(0.3, 0.5))
	var at: Vector2 = start + travel * k + Vector2(0, sin(k * 18.0) * 6.0 * unit)
	# The picture points up; turned to fly along its way.
	draw_set_transform(at, travel.angle() + PI * 0.5 + sin(k * 18.0) * 0.06, Vector2.ONE)
	Art.draw_fit(self, tex, Vector2.ZERO, 90.0 * unit)
	draw_set_transform_matrix(Transform2D.IDENTITY)


## Now and then a shooting star streaks across the sky (space).
func _draw_shooting_star(page: int, unit: float, t: float) -> void:
	var rect: Rect2 = _life_rect(page)
	var every: float = 3.0
	var round_number: int = floori(t / every)
	var k: float = (t - round_number * every) / 1.1
	if k > 1.0:
		return
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash([_seed, page, "star", round_number])
	var start: Vector2 = rect.position + Vector2(rng.randf_range(0.1, 0.6), rng.randf_range(0.05, 0.7)) * rect.size
	var travel: Vector2 = Vector2(rng.randf_range(220.0, 320.0), rng.randf_range(80.0, 140.0)) * unit
	if rng.randf() < 0.5:
		start.x = rect.position.x + rect.size.x - (start.x - rect.position.x)
		travel.x = -travel.x
	var head: Vector2 = start + travel * k
	var alpha: float = sin(k * PI)
	var tex: Texture2D = Art.path_art("D-93_shooting_star")
	if tex != null:
		# The picture's star leads on its right (its tail rises a little to the left).
		var leftwards: bool = travel.x < 0.0
		draw_set_transform(head, travel.angle() + (-0.3 if leftwards else 0.3), Vector2(1.0, -1.0 if leftwards else 1.0))
		Art.draw_fit(self, tex, Vector2.ZERO, 170.0 * unit, Color(1, 1, 1, alpha))
		draw_set_transform_matrix(Transform2D.IDENTITY)
		return
	draw_line(head - travel * 0.35, head, Color(1, 1, 0.9, 0.5 * alpha), 3.0 * unit, true)
	draw_circle(head, 4.0 * unit, Color(1, 1, 1, alpha))


## Fireflies wandering slowly and glowing on and off.
func _draw_fireflies(page: int, unit: float, t: float) -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash([_seed, page, "fireflies"])
	for i: int in 10:
		var home: Vector2 = _layout.page_point(page, _side_spot(rng))
		var phase: float = rng.randf() * TAU
		var at: Vector2 = home + Vector2(sin(t * 0.6 + phase) * 30.0, cos(t * 0.45 + phase * 1.3) * 22.0) * unit
		var glow: float = clampf(sin(t * 1.4 + phase) * 1.4, 0.0, 1.0)
		draw_circle(at, 14.0 * unit, Color(_FIREFLY, 0.18 * glow))
		draw_circle(at, 4.5 * unit, Color(_FIREFLY, 0.9 * glow))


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


## Draws a stone picture around `point`, with `fill` in its empty middle. False without the picture.
func _draw_stop_art(id: String, point: Vector2, radius: float, fill: Color) -> bool:
	var tex: Texture2D = Art.path_art(id)
	if tex == null:
		return false
	if fill.a > 0.0:
		draw_circle(point, radius * _RING_HOLE, fill)
	var anchor: Vector2 = _STOP_ART[id][0]
	var stone_part: float = _STOP_ART[id][1]
	Art.draw_anchored(self, tex, point, anchor, radius / stone_part)
	return true


func _draw_check(center: Vector2, radius: float) -> void:
	draw_circle(center, radius, Color(0.3, 0.72, 0.4))
	draw_polyline(PackedVector2Array([
		center + Vector2(-0.45, 0.0) * radius,
		center + Vector2(-0.1, 0.38) * radius,
		center + Vector2(0.5, -0.35) * radius]), Color.WHITE, maxf(2.0, radius * 0.28), true)


## Soft mist over the far end of the trail: the path goes on, but what is there is a surprise.
func _draw_mist() -> void:
	var bottom: float = _layout.stop_point(_layout.last).y + _layout.spacing * 1.2
	var tex: Texture2D = Art.path_art("D-80_mist")
	if tex != null:
		# The picture is thick at the top and fades out at the bottom; above it, plain mist.
		var mist_height: float = maxf(bottom, _layout.width * 0.4)
		draw_texture_rect(tex, Rect2(Vector2(0, bottom - mist_height), Vector2(_layout.width, mist_height)), false)
		return
	var mist: Color = Color(1, 1, 1, 0.75)
	var clear: Color = Color(1, 1, 1, 0.0)
	draw_polygon(
		PackedVector2Array([Vector2(0, 0), Vector2(_layout.width, 0), Vector2(_layout.width, bottom), Vector2(0, bottom)]),
		PackedColorArray([mist, mist, clear, clear]))


## A painted picture, or the Twemoji picture `code` if it is missing.
func _draw_art_or_code(id: String, code: String, center: Vector2, picture_size: float, alpha: float = 1.0) -> void:
	var tex: Texture2D = Art.path_art(id)
	if tex != null:
		Art.draw_fit(self, tex, center, picture_size, Color(1, 1, 1, alpha))
	elif not code.is_empty():
		_draw_picture(code, center, picture_size * 0.8, alpha)


## A game's (or other Twemoji-coded) picture, fitted in a square of `picture_size`.
func _draw_picture(code: String, center: Vector2, picture_size: float, alpha: float = 1.0) -> void:
	Art.draw_fit(self, _texture(code), center, picture_size, Color(1, 1, 1, alpha))


func _texture(code: String) -> Texture2D:
	if not _textures.has(code):
		_textures[code] = AvatarView.texture_for(code)
	return _textures[code]
