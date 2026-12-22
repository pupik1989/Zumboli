class_name SmallPath
extends Control
## The small picture of a child's Adventure path in the parent area (ProgressPanel): a few stops around
## the current one on a winding trail through the lands' tiled ground, with the child's picture on the
## current stop. Only to look at: it takes no taps. As tall as it needs for the width it gets.
## The child's own path is PathView (painted pages); both share PathPieces and the stop states of Adventure.

## Everything is drawn this much smaller than on the child's path.
const _SCALE: float = 0.55
const _SPACING: float = PathScenery.STOP_SPACING * _SCALE
## Space below the first and above the last stop shown.
const _MARGIN: float = 220.0 * _SCALE
## Stops shown before and after the current one.
const _BEFORE: int = 4
const _AFTER: int = 2
const _CHILD_SIZE: float = 72.0
## How far the child's picture stands above the middle of the stop.
const _CHILD_LIFT: float = 30.0

## The child's path; null until setup().
var _path: Adventure = null
var _first: int = 0
var _last: int = 0
var _width: float = 720.0
var _height: float = 0.0
## The trail, bottom to top.
var _trail: Curve2D = Curve2D.new()
var _child: AvatarView = null
var _time: float = 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	# The trail strip picture repeats along the trail.
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED


func _ready() -> void:
	resized.connect(_rebuild)


## Shows a child's path (GameState.adventure_view). Call again when it changed.
func setup(path: Adventure) -> void:
	_path = path
	_rebuild()


## Stands the child's picture (its avatar code) on the current stop.
func show_child(avatar: String) -> void:
	if _child == null:
		_child = AvatarView.new()
		_child.selected = true
		add_child(_child)
	_child.setup(avatar, int(_CHILD_SIZE))
	_place_child()


## The first and last stop shown.
func stops_shown() -> Vector2i:
	return Vector2i(_first, _last)


## Where a stop's centre is drawn.
func stop_point(step: int) -> Vector2:
	return Vector2(_trail_x(step), _height - _MARGIN - (step - _first) * _SPACING)


func _rebuild() -> void:
	if _path == null:
		return
	_width = size.x if size.x > 1.0 else 720.0
	_first = maxi(0, _path.current() - _BEFORE)
	_last = _path.current() + _AFTER
	_height = _MARGIN * 2.0 + (_last - _first) * _SPACING
	custom_minimum_size.y = _height
	_build_trail()
	_place_child()
	queue_redraw()


func _place_child() -> void:
	if _child != null and _path != null:
		_child.position = stop_point(_path.current()) - Vector2(_CHILD_SIZE * 0.5, _CHILD_SIZE + _CHILD_LIFT)


## The trail starts below the first stop shown and goes on past the last one, into the mist.
func _build_trail() -> void:
	var points: PackedVector2Array = PackedVector2Array([stop_point(_first) + Vector2(0, _MARGIN)])
	for step: int in range(_first, _last + 1):
		points.append(stop_point(step))
	points.append(stop_point(_last) - Vector2(0, _MARGIN))
	var handle: Vector2 = Vector2(0, _SPACING * 0.45)
	_trail = Curve2D.new()
	for i: int in points.size():
		_trail.add_point(points[i], Vector2.ZERO if i == 0 else handle, Vector2.ZERO if i == points.size() - 1 else -handle)


## How far across a stop sits (the trail winds left and right around the middle).
func _trail_x(step: int) -> float:
	return _width * 0.5 + sin(step * 0.9) * _width * 0.28


func _stop_radius(step: int) -> float:
	return (74.0 if step == _path.current() else 58.0) * _SCALE


func _process(delta: float) -> void:
	_time += delta
	if is_visible_in_tree():
		queue_redraw()


# --- Drawing -------------------------------------------------------------------------------------

func _draw() -> void:
	if _path == null:
		return  # not set up yet
	_draw_ground()
	_draw_decorations()
	_draw_trail()
	var stops: PackedVector2Array = PackedVector2Array()
	for step: int in range(_first, _last + 1):
		stops.append(stop_point(step))
	PathPieces.draw_beside_trail(self, _path, _first, stops, _width, _SCALE, _time)
	for step: int in range(_last, _first - 1, -1):
		_draw_stop(step)
	PathPieces.draw_mist(self, stops[-1], _width, _SCALE)


