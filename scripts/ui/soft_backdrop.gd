class_name SoftBackdrop
extends Control
## Calm background: a vertical colour gradient with a few large, faint circles drifting very slowly.
## Used behind the menus and the Memory game. Decorative only; it never takes input.
## With `art_path` set and the picture there, it shows that painted background instead: still, or
## with `living` gently alive like an Adventure page (the games: only slow, small motion, and no
## creatures crossing it, so nothing behind competes with the task). The menus add `sky_life` on
## top: clouds drifting across the sky, now and then a bird flying past and a hot-air balloon
## floating by (a welcome screen may be livelier than a game).

@export var top_color: Color = Color(0.16, 0.21, 0.38)
@export var bottom_color: Color = Color(0.09, 0.11, 0.2)
@export var bubble_color: Color = Color(1, 1, 1, 0.035)
@export_range(0, 16) var bubble_count: int = 7
## A painted background (e.g. assets/art/backgrounds/B-02_memory_garden.png), drawn to cover the
## whole area (its "w…_wide" version on a screen wider than tall, if there is one); empty or
## missing means the drawn gradient and circles.
@export_file("*.png") var art_path: String = ""
## Clouds (C-70, the home island's white cloud) drift across the upper sky, a bird (D-90) flies past every so often and a hot-air
## balloon (D-84) floats slowly by, on their own layer above the painted background.
@export var sky_life: bool = false
## The painted background gently alive like an Adventure page (Art.make_living): leaves sway,
## water flows, cloud shadows drift. Used behind the games, whose pictures are set in the path's lands.
@export var living: bool = false
## The calm storybook look behind a game: the picture soft and still (SoftArt), never living and with
## no sky life. Takes precedence over `living` and `sky_life`.
@export var soft: bool = false
## With `soft`: draws the picture this much bigger, growing up from the bottom edge, so its ground
## reaches higher (Animal Sorting: Kisi stands on the grass). 1.0 = just covering the area.
@export_range(1.0, 2.0) var ground_zoom: float = 1.0
## How much white things glitter when living (snow 1.0; exactly 0.8 = candy land; most 0.4).
@export var living_glitter: float = 0.4
## False where the painted water is ice (snow), so it stays still.
@export var living_water_flows: bool = true
## Water only flows below this height (0..1 of the picture), so a blue sky above stays still.
@export var living_water_from_y: float = 0.0

var _art: Texture2D = null
var _cloud: Texture2D = null
var _bird: Texture2D = null
var _balloon: Texture2D = null
## The sky's clouds, bird and balloon: drawn on their own layer, so the living shader leaves them be.
var _sky: Control = null

var _bubbles: Array[Vector4] = []  # x, y as 0..1; z = radius share of width; w = phase
var _time: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)  # a wide or tall picture for the new shape
	if not art_path.is_empty():
		_art = Art.texture(art_path)
	if _art != null and soft:
		set_process(false)  # soft and still: nothing to animate
		return
	if _art != null and living:
		Art.make_living(self, living_water_from_y)
	if _art != null and sky_life:
		_cloud = Art.texture("res://assets/art/menu/C-70_map_cloud.png")
		_bird = Art.path_art("D-90_bird")
		_balloon = Art.path_art("D-84_balloon")
		_sky = Control.new()
		_sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_sky.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_sky.draw.connect(_draw_sky_life)
		add_child(_sky)
		_time = randf() * 60.0  # each visit starts at a different moment
		return
	if _art != null and living:
		set_process(false)  # the shader moves it: nothing to redraw
		return
	if _art != null:
		set_process(false)  # the painted picture is still: nothing to animate
		return
	for i: int in bubble_count:
		_bubbles.append(Vector4(randf(), randf(), randf_range(0.12, 0.3), randf() * TAU))


func _process(delta: float) -> void:
	_time += delta
	if _sky != null:
		_sky.queue_redraw()  # only the sky layer moves; the painting stays drawn
	else:
		queue_redraw()


