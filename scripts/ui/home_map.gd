class_name HomeMap
extends Control
## The Games screen: a painted island (assets/art/menu/C-07b, or the wide C-07w on screens wider than
## tall) with one area per game family (GameCatalog.FAMILIES; tapping one opens its games). The trail
## start painted in the middle (flag and sign) is only scenery now: the Adventure path has its own door
## on the home screen, and a tap on the sign chooses nothing.
## Tapping anywhere in an area chooses it: its landmark glows, its name is said, and once the name
## has been said in full (the next screen's own voice would cut it off) `area_chosen` is emitted. A
## soft ring pulses on one landmark after another to invite a tap.
##
## The island is painted without the things that move; they are separate pictures (C-60…C-71) drawn
## on top and animated here: the rocket hovers on its pad and now and then flies up, the toy car
## drives along the road, the train shuttles along its track and puffs steam, the balloon bobs on its
## rope, music notes float up from the xylophone, the giraffe nods and peeks at the baskets, a
## butterfly flutters, clouds drift, and on wide screens a boat rocks on the sea. The chosen area
## does a bigger move (the rocket blasts off, the balloon rises, the notes burst out...).
## Most parts are also painted as short frame animations (_ANIMATED): the flame flickers, wheels
## turn, the butterfly flaps, steam billows, flags and sails wave, and the giraffe blinks.
##
## Each skill area's buddy (Googi and friends, HintGuide.BUDDIES) stands beside its name tag and
## bobs gently, a little out of step with the others; the chosen area's buddy jumps for joy, with
## real physics (Bounce): it lands with a squash, bounces lower and lower, and settles.
##
## Positions are fractions of the picture, so they stay on their spot however it is scaled; sizes are
## fractions of the island's width ("unit"). The whole picture is always shown (fitted); extra room is
## filled with the picture's own sky and sea colours. Not mirrored in Hebrew: a map is a map.

signal area_chosen(area_id: String)

