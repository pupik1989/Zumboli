class_name PageLife
extends RefCounted
## Small things moving over the painted pages (the shader moves their water and leaves): smoke from
## chimneys, flickering windows and lamps, and by land: butterflies, seeds and birds (meadow),
## sunbeams and fireflies (forest), gulls and sea glints (beach), snow (snow), embers and warm air
## (volcano, desert), soap bubbles (candy), twinkles and shooting stars (space). The joins between
## pages live too. Each page has its own timing, so pages never move in step.

const _SMOKE: Color = Color(0.96, 0.96, 0.98)
const _LAMP: Color = Color(1.0, 0.78, 0.38)
const _FIREFLY: Color = Color(0.92, 1.0, 0.55)

var _canvas: CanvasItem
var _layout: PathLayout
var _seed: int = 0
## The part of the map on the screen; nothing further off than _REACH is drawn.
var _shown: Rect2 = Rect2()
## Things drift this far out of their page (part of its height).
const _DRIFT_OUT: float = 0.4
## Half the size of the biggest thing here (the dragon), in units.
const _REACH: float = 110.0


## Draws every page's life onto `canvas` (the path control): `layout` says where the pages are,
## `path_seed` keeps each page's things in their own fixed places, `time` moves them, and
## `shown` is the part of `canvas` on the screen: what is out of sight is skipped.
static func draw(canvas: CanvasItem, layout: PathLayout, path_seed: int, time: float, shown: Rect2) -> void:
	var life: PageLife = PageLife.new()
	life._canvas = canvas
	life._layout = layout
	life._seed = path_seed
	life._shown = shown
	life._draw_page_life(time)


## The pages whose life can reach the part `shown` of the map.
static func pages_near(layout: PathLayout, shown: Rect2) -> Array[int]:
	var near: Array[int] = []
	var above: float = layout.page_size.y * (_DRIFT_OUT + PathLayout.SEAM_GAP)
	var below: float = layout.page_size.y * _DRIFT_OUT
	for page: int in layout.pages:
		var rect: Rect2 = layout.page_rect(page)
		if rect.position.y - above < shown.end.y and rect.end.y + below > shown.position.y:
			near.append(page)
	return near


## Whether something at `at` can be seen (for the many small things: a page is taller than the screen).
func _seen(at: Vector2, unit: float) -> bool:
	return at.y > _shown.position.y - _REACH * unit and at.y < _shown.end.y + _REACH * unit


func _draw_page_life(time: float) -> void:
	for page: int in pages_near(_layout, _shown):
		var rect: Rect2 = _life_rect(page)
		var entry: Dictionary = _layout.page_entry(page)
		var unit: float = rect.size.x / 720.0
		var t: float = time + page * 3.7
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
		if not _seen(at, unit):
			continue
		var radius: float = (7.0 + k * 22.0) * unit
		var alpha: float = 0.5 * sin(k * PI)
		_canvas.draw_circle(at, radius * 1.5, Color(_SMOKE, alpha * 0.35))
		_canvas.draw_circle(at, radius, Color(_SMOKE, alpha))


## A warm glow on a window or lamp that breathes and now and then flickers.
func _draw_lamp(at: Vector2, unit: float, t: float) -> void:
	if not _seen(at, unit):
		return
	var flicker: float = 0.75 + 0.15 * sin(t * 2.1) + 0.1 * sin(t * 13.0) * sin(t * 2.9)
	_canvas.draw_circle(at, 34.0 * unit, Color(_LAMP, 0.09 * flicker))
	_canvas.draw_circle(at, 20.0 * unit, Color(_LAMP, 0.16 * flicker))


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
		_canvas.draw_polygon(
			PackedVector2Array([source - across * width * 0.3, source + across * width * 0.3,
				far + across * width, far - across * width]),
			PackedColorArray([Color(1, 0.95, 0.7, alpha), Color(1, 0.95, 0.7, alpha),
				Color(1, 0.95, 0.7, 0.0), Color(1, 0.95, 0.7, 0.0)]))


## A random but fixed spot on a page's sides (not on the path in the middle).
func _side_spot(rng: RandomNumberGenerator) -> Vector2:
	var x: float = rng.randf_range(0.04, 0.3)
	if rng.randf() < 0.5:
		x = 1.0 - x
	# The painted join above a page lives too.
	return Vector2(x, rng.randf_range(-PathLayout.SEAM_GAP * 0.9, 0.92))