func _draw() -> void:
	if soft and _art != null:
		if ground_zoom > 1.0:
			clip_contents = true
			draw_set_transform(Vector2(size.x * (1.0 - ground_zoom) / 2.0, size.y * (1.0 - ground_zoom)), 0.0, Vector2.ONE * ground_zoom)
		var drawn: bool = Art.draw_cover(self, SoftArt.background(art_path, size), size)
		draw_set_transform_matrix(Transform2D.IDENTITY)
		if drawn:
			return
	var tint: Color = Art.living_tint(true, living_glitter, living_water_flows) if living else Color.WHITE
	if Art.draw_cover(self, Art.background(art_path, size) if _art != null else null, size, tint):
		return
	var corners: PackedVector2Array = PackedVector2Array([Vector2.ZERO, Vector2(size.x, 0), size, Vector2(0, size.y)])
	draw_polygon(corners, PackedColorArray([top_color, top_color, bottom_color, bottom_color]))
	for bubble: Vector4 in _bubbles:
		# About one slow sway every 40 seconds: there, but never something to watch.
		var sway: Vector2 = Vector2(sin(_time * 0.15 + bubble.w), cos(_time * 0.11 + bubble.w)) * 30.0
		draw_circle(Vector2(bubble.x * size.x, bubble.y * size.y) + sway, bubble.z * size.x, bubble_color)


## On the sky layer: two clouds drifting very slowly across the upper sky (one crossing takes about
## a minute and a half), a bird flying past about every 25 seconds, and a hot-air balloon floating
## by about every two minutes, all upper sky, clear of the doors and pictures in the middle.
func _draw_sky_life() -> void:
	var area: Vector2 = _sky.size
	var unit: float = minf(area.x, area.y) / 720.0
	if _cloud != null:
		for k: int in 2:
			var along: float = fmod(_time / (90.0 + 30.0 * k) + 0.5 * k, 1.0)
			var at: Vector2 = Vector2(lerpf(-0.25, 1.25, along) * area.x, area.y * (0.05 + 0.07 * k))
			Art.draw_fit(_sky, _cloud, at, area.x * (0.3 - 0.06 * k), Color(1, 1, 1, 0.85))
	if _balloon != null:
		# Across in 70 seconds, then away for 50; bobbing gently.
		var k: float = fmod(_time, 120.0) / 70.0
		if k <= 1.0:
			var at: Vector2 = Vector2(lerpf(1.1, -0.1, k) * area.x, area.y * 0.2 + sin(_time * 0.8) * 12.0 * unit)
			_sky.draw_set_transform(at, sin(_time * 0.6) * 0.05, Vector2.ONE)
			Art.draw_fit(_sky, _balloon, Vector2.ZERO, 120.0 * unit)
			_sky.draw_set_transform_matrix(Transform2D.IDENTITY)
	if _bird != null:
		# Across in 8 seconds, every 25; each pass at its own height, in turn left and right.
		var pass_no: int = int(_time / 25.0)
		var k: float = fmod(_time, 25.0) / 8.0
		if k <= 1.0:
			var leftwards: bool = pass_no % 2 == 1
			var x: float = lerpf(-0.1, 1.1, k)
			var y: float = 0.1 + 0.12 * fmod(float(pass_no) * 0.618, 1.0)
			var at: Vector2 = Vector2((1.0 - x if leftwards else x) * area.x, y * area.y + sin(k * 9.0) * 20.0 * unit)
			var flap: float = 0.6 + 0.4 * absf(sin(_time * 9.0))
			_sky.draw_set_transform(at, sin(k * 9.0) * 0.1, Vector2(-1.0 if leftwards else 1.0, flap))
			Art.draw_fit(_sky, _bird, Vector2.ZERO, 70.0 * unit)
			_sky.draw_set_transform_matrix(Transform2D.IDENTITY)