## The painted trail sign: kept in the layouts (where it is), never an area. The child's picture is
## shown on its board ("board": its centre, "board_height": its height in units).
const TRAIL_SIGN: String = "trail-sign"
const _DIR: String = "res://assets/art/menu/"
## Per picture: its file, the island's box (taps outside choose nothing), the island's width as a
## share of the picture's width (sizes are measured in it), each area (landmark centre, glow radius
## in units, name tag; "pull" < 1 makes an area claim less of the map around it), and the spots the
## moving parts use.
const _LAYOUTS: Dictionary = {
	"tall": {
		"picture": "C-07b_home_island.png", "island": Rect2(0.0, 0.06, 1.0, 0.82), "unit": 1.0,
		"areas": [
			{"id": "attention", "at": Vector2(0.25, 0.215), "radius": 0.2, "tag": Vector2(0.3, 0.29), "pull": 1.0},
			{"id": "stopping", "at": Vector2(0.76, 0.22), "radius": 0.18, "tag": Vector2(0.77, 0.285), "pull": 1.0},
			{"id": "patterns", "at": Vector2(0.2, 0.43), "radius": 0.19, "tag": Vector2(0.21, 0.51), "pull": 1.0},
			{"id": "planning", "at": Vector2(0.8, 0.45), "radius": 0.18, "tag": Vector2(0.8, 0.535), "pull": 1.0},
			{"id": TRAIL_SIGN, "at": Vector2(0.49, 0.55), "radius": 0.12, "tag": Vector2(0.49, 0.615), "pull": 0.6,
				"board": Vector2(0.495, 0.54), "board_height": 0.07},
			{"id": "sorting", "at": Vector2(0.24, 0.74), "radius": 0.2, "tag": Vector2(0.28, 0.815), "pull": 1.0},
			{"id": "memory", "at": Vector2(0.77, 0.73), "radius": 0.19, "tag": Vector2(0.77, 0.81), "pull": 1.0},
			{"id": "adventures", "at": Vector2(0.5, 0.79), "radius": 0.12, "tag": Vector2(0.5, 0.855), "pull": 0.8},
		],
		"pad": Vector2(0.318, 0.241), "road": Vector2(0.776, 0.243), "road_radius": Vector2(0.17, 0.034),
		"track": [Vector2(0.03, 0.515), Vector2(0.06, 0.49), Vector2(0.13, 0.475), Vector2(0.237, 0.467),
			Vector2(0.332, 0.46), Vector2(0.4, 0.447)],
		"post": Vector2(0.815, 0.375), "balloon": Vector2(0.7, 0.33), "xylophone": Vector2(0.75, 0.705),
		"giraffe": Vector2(0.105, 0.785), "butterfly": Vector2(0.22, 0.62), "sky": Vector2(0.015, 0.06),
		"cloud_zones": [Vector2(-0.15, 1.15)], "boat": Vector2(-1, -1),
	},
	"wide": {
		"picture": "C-07w_home_island_wide.png", "island": Rect2(0.24, 0.03, 0.52, 0.9), "unit": 0.514,
		"areas": [
			{"id": "attention", "at": Vector2(0.4, 0.2), "radius": 0.2, "tag": Vector2(0.43, 0.29), "pull": 1.0},
			{"id": "stopping", "at": Vector2(0.6, 0.2), "radius": 0.18, "tag": Vector2(0.614, 0.29), "pull": 1.0},
			{"id": "patterns", "at": Vector2(0.38, 0.43), "radius": 0.19, "tag": Vector2(0.385, 0.53), "pull": 1.0},
			{"id": "planning", "at": Vector2(0.625, 0.45), "radius": 0.18, "tag": Vector2(0.621, 0.555), "pull": 1.0},
			{"id": TRAIL_SIGN, "at": Vector2(0.5, 0.56), "radius": 0.12, "tag": Vector2(0.5, 0.64), "pull": 0.6,
				"board": Vector2(0.5, 0.565), "board_height": 0.057},
			{"id": "sorting", "at": Vector2(0.39, 0.75), "radius": 0.2, "tag": Vector2(0.405, 0.845), "pull": 1.0},
			{"id": "memory", "at": Vector2(0.61, 0.75), "radius": 0.19, "tag": Vector2(0.611, 0.845), "pull": 1.0},
			{"id": "adventures", "at": Vector2(0.5, 0.79), "radius": 0.12, "tag": Vector2(0.5, 0.865), "pull": 0.8},
		],
		"pad": Vector2(0.429, 0.235), "road": Vector2(0.614, 0.236), "road_radius": Vector2(0.07, 0.042),
		"track": [Vector2(0.318, 0.54), Vector2(0.329, 0.508), Vector2(0.357, 0.489), Vector2(0.4, 0.476),
			Vector2(0.443, 0.464), Vector2(0.468, 0.445)],
		"post": Vector2(0.637, 0.37), "balloon": Vector2(0.705, 0.3), "xylophone": Vector2(0.6, 0.73),
		"giraffe": Vector2(0.325, 0.8), "butterfly": Vector2(0.39, 0.64), "sky": Vector2(0.08, 0.3),
		# Clouds stay over the open sky at the sides, never over the island.
		"cloud_zones": [Vector2(-0.06, 0.25), Vector2(0.75, 1.06)], "boat": Vector2(0.15, 0.62),
	},
}
## Sizes of the moving parts, in units (the island's width).
const _ROCKET_SIZE: float = 0.2
const _CAR_SIZE: float = 0.09
const _TRAIN_SIZE: float = 0.21
const _BALLOON_SIZE: float = 0.17
const _NOTE_SIZE: float = 0.065
const _GIRAFFE_SIZE: float = 0.22
const _BUTTERFLY_SIZE: float = 0.07
## Moving parts painted as animations: each has frames <picture>_f1…_f4.png beside its single
## picture, all on the same canvas so they line up (made with tools/cut_sprite_sheet.gd).
const _ANIMATED: Array[String] = ["C-61_map_rocket_flame", "C-62_map_train", "C-63_map_steam",
	"C-67_map_giraffe", "C-68_map_car", "C-69_map_butterfly", "C-71_map_boat", "C-72_adventures_castle"]
## Frames per second of the looping animations.
const _FLAME_FPS: float = 14.0
const _WHEEL_FPS: float = 10.0
const _BUTTERFLY_FPS: float = 12.0  # three flaps a second
const _FLAG_FPS: float = 6.0
const _SAIL_FPS: float = 4.0
const _CLOUD_SIZE: float = 0.2
const _BOAT_SIZE: float = 0.14
const _CASTLE_SIZE: float = 0.15
const _GLOW: Color = Color(1.0, 0.95, 0.7)
## The name tags' words (the calm storybook look: cream tags ringed in the area colour, ink words).
const TAG_TEXT: Color = AppTheme.INK
const _INVITE_SECONDS: float = 1.6
## The glow's length, and the least time before moving on.
const _CHOSEN_SECONDS: float = 0.45
## Never wait longer than this for the name to be said (e.g. a voice that never reports it is done).
const _MAX_WAIT_SECONDS: float = 3.0
const _TAG_FONT_SIZE: int = 30
const _ROPE: Color = Color(0.45, 0.32, 0.2)
## Which side of its name tag each buddy stands on (1 right, -1 left): the side with grass, not a
## landmark or the sea.
const _BUDDY_SIDE: Dictionary[String, int] = {
	"attention": -1, "stopping": 1, "patterns": 1, "planning": -1, "sorting": 1, "memory": 1,
}
## How far above its tag's bottom a buddy stands, in units, where the side beside the tag is busy
## (Kisi would stand on the Adventures castle).
const _BUDDY_LIFT: Dictionary[String, float] = {"sorting": 0.12}
## A buddy's size, in units (smaller on the wide island, where the name tags take more of it), and
## how far it bobs.
const _BUDDY_SIZE: float = 0.15
const _BUDDY_SIZE_WIDE: float = 0.11
const _BUDDY_BOB: float = 0.008
## How high the chosen buddy's first jump goes, in units.
const _BUDDY_JUMP: float = 0.06