## Where page `page`'s life moves: the page, and the join above it too.
func _life_rect(page: int) -> Rect2:
	var rect: Rect2 = _layout.page_rect(page)
	if page < _layout.pages - 1:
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
		if not _seen(home + wander, unit):
			continue
		_canvas.draw_set_transform(home + wander, sin(t * 0.45 + phase) * 0.3, Vector2(flap, 1.0))
		Art.draw_fit(_canvas, tex, Vector2.ZERO, 58.0 * unit)
		_canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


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
		if not _seen(at, unit):
			continue
		var alpha: float = 0.8 * sin(k * PI)
		_canvas.draw_circle(at, 4.0 * unit, Color(1, 1, 1, alpha))
		_canvas.draw_circle(at, 8.0 * unit, Color(1, 1, 1, alpha * 0.25))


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
		if not _seen(at, unit):
			continue
		if color.s < 0.1:
			# White flakes get a soft blue shadow, so they show over the white snow.
			_canvas.draw_circle(at + Vector2(1.5, 2.5) * unit, size * 1.15, Color(0.35, 0.48, 0.7, alpha * 0.45))
		_canvas.draw_circle(at, size * 2.2, Color(color, alpha * 0.2))
		_canvas.draw_circle(at, size, Color(color, alpha * 0.85))


## Stars twinkling here and there (space), or glints on sea and snow.
func _draw_twinkles(page: int, unit: float, t: float, count: int = 14) -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash([_seed, page, "twinkles"])
	for i: int in count:
		var at: Vector2 = _layout.page_point(page, _side_spot(rng))
		var phase: float = rng.randf() * TAU
		var shine: float = clampf(sin(t * 1.8 + phase) * 1.6 - 0.4, 0.0, 1.0)
		if not _seen(at, unit):
			continue
		var arm: float = 20.0 * unit * shine
		_canvas.draw_line(at - Vector2(arm, 0), at + Vector2(arm, 0), Color(1, 1, 0.9, shine), 2.0 * unit)
		_canvas.draw_line(at - Vector2(0, arm), at + Vector2(0, arm), Color(1, 1, 0.9, shine), 2.0 * unit)
		_canvas.draw_circle(at, 3.0 * unit, Color(1, 1, 1, shine))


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
		_canvas.draw_set_transform(at, sin(k * 9.0 + i) * 0.12, Vector2(-1.0 if leftwards else 1.0, flap))
		Art.draw_fit(_canvas, tex, Vector2.ZERO, box * unit)
		_canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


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
	_canvas.draw_set_transform(at, sin(t * 0.6 + page) * 0.12, Vector2.ONE)
	Art.draw_fit(_canvas, tex, Vector2.ZERO, box * unit)
	_canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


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
		_canvas.draw_set_transform(at, k * rect.size.x / (box * 0.5), Vector2.ONE)
		Art.draw_fit(_canvas, tex, Vector2.ZERO, box)
		_canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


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
		_canvas.draw_set_transform(home + wander + buzz, sin(t * 1.4 + phase) * 0.15, Vector2(-1.0 if going_left else 1.0, 1.0))
		Art.draw_fit(_canvas, tex, Vector2.ZERO, 70.0 * unit)
		_canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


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
		if not _seen(at, unit):
			continue
		var alpha: float = clampf(sin(k * PI) * 1.5, 0.0, 1.0)
		_canvas.draw_set_transform(at, swing * 0.8 + t * 0.4, Vector2(0.6 + 0.4 * cos(t * 2.3 + i), 1.0))
		Art.draw_fit(_canvas, tex, Vector2.ZERO, 40.0 * unit, Color(1, 1, 1, alpha))
		_canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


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
		_canvas.draw_set_transform(at, t * (0.6 + i * 0.07), Vector2.ONE)
		Art.draw_fit(_canvas, tex, Vector2.ZERO, rng.randf_range(26.0, 40.0) * unit, Color(1, 1, 1, alpha))
		_canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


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
		_canvas.draw_set_transform(pos, (k - 0.5) * 1.6 * side, Vector2(side, 1.0))
		Art.draw_fit(_canvas, tex, Vector2.ZERO, 60.0 * unit)
		_canvas.draw_set_transform_matrix(Transform2D.IDENTITY)
	# Rings spreading where the fish left and where it came back.
	for ring: int in 2:
		var since_ring: float = since - (0.0 if ring == 0 else jump)
		if since_ring < 0.0 or since_ring > 1.2:
			continue
		var k: float = since_ring / 1.2
		var centre: Vector2 = start + Vector2(reach if ring == 1 else 0.0, 0.0)
		_canvas.draw_set_transform(centre, 0.0, Vector2(1.0, 0.45))
		_canvas.draw_arc(Vector2.ZERO, (8.0 + k * 34.0) * unit, 0.0, TAU, 28, Color(1, 1, 1, 0.75 * (1.0 - k)), 3.0 * unit, true)
		_canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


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
			_canvas.draw_circle(centre, radius, Color(1.0, 0.55, 0.12, 0.9))
			_canvas.draw_circle(centre + Vector2(-radius * 0.3, -radius * 0.3), radius * 0.35, Color(1.0, 0.92, 0.5, 0.9))
		else:
			var pop: float = (k - 0.75) / 0.25
			_canvas.draw_arc(centre, (14.0 + pop * 16.0) * unit, 0.0, TAU, 20, Color(1.0, 0.75, 0.3, 1.0 - pop), 3.0 * unit, true)
			_canvas.draw_circle(centre + Vector2(0, -pop * 30.0 * unit), 3.5 * unit, Color(1.0, 0.85, 0.4, 1.0 - pop))