## The (fractional) stop at a height of this control.
func _step_at_y(y: float) -> float:
	return _first + (_height - _MARGIN - y) / _SPACING


## Lands change half-way between the last stop of one and the first stop of the next.
func _land_of_step(stepf: float) -> int:
	return maxi(0, floori((stepf + 0.5) / PathScenery.LAND_LENGTH))


func _land(land_number: int) -> Dictionary:
	return PathScenery.LANDS[land_number % PathScenery.LANDS.size()]


## Height of the border below land `land_number` (land 0 has none: it starts below the bottom).
func _land_border_y(land_number: int) -> float:
	return _height - _MARGIN - (land_number * PathScenery.LAND_LENGTH - 0.5 - _first) * _SPACING


func _draw_ground() -> void:
	var height: float = _height
	var bottom_land: int = _land_of_step(_step_at_y(height))
	var top_land: int = _land_of_step(_step_at_y(0.0))
	# Each land's ground repeats upwards from its lower border; the next land is drawn over any
	# overhang, then a transition strip hides the border between the two.
	for land_number: int in range(bottom_land, top_land + 1):
		var tex: Texture2D = Art.path_art(str(_land(land_number)["ground"]))
		var low: float = height if land_number == bottom_land else _land_border_y(land_number)
		var high: float = 0.0 if land_number == top_land else _land_border_y(land_number + 1)
		_draw_tiles(tex, low, high)
	for land_number: int in range(bottom_land + 1, top_land + 1):
		var strip: Texture2D = Art.path_art(str(_land(land_number - 1)["transition"]))
		_draw_transition(strip, _land_border_y(land_number))


## Part of the transition strip, at its top and at its bottom, that fades into the land around it.
const _TRANSITION_FADE: float = 0.25


## The strip that blends one land into the next, centred on the border at `border_y`. Its top and
## bottom fade out so it has no hard edge against the lands' own ground.
func _draw_transition(strip: Texture2D, border_y: float) -> void:
	var height: float = _width * strip.get_size().y / strip.get_size().x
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
			PackedVector2Array([Vector2(0, y0), Vector2(_width, y0), Vector2(_width, y1), Vector2(0, y1)]),
			PackedColorArray([c0, c0, c1, c1]),
			PackedVector2Array([Vector2(0, rows[i]), Vector2(1, rows[i]), Vector2(1, rows[i + 1]), Vector2(0, rows[i + 1])]),
			strip)


## Repeats `tex` (full width) from `low` up to `high`. Every other copy is mirrored top to bottom,
## so copies always meet along matching edges, even if the picture doesn't tile perfectly.
func _draw_tiles(tex: Texture2D, low: float, high: float) -> void:
	var tile: Vector2 = Vector2(_width, _width * tex.get_size().y / tex.get_size().x)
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


## Two or three pictures beside the trail per stop, always in the same places for the same child.
func _draw_decorations() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	for step: int in range(maxi(0, _first - 1), _last + 2):
		var land: Dictionary = PathScenery.land_at(maxi(0, step))
		var decor: Array = land["decor"]
		rng.seed = hash([_path.path_seed, step, "decor"])
		var trail_x: float = _trail_x(step)
		var base_y: float = stop_point(step).y
		for i: int in 3:
			# The painted pictures leave a margin around the subject, so their box is a bit bigger.
			var pic_size: float = rng.randf_range(80.0, 124.0) * _SCALE
			var y: float = base_y + rng.randf_range(-0.5, 0.5) * _SPACING
			var left: bool = rng.randf() < 0.5
			var low: float = pic_size * 0.45
			var high: float = trail_x - 110.0 * _SCALE - pic_size * 0.4
			if not left:
				low = trail_x + 110.0 * _SCALE + pic_size * 0.4
				high = _width - pic_size * 0.45
			var id: String = str(decor[rng.randi_range(0, decor.size() - 1)])
			if high <= low:
				continue
			var center: Vector2 = Vector2(rng.randf_range(low, high), y)
			var phase: float = rng.randf() * TAU
			var motion: Transform2D = _decor_motion(id, center, pic_size, _time + phase)
			draw_set_transform_matrix(motion)
			Art.draw_fit(self, Art.path_art(id), center, pic_size, Color(1, 1, 1, _decor_alpha(id, _time + phase)))
			draw_set_transform_matrix(Transform2D.IDENTITY)