var _layout: Dictionary = {}
var _texture: Texture2D
var _parts: Dictionary[String, Texture2D] = {}
## Each animated part's frames, by picture key ("C-69"); a part with any frame missing has none, and
## its single picture is drawn (and moved by code alone) instead.
var _frames: Dictionary[String, Array] = {}
var _sky: Color = Color(0.45, 0.72, 0.93)
var _sea: Color = Color(0.25, 0.6, 0.85)
## The areas shown: the layout's areas without the families that have no games yet.
var _areas: Array[Dictionary] = []
## The trail sign's layout entry (scenery: taps on it choose nothing).
var _sign: Dictionary = {}
var _time: float = 0.0
var _chosen: int = -1
var _chosen_time: float = 0.0
var _emitted: bool = false
## The chosen buddy's jump (one at a time: only the chosen area's buddy jumps).
var _bounce: Bounce = null
var _bounce_id: String = ""
var _castle_plate: bool = false
## Each area's buddy picture (cheering), by area id.
var _buddies: Dictionary[String, Texture2D] = {}
## The sky and sea colours read once per picture (reading pixels back from the GPU is slow).
static var _edge_colors: Dictionary[String, Array] = {}


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	layout_direction = Control.LAYOUT_DIRECTION_LTR
	for id: String in ["C-60_map_rocket", "C-61_map_rocket_flame", "C-62_map_train", "C-63_map_steam",
			"C-64_map_balloon", "C-65_map_note_a", "C-66_map_note_b", "C-67_map_giraffe", "C-68_map_car",
			"C-69_map_butterfly", "C-70_map_cloud", "C-71_map_boat"]:
		_parts[id.substr(0, 4)] = Art.texture(_DIR + id + ".png")
	for id: String in _ANIMATED:
		var frames: Array[Texture2D] = Art.frames(_DIR + id)
		if not frames.is_empty():
			_frames[id.substr(0, 4)] = frames
	# The Adventures castle: its picture when made, else the castle emoji on a soft plate.
	_parts["C-72"] = Art.texture(_DIR + "C-72_adventures_castle.png")
	_castle_plate = _parts["C-72"] == null
	if _castle_plate:
		_parts["C-72"] = AvatarView.texture_for("1f3f0")
	for area_id: String in HintGuide.BUDDIES:
		var tex: Texture2D = Art.texture("res://assets/art/guide/%s_cheering.png" % HintGuide.BUDDIES[area_id])
		if tex != null:
			_buddies[area_id] = tex
	resized.connect(_choose_layout)
	_choose_layout()


## The ids of the areas shown (for tests and the screen reader).
func area_ids() -> Array[String]:
	var ids: Array[String] = []
	for area: Dictionary in _areas:
		ids.append(str(area["id"]))
	return ids


## The child's picture as a round badge on the trail sign's board, breathing very gently.
func _draw_sign_avatar() -> void:
	if _sign.is_empty() or not _sign.has("board"):
		return
	var tex: Texture2D = AvatarView.texture_for(str(GameState.active_player().get("avatar", "")))
	if tex == null:
		return
	var center: Vector2 = _to_screen(_sign["board"])
	var radius: float = float(_sign["board_height"]) * _unit() * 0.72 * (1.0 + 0.03 * sin(_time * 2.0))
	draw_circle(center + Vector2(0, radius * 0.08), radius * 1.04, Color(0, 0, 0, 0.18))
	draw_circle(center, radius, Color(1.0, 0.98, 0.93))
	draw_arc(center, radius, 0.0, TAU, 48, Color(0.55, 0.36, 0.18), maxf(2.0, radius * 0.09), true)
	Art.draw_fit(self, tex, center, radius * 1.7)


## Where the child's picture sits on the trail sign's board, in this control's pixels
## (Vector2(-1, -1) without a layout).
func sign_board_center() -> Vector2:
	return Vector2(-1, -1) if _sign.is_empty() else _to_screen(_sign["board"])


## The painted trail sign's centre in this control's pixels (Vector2(-1, -1) without a layout).
func sign_center() -> Vector2:
	return Vector2(-1, -1) if _sign.is_empty() else _to_screen(_sign["at"])


## An area's landmark centre in this control's pixels (Vector2(-1, -1) when it isn't shown).
func area_center(id: String) -> Vector2:
	for area: Dictionary in _areas:
		if area["id"] == id:
			return _area_center(area)
	return Vector2(-1, -1)