## Wavy warm air rising off hot ground (volcano, desert): faint ripples that rise and fade.
func _draw_heat(page: int, unit: float, t: float) -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash([_seed, page, "heat"])
	for i: int in 5:
		var home: Vector2 = _layout.page_point(page, _side_spot(rng))
		var k: float = fmod(t * 0.25 + rng.randf(), 1.0)
		if not _seen(home, unit):
			continue
		var alpha: float = 0.22 * sin(k * PI)
		var points: PackedVector2Array = PackedVector2Array()
		for j: int in 9:
			var dy: float = -k * 70.0 - j * 7.0
			points.append(home + Vector2(sin(j * 0.9 + t * 4.0) * 7.0, dy) * unit)
		_canvas.draw_polyline(points, Color(1, 0.95, 0.85, alpha), 3.0 * unit, true)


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
		if not _seen(at, unit):
			continue
		var alpha: float = sin(k * PI)
		var tint: Color = tints[i % tints.size()]
		_canvas.draw_circle(at, radius, Color(tint, 0.14 * alpha))
		_canvas.draw_arc(at, radius, 0.0, TAU, 24, Color(tint, 0.7 * alpha), 2.0 * unit, true)
		_canvas.draw_circle(at + Vector2(-radius * 0.35, -radius * 0.35), radius * 0.2, Color(1, 1, 1, 0.8 * alpha))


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
	_canvas.draw_set_transform(at, travel.angle() + PI * 0.5 + sin(k * 18.0) * 0.06, Vector2.ONE)
	Art.draw_fit(_canvas, tex, Vector2.ZERO, 90.0 * unit)
	_canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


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
		_canvas.draw_set_transform(head, travel.angle() + (-0.3 if leftwards else 0.3), Vector2(1.0, -1.0 if leftwards else 1.0))
		Art.draw_fit(_canvas, tex, Vector2.ZERO, 170.0 * unit, Color(1, 1, 1, alpha))
		_canvas.draw_set_transform_matrix(Transform2D.IDENTITY)
		return
	_canvas.draw_line(head - travel * 0.35, head, Color(1, 1, 0.9, 0.5 * alpha), 3.0 * unit, true)
	_canvas.draw_circle(head, 4.0 * unit, Color(1, 1, 1, alpha))


## Fireflies wandering slowly and glowing on and off.
func _draw_fireflies(page: int, unit: float, t: float) -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash([_seed, page, "fireflies"])
	for i: int in 10:
		var home: Vector2 = _layout.page_point(page, _side_spot(rng))
		var phase: float = rng.randf() * TAU
		var at: Vector2 = home + Vector2(sin(t * 0.6 + phase) * 30.0, cos(t * 0.45 + phase * 1.3) * 22.0) * unit
		if not _seen(at, unit):
			continue
		var glow: float = clampf(sin(t * 1.4 + phase) * 1.4, 0.0, 1.0)
		_canvas.draw_circle(at, 14.0 * unit, Color(_FIREFLY, 0.18 * glow))
		_canvas.draw_circle(at, 4.5 * unit, Color(_FIREFLY, 0.9 * glow))