## Each decoration's small idle movement (a transform around its own pivot), so the path feels
## alive: plants sway from their base, animals waddle or walk, things in the sky float. Slow and
## small on purpose: it is scenery beside the trail, not something to tap.
func _decor_motion(id: String, center: Vector2, pic_size: float, t: float) -> Transform2D:
	var base: Vector2 = center + Vector2(0, pic_size * 0.4)  # bottom middle: plants and animals stand there
	match id:
		"D-54_butterfly":
			# Wanders in a loop and flaps (its width squeezes fast).
			var wander: Vector2 = Vector2(sin(t * 0.7) * 22.0, sin(t * 1.3) * 12.0) * _SCALE
			return _around(center, 0.0, Vector2(0.7 + 0.3 * absf(sin(t * 9.0)), 1.0), wander)
		"D-62_crab":
			return _around(base, sin(t * 6.0) * 0.06, Vector2.ONE, Vector2(sin(t * 0.9) * 18.0 * _SCALE, 0))
		"D-68_penguin":
			return _around(base, sin(t * 4.0) * 0.1, Vector2.ONE, Vector2.ZERO)
		"D-58_bear_cub", "D-59_owl_stump", "D-65_snowman":
			# Breathing.
			return _around(base, 0.0, Vector2(1.0, 1.0 + sin(t * 1.8) * 0.035), Vector2.ZERO)
		"D-63_wave_splash", "D-64_fish_rock_pool":
			var swell: float = 1.0 + sin(t * 1.6) * 0.06
			return _around(base, 0.0, Vector2(swell, swell), Vector2.ZERO)
		"D-66_snowflake":
			return _around(center, t * 0.5, Vector2.ONE, Vector2(sin(t * 0.8) * 10.0, sin(t * 0.5) * 8.0) * _SCALE)
		"D-70_star":
			var twinkle: float = 1.0 + sin(t * 2.4) * 0.12
			return _around(center, sin(t * 0.6) * 0.15, Vector2(twinkle, twinkle), Vector2.ZERO)
		"D-71_rocket", "D-69_ringed_planet", "D-72_earth":
			return _around(center, sin(t * 0.9) * 0.05, Vector2.ONE, Vector2(0, sin(t * 1.4) * 8.0 * _SCALE))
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


## The trail: the land's painted strip laid along the curve (it changes with the land).
func _draw_trail() -> void:
	var points: PackedVector2Array = _trail.tessellate(5, 3.0)
	if points.size() < 2:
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
	if points.size() < 2:
		return
	var half: float = _TRAIL_WIDTH * _SCALE * 0.5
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
	var point: Vector2 = stop_point(step)
	var radius: float = _stop_radius(step)
	var game: Dictionary = GameCatalog.find(_path.game_at(step))
	var icon: String = str(game["icon"])
	match _path.stop_state(step):
		Adventure.StopState.PLAYED:
			_draw_stop_art("D-22_stop_finished", point, radius, _FINISHED_FILL)
			PathPieces.draw_icon(self, icon, point, radius * 1.3)
			PathPieces.draw_art(self, "D-23_badge_done", point + Vector2(radius * 0.72, -radius * 0.72), radius * 0.95)
		Adventure.StopState.CURRENT:
			var pulse: float = 1.0 + sin(_time * 3.0) * 0.06
			_draw_stop_art("D-21_stop_current", point, radius * pulse, game["color"])
			PathPieces.draw_icon(self, icon, point, radius * 1.35 * pulse)
		Adventure.StopState.SKIPPED, Adventure.StopState.COMING_UP:
			_draw_stop_art("D-20_stop_locked", point, radius, Color.TRANSPARENT)
			PathPieces.draw_icon(self, icon, point, radius * 1.1, 0.5)
		Adventure.StopState.LOCKED:
			_draw_stop_art("D-20_stop_locked", point, radius, Color.TRANSPARENT)


## Draws a stone picture around `point`, with `fill` in its empty middle.
func _draw_stop_art(id: String, point: Vector2, radius: float, fill: Color) -> void:
	var tex: Texture2D = Art.path_art(id)
	if fill.a > 0.0:
		draw_circle(point, radius * _RING_HOLE, fill)
	var anchor: Vector2 = _STOP_ART[id][0]
	var stone_part: float = _STOP_ART[id][1]
	Art.draw_anchored(self, tex, point, anchor, radius / stone_part)