## The wide island on screens wider than tall, the tall one otherwise.
func _choose_layout() -> void:
	var key: String = "wide" if size.x > size.y else "tall"
	if _layout == _LAYOUTS[key]:
		return
	_layout = _LAYOUTS[key]
	_texture = Art.texture(_DIR + str(_layout["picture"]))
	if _texture == null and key == "wide":
		_layout = _LAYOUTS["tall"]
		_texture = Art.texture(_DIR + str(_layout["picture"]))
	_areas.clear()
	_sign = {}
	for area: Dictionary in _layout["areas"]:
		if area["id"] == TRAIL_SIGN:
			_sign = area
		elif not GameCatalog.family_games(str(area["id"])).is_empty():
			_areas.append(area)
	if _texture != null:
		var picture: String = str(_layout["picture"])
		if not _edge_colors.has(picture):
			var image: Image = _texture.get_image()
			if image != null:
				if image.is_compressed():
					image.decompress()  # the island is GPU-compressed
				_edge_colors[picture] = [image.get_pixel(image.get_width() / 2, 2),
					image.get_pixel(image.get_width() / 2, image.get_height() - 3)]
		if _edge_colors.has(picture):
			_sky = _edge_colors[picture][0]
			_sea = _edge_colors[picture][1]
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	if _bounce != null:
		_bounce.step(delta)
	if _chosen >= 0 and not _emitted:
		_chosen_time += delta
		var said: bool = not Speech.is_speaking()
		if (_chosen_time >= _CHOSEN_SECONDS and said) or _chosen_time >= _MAX_WAIT_SECONDS:
			# Keeps running after this, so the buddy finishes its bounce while the next screen opens.
			_emitted = true
			area_chosen.emit(str(_areas[_chosen]["id"]))
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	var press: InputEventMouseButton = event as InputEventMouseButton
	if press == null or not press.pressed or press.button_index != MOUSE_BUTTON_LEFT or _chosen >= 0:
		return
	var index: int = area_at(press.position)
	if index < 0:
		return
	accept_event()
	_chosen = index
	_chosen_time = 0.0
	_bounce_id = str(_areas[index]["id"])
	_bounce = Bounce.new()
	_bounce.launch()


## The area at a point on this control (index into _areas), or -1 off the island (sky, sea, shore).
## Every point of the island belongs to the nearest landmark, so a whole area is one big target.
func area_at(point: Vector2) -> int:
	var rect: Rect2 = _picture_rect()
	if rect.size.x <= 0.0:
		return -1
	var frac: Vector2 = (point - rect.position) / rect.size
	if not (_layout["island"] as Rect2).has_point(frac):
		return -1
	# The trail sign is scenery: a tap on it opens nothing (rather than a neighbouring area).
	if not _sign.is_empty() and point.distance_to(_to_screen(_sign["at"])) <= _area_radius(_sign):
		return -1
	var best: int = -1
	var best_distance: float = INF
	for i: int in _areas.size():
		var distance: float = point.distance_to(_to_screen(_areas[i]["at"])) / float(_areas[i]["pull"])
		if distance < best_distance:
			best_distance = distance
			best = i
	return best


## An area's name in the app's language: the family's title.
static func area_name(area_id: String) -> String:
	return Loc.t(str(GameCatalog.find_family(area_id).get("title", "")))


## Where the picture is drawn: as large as fits, centred across; the tall island rests on the
## bottom edge (only sky shows above it), the wide one is centred.
func _picture_rect() -> Rect2:
	if _texture == null:
		return Rect2()
	var tex_size: Vector2 = _texture.get_size()
	var scale: float = minf(size.x / tex_size.x, size.y / tex_size.y)
	var drawn: Vector2 = tex_size * scale
	var top: float = size.y - drawn.y if _layout == _LAYOUTS["tall"] else (size.y - drawn.y) / 2.0
	return Rect2(Vector2((size.x - drawn.x) / 2.0, top), drawn)


## The island's width in pixels: moving parts and glows are sized in it.
func _unit() -> float:
	return _picture_rect().size.x * float(_layout["unit"])


func _to_screen(frac: Vector2) -> Vector2:
	var rect: Rect2 = _picture_rect()
	return rect.position + frac * rect.size


func _area_center(area: Dictionary) -> Vector2:
	return _to_screen(area["at"])


func _area_radius(area: Dictionary) -> float:
	return float(area["radius"]) * _unit()


## 0 → 1 over the first `seconds` after `id`'s area was chosen; 0 when another area (or none) is.
func _chosen_progress(id: String, seconds: float) -> float:
	if _chosen < 0 or str(_areas[_chosen]["id"]) != id:
		return 0.0
	return clampf(_chosen_time / seconds, 0.0, 1.0)


## A family's moving parts are shown only when its area is (it has games).
func _has_area(id: String) -> bool:
	for area: Dictionary in _areas:
		if area["id"] == id:
			return true
	return false


func _draw() -> void:
	# Sky above, sea below, for any room the picture doesn't cover.
	draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(size.x, 0), size, Vector2(0, size.y)]),
		PackedColorArray([_sky, _sky, _sea, _sea]))
	if _texture == null:
		return
	draw_texture_rect(_texture, _picture_rect(), false)
	_draw_clouds()
	_draw_boat()
	if _has_area("stopping"):
		_draw_car()
	if _has_area("patterns"):
		_draw_train()
	if _has_area("planning"):
		_draw_balloon()
	if _has_area("sorting"):
		_draw_giraffe()
		_draw_butterfly()
	if _has_area("memory"):
		_draw_notes()
	if _has_area("attention"):
		_draw_rocket()
	if _has_area("adventures"):
		_draw_castle()
	_draw_sign_avatar()
	if _chosen >= 0:
		_draw_chosen(_areas[_chosen])
	else:
		var inviting: int = int(_time / _INVITE_SECONDS) % _areas.size()
		_draw_invite(_areas[inviting], fmod(_time, _INVITE_SECONDS) / _INVITE_SECONDS)
	for area: Dictionary in _areas:
		_draw_buddy(area)
	for area: Dictionary in _areas:
		_draw_tag(area)


## Draws part `key` fitted in a square of `box` around `center`, turned by `angle` (around the
## centre), mirrored when `flip`, squeezed by `squash` (x, y).
## `frame` picks one of the part's animation frames (wrapping round); -1, or a part without frames,
## draws its single picture.
func _draw_part(key: String, center: Vector2, box: float, angle: float = 0.0, flip: bool = false,
		alpha: float = 1.0, squash: Vector2 = Vector2.ONE, frame: int = -1) -> void:
	var tex: Texture2D = _parts.get(key)
	if frame >= 0 and _frames.has(key):
		tex = _frames[key][frame % Art.FRAME_COUNT]
	if tex == null:
		return
	draw_set_transform(center, angle, Vector2(-squash.x if flip else squash.x, squash.y))
	Art.draw_fit(self, tex, Vector2.ZERO, box, Color(1, 1, 1, alpha))
	draw_set_transform_matrix(Transform2D.IDENTITY)


# --- Moving parts --------------------------------------------------------------------------------

## The rocket stands on its pad, hovering a little over a flickering flame; every 14 s it flies up
## and lands again. When Space is chosen it blasts off out of sight.
func _draw_rocket() -> void:
	var unit: float = _unit()
	var box: float = _ROCKET_SIZE * unit
	var cycle: float = fmod(_time, 14.0)
	var flight: float = sin(clampf((cycle - 11.0) / 3.0, 0.0, 1.0) * PI) * 0.22
	var blast: float = pow(_chosen_progress("attention", 1.2), 2.0) * 1.4
	var lift: float = (sin(_time * 2.0) * 0.006 + 0.012 + flight + blast) * unit
	var base: Vector2 = _to_screen(_layout["pad"]) - Vector2(0, lift)
	var power: float = 1.0 + (flight + blast) * 4.0
	# The painted frames flicker by themselves; the single picture is squashed instead.
	var flicker: float = 1.0 if _frames.has("C-61") else 0.85 + 0.15 * sin(_time * 25.0)
	_draw_part("C-61", base + Vector2(0, box * 0.06 * power), box * 0.32 * power, 0.0, false, 1.0,
		Vector2(1.0, flicker), int(_time * _FLAME_FPS * power))
	_draw_part("C-60", base - Vector2(0, box * 0.42), box, sin(_time * 1.3) * 0.02)


## The toy car drives to and fro along the front of the town's road; when Stop & Go is chosen it
## hurries.
func _draw_car() -> void:
	var rect: Rect2 = _picture_rect()
	var speed: float = 1.0 + _chosen_progress("stopping", 0.3) * 3.0
	var phase: float = fmod(_time * 0.11 * speed, 2.0)
	var going_left: bool = phase < 1.0
	var t: float = smoothstep(0.0, 1.0, phase if going_left else 2.0 - phase)
	var angle: float = lerpf(0.12 * PI, 0.88 * PI, t)
	var radius: Vector2 = (_layout["road_radius"] as Vector2) * rect.size
	var at: Vector2 = _to_screen(_layout["road"]) + Vector2(cos(angle) * radius.x, sin(angle) * radius.y)
	var box: float = _CAR_SIZE * _unit()
	var bump: float = absf(sin(_time * 9.0)) * box * (0.01 if _frames.has("C-68") else 0.03)
	_draw_part("C-68", at - Vector2(0, box * 0.3 + bump), box, 0.0, going_left, 1.0, Vector2.ONE,
		int(_time * _WHEEL_FPS * 1.2 * speed))


## The train shuttles along its track: towards the station, a stop with steam, back again. It
## bobs as it runs; when Patterns is chosen it gives a happy jump.
func _draw_train() -> void:
	var points: PackedVector2Array = PackedVector2Array()
	for frac: Vector2 in _layout["track"]:
		points.append(_to_screen(frac))
	var cycle: float = fmod(_time, 16.0)
	var along: float = 0.0
	var forward: bool = true
	var moving: bool = true
	if cycle < 5.0:
		along = smoothstep(0.0, 1.0, cycle / 5.0)
	elif cycle < 8.0:
		along = 1.0
		moving = false
	elif cycle < 13.0:
		along = 1.0 - smoothstep(0.0, 1.0, (cycle - 8.0) / 5.0)
		forward = false
	else:
		moving = false
	var box: float = _TRAIN_SIZE * _unit()
	# The train's middle runs along the track, leaving half a train at each end.
	var at: Vector2 = _point_along(points, lerpf(0.3, 0.75, along))
	var ahead: Vector2 = _point_along(points, lerpf(0.3, 0.75, along) + 0.02)
	var angle: float = (ahead - at).angle()
	var hop: float = (absf(sin(_time * 8.0)) * 0.012 if moving else 0.0) + sin(_chosen_progress("patterns", 0.5) * PI) * 0.12
	var center: Vector2 = at - Vector2(0, box * 0.2 + hop * _unit())
	# The picture's engine faces left: mirrored while it runs to the right (towards the station).
	var flip: bool = forward
	var chimney: Vector2 = Vector2(box * (0.36 if flip else -0.36), -box * 0.22).rotated(angle)
	_draw_steam(center + chimney, box, 1.6 if moving else 0.8)
	_draw_part("C-62", center, box, angle, flip, 1.0, Vector2.ONE, int(_time * _WHEEL_FPS) if moving else 0)


## The point a share `t` (0..1) of the way along `points`.
static func _point_along(points: PackedVector2Array, t: float) -> Vector2:
	var total: float = 0.0
	for i: int in range(1, points.size()):
		total += points[i - 1].distance_to(points[i])
	var goal: float = clampf(t, 0.0, 1.0) * total
	for i: int in range(1, points.size()):
		var length: float = points[i - 1].distance_to(points[i])
		if goal <= length:
			return points[i - 1].lerp(points[i], goal / maxf(length, 0.001))
		goal -= length
	return points[points.size() - 1]


## Three steam puffs rising from `from`, growing and fading; `speed` is how fast they come.
func _draw_steam(from: Vector2, box: float, speed: float) -> void:
	for k: int in 3:
		var age: float = fmod(_time * 0.45 * speed + float(k) / 3.0, 1.0)
		var at: Vector2 = from + Vector2(sin(age * 4.0 + k) * box * 0.04, -age * box * 0.55)
		# Frames: a small round puff that billows out and breaks up into wisps.
		_draw_part("C-63", at, box * (0.1 + age * 0.14), 0.0, false, (1.0 - age) * 0.85, Vector2.ONE,
			mini(int(age * Art.FRAME_COUNT), Art.FRAME_COUNT - 1))


## The balloon floats out over the lake on a rope tied to its mooring post, bobbing and swaying;
## when Planning is chosen it rises.
func _draw_balloon() -> void:
	var unit: float = _unit()
	var box: float = _BALLOON_SIZE * unit
	var post: Vector2 = _to_screen(_layout["post"])
	var rise: float = sin(_chosen_progress("planning", 0.9) * PI * 0.5) * 0.25
	var sway: float = sin(_time * 0.6) * 0.012
	var center: Vector2 = _to_screen(_layout["balloon"]) + Vector2(sway, -(sin(_time * 1.1) * 0.006 + rise)) * unit
	var basket: Vector2 = center + Vector2(0, box * 0.38)
	draw_line(post, basket, _ROPE, maxf(2.0, unit * 0.004), true)
	_draw_part("C-64", center, box, sway * 3.0)


## Music notes float up from the xylophone, swaying and fading; when Memory is chosen they burst out.
func _draw_notes() -> void:
	var unit: float = _unit()
	var from: Vector2 = _to_screen(_layout["xylophone"])
	var burst: float = _chosen_progress("memory", 0.4)
	var count: int = 5 + int(burst * 4.0)
	for k: int in count:
		var age: float = fmod(_time * (0.35 + burst * 0.6) + float(k) / float(count), 1.0)
		var x: float = sin(float(k) * 2.3) * 0.08 + sin(age * 6.0 + k) * 0.015
		var at: Vector2 = from + Vector2(x, -age * 0.24) * unit
		_draw_part("C-65" if k % 2 == 0 else "C-66", at, _NOTE_SIZE * unit, sin(age * 5.0 + k) * 0.25,
			false, sin(age * PI))


## The giraffe stands in the meadow nodding; every 9 s it leans over to peek at the baskets. When
## Animals is chosen it hops.
func _draw_giraffe() -> void:
	var unit: float = _unit()
	var box: float = _GIRAFFE_SIZE * unit
	var base: Vector2 = _to_screen(_layout["giraffe"])
	var peek: float = sin(clampf((fmod(_time, 9.0) - 6.5) / 2.0, 0.0, 1.0) * PI) * 0.14
	var angle: float = sin(_time * 1.4) * 0.025 + peek
	var hop: float = sin(_chosen_progress("sorting", 0.5) * PI) * 0.08 * unit
	# Turned around its feet, not its middle.
	var center: Vector2 = base + Vector2(0, -box * 0.45).rotated(angle) - Vector2(0, hop)
	_draw_part("C-67", center, box, angle, false, 1.0, Vector2.ONE, _giraffe_frame())


## The giraffe's frame: mostly standing still (1); a blink (2) every 4 s; every 7 s it flicks its
## ears and swings its tail (3, then 4).
func _giraffe_frame() -> int:
	if fmod(_time, 4.0) > 3.85:
		return 1
	var flick: float = fmod(_time + 2.0, 7.0)
	if flick > 6.4:
		return 2 if flick < 6.7 else 3
	return 0


## A butterfly wanders over the meadow in loops, flapping.
func _draw_butterfly() -> void:
	var unit: float = _unit()
	var at: Vector2 = _to_screen(_layout["butterfly"]) \
		+ Vector2(sin(_time * 0.45) * 0.08, sin(_time * 0.9) * 0.035) * unit
	var angle: float = sin(_time * 0.45 + 1.0) * 0.3
	# The painted frames flap by themselves; the single picture is squashed instead.
	var flap: float = 1.0 if _frames.has("C-69") else 0.55 + 0.45 * absf(sin(_time * 10.0))
	_draw_part("C-69", at, _BUTTERFLY_SIZE * unit, angle, false, 1.0, Vector2(flap, 1.0),
		int(_time * _BUTTERFLY_FPS))


## Two clouds drift slowly across their stretch of sky, fading in and out at its ends.
func _draw_clouds() -> void:
	var rect: Rect2 = _picture_rect()
	var band: Vector2 = _layout["sky"]
	var zones: Array = _layout["cloud_zones"]
	var box: float = _CLOUD_SIZE * _unit()
	for k: int in 2:
		var zone: Vector2 = zones[k % zones.size()]
		var along: float = fmod(_time * 0.012 * (1.0 + 0.4 * k) / (zone.y - zone.x) + 0.55 * k, 1.0)
		var at: Vector2 = Vector2(lerpf(zone.x, zone.y, along), lerpf(band.x, band.y, 0.3 + 0.5 * k))
		_draw_part("C-70", rect.position + at * rect.size, box * (1.0 - 0.25 * k), 0.0, false,
			0.9 * minf(1.0, sin(along * PI) * 3.0))


## On the wide island, a little sailboat rocks on the sea.
func _draw_boat() -> void:
	var spot: Vector2 = _layout["boat"]
	if spot.x < 0.0:
		return
	var unit: float = _unit()
	var at: Vector2 = _to_screen(spot) + Vector2(sin(_time * 0.2) * 0.03, sin(_time * 1.3) * 0.006) * unit
	_draw_part("C-71", at, _BOAT_SIZE * unit, sin(_time * 1.1) * 0.06, false, 1.0, Vector2.ONE,
		int(_time * _SAIL_FPS))


# --- Glows and tags ------------------------------------------------------------------------------

## A soft ring that grows and fades on the landmark (t: 0 → 1).
func _draw_invite(area: Dictionary, t: float) -> void:
	var center: Vector2 = _area_center(area)
	var radius: float = _area_radius(area) * lerpf(0.75, 1.0, t)
	var alpha: float = sin(t * PI) * 0.55
	draw_arc(center, radius, 0.0, TAU, 64, Color(_GLOW, alpha), 6.0, true)


## The Adventures castle's flags wave (it sways a little instead without its frames); when chosen,
## sparkles burst from it.
func _draw_castle() -> void:
	var area: Dictionary = {}
	for one: Dictionary in _areas:
		if one["id"] == "adventures":
			area = one
	var center: Vector2 = _area_center(area)
	var box: float = _CASTLE_SIZE * _unit()
	var chosen: float = _chosen_progress("adventures", 0.8)
	if _castle_plate:
		draw_circle(center + Vector2(0, box * 0.08), box * 0.55, Color(1.0, 0.97, 0.85, 0.75))
	var sway: float = sin(_time * 1.6) * (0.01 if _frames.has("C-72") else 0.04)
	var pop: float = 1.0 + 0.15 * sin(chosen * PI)
	_draw_part("C-72", center, box * pop, sway, false, 1.0, Vector2.ONE, int(_time * _FLAG_FPS))
	if chosen > 0.0:
		for k: int in 10:
			var angle: float = TAU * float(k) / 10.0 + 0.3
			var at: Vector2 = center + Vector2(cos(angle), sin(angle)) * box * lerpf(0.3, 1.1, chosen)
			draw_circle(at, box * 0.05 * (1.0 - chosen * 0.6), Color(1.0, 0.85, 0.3, 1.0 - chosen))


## The chosen landmark lights up: a bright fill and ring that swell for a moment.
func _draw_chosen(area: Dictionary) -> void:
	var t: float = clampf(_chosen_time / _CHOSEN_SECONDS, 0.0, 1.0)
	var center: Vector2 = _area_center(area)
	var radius: float = _area_radius(area) * (1.0 + 0.12 * sin(t * PI))
	draw_circle(center, radius, Color(_GLOW, 0.3 * (1.0 - t * 0.5)))
	draw_arc(center, radius, 0.0, TAU, 64, Color(_GLOW, 0.95), 8.0, true)


## A small rounded name tag (for parents; children choose by the pictures).
## Where an area's buddy stands (its centre in this control's pixels), or Vector2(-1, -1) when the
## area has no buddy or isn't shown. Beside the name tag, feet level with the tag's bottom.
func buddy_center(id: String) -> Vector2:
	for area: Dictionary in _areas:
		if area["id"] == id and _buddies.has(id):
			var box: Rect2 = _tag_box(area)
			var side: float = _buddy_size() * _unit()
			var x: float = box.end.x + side * 0.45 if _BUDDY_SIDE.get(id, 1) > 0 else box.position.x - side * 0.45
			return Vector2(x, box.end.y - side * 0.42 - _BUDDY_LIFT.get(id, 0.0) * _unit())
	return Vector2(-1, -1)


func _draw_buddy(area: Dictionary) -> void:
	var id: String = str(area["id"])
	var center: Vector2 = buddy_center(id)
	if center.x < 0.0:
		return
	var unit: float = _unit()
	var phase: float = float(_areas.find(area)) * 1.3
	var shape: Vector2 = buddy_scale(id)
	if _bounce_id != id:
		center.y += sin(_time * 2.2 + phase) * _BUDDY_BOB * unit
	center.y -= buddy_lift(id)
	var tex: Texture2D = _buddies[id]
	var box: float = _buddy_size() * unit
	if tex == null:
		return
	var fitted: Vector2 = tex.get_size() * (box / maxf(tex.get_size().x, tex.get_size().y))
	var drawn: Vector2 = fitted * shape
	# Squashed or stretched about its feet, so it stays standing on the ground.
	var feet: Vector2 = center + Vector2(0.0, fitted.y * 0.5)
	draw_texture_rect(tex, Rect2(feet - Vector2(drawn.x * 0.5, drawn.y), drawn), false)


## How high the chosen buddy is in its jump (pixels; 0 when standing, and for every other buddy).
func buddy_lift(id: String) -> float:
	if _bounce == null or _bounce_id != id:
		return 0.0
	return _bounce.height * _BUDDY_JUMP * _unit()


## The buddy's shape now (squashed on landing, stretched in flight; Vector2.ONE when standing).
func buddy_scale(id: String) -> Vector2:
	if _bounce == null or _bounce_id != id:
		return Vector2.ONE
	return _bounce.scale()


func _buddy_size() -> float:
	return _BUDDY_SIZE_WIDE if float(_layout.get("unit", 1.0)) < 1.0 else _BUDDY_SIZE


## An area's name tag (a pill around its name, centred on the layout's "tag" spot).
func _tag_box(area: Dictionary) -> Rect2:
	var font: Font = get_theme_default_font()
	var text: String = area_name(str(area["id"]))
	var font_size: int = roundi(_TAG_FONT_SIZE * AppFont.text_scale)
	var text_size: Vector2 = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	var center: Vector2 = _to_screen(area["tag"])
	var half_height: float = 26.0 * AppFont.text_scale
	return Rect2(center - Vector2(text_size.x / 2.0 + 18.0, half_height), Vector2(text_size.x + 36.0, half_height * 2.0))


func _draw_tag(area: Dictionary) -> void:
	var font: Font = get_theme_default_font()
	var text: String = area_name(str(area["id"]))
	var font_size: int = roundi(_TAG_FONT_SIZE * AppFont.text_scale)
	var center: Vector2 = _to_screen(area["tag"])
	var box: Rect2 = _tag_box(area)
	draw_style_box(tag_style(str(area["id"])), box)
	var baseline: float = center.y + (font.get_ascent(font_size) - font.get_descent(font_size)) / 2.0
	draw_string(font, Vector2(box.position.x + 18.0, baseline), text, HORIZONTAL_ALIGNMENT_LEFT, -1,
		font_size, TAG_TEXT)


## An area's name tag: a flat cream pill with a ring in the area's colour (GameCatalog).
static func tag_style(area_id: String) -> StyleBoxFlat:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = AppTheme.CREAM
	style.set_corner_radius_all(26)
	style.set_border_width_all(3)
	style.border_color = Color(GameCatalog.find_family(area_id).get("color", AppTheme.INK), 0.8)
	style.anti_aliasing = true
	return style
