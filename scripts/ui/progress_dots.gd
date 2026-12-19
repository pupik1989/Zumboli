class_name ProgressDots
extends Control
## The games' progress in the top bar: a row of painted dots (H-10), one per step of the session.
## A dot is empty (a soft filled ring) until its step is done, then golden; Memory also marks a
## tried step with the third, blue dot. Same look in every game.
## Use: `setup(count)` when a session starts, then `show_fraction(done / total)` as it goes, or
## `mark(i, state)` for one dot. `steps_for(total, rounds)` picks how many dots a session gets.
## The dots are drawn, as big as fit the width the bar gives (26 to 54 px), so they never push the
## top bar's buttons aside.

## Dot states.
const EMPTY: int = 0
const DONE: int = 1
const TRIED: int = 2
## At most this many dots: a longer session gets one dot per round.
const MAX_DOTS: int = 12
const _GAP: float = 8.0

const _COLORS: Array[Color] = [Color(1, 1, 1, 0.25), AppTheme.GOLD, Color(0.7, 0.8, 1.0)]

## The three painted dots, cut once from H-10 and shared by every game.
static var _art: Array[Texture2D] = []

var _states: Array[int] = []
## Each dot's size (1 = normal; a filled dot hops bigger for a moment).
var _scales: Array[float] = []
## Each dot's sparkle ring (0 = none; 0..1 while it grows and fades after the dot fills).
var _rings: Array[float] = []


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_FILL
	custom_minimum_size = Vector2(0, 54)


func _ready() -> void:
	resized.connect(queue_redraw)


## How many dots a session gets: one per step when `total_steps` fits, otherwise one per round
## (or, without rounds, groups of steps), never more than MAX_DOTS.
static func steps_for(total_steps: int, rounds: int = 0) -> int:
	if total_steps <= MAX_DOTS:
		return maxi(1, total_steps)
	if rounds > 0 and rounds <= MAX_DOTS:
		return rounds
	return clampi(ceili(float(total_steps) / ceilf(float(total_steps) / 10.0)), 1, MAX_DOTS)


## A new row of `count` empty dots.
func setup(count: int) -> void:
	_cut_art()
	_states.clear()
	_scales.clear()
	_rings.clear()
	for i: int in maxi(0, count):
		_states.append(EMPTY)
		_scales.append(1.0)
		_rings.append(0.0)
	queue_redraw()


func count() -> int:
	return _states.size()


## Dot `index` shows `state` (EMPTY, DONE or TRIED); a newly filled dot hops.
func mark(index: int, state: int) -> void:
	if index < 0 or index >= _states.size():
		return
	_paint(index, state, true)


## The first dots up to `fraction` (0..1) of the session are done, the rest empty. A dot already
## marked TRIED stays so.
func show_fraction(fraction: float) -> void:
	var filled: int = int(floorf(clampf(fraction, 0.0, 1.0) * float(_states.size()) + 0.001))
	for i: int in _states.size():
		if i < filled:
			if _states[i] == EMPTY:
				_paint(i, DONE, true)
		elif _states[i] != EMPTY:
			_paint(i, EMPTY, false)


func _paint(index: int, state: int, animate: bool) -> void:
	if _states[index] == state:
		return
	_states[index] = state
	queue_redraw()
	if animate and state != EMPTY and is_inside_tree():
		var tween: Tween = create_tween()
		tween.tween_method(_set_scale.bind(index), 1.0, 1.35, 0.12).set_trans(Tween.TRANS_SINE)
		tween.tween_method(_set_scale.bind(index), 1.35, 1.0, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		# A little sparkle ring grows out of the dot and fades.
		var ring: Tween = create_tween()
		ring.tween_method(_set_ring.bind(index), 0.01, 1.0, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		ring.tween_callback(_set_ring.bind(0.0, index))


func _set_scale(value: float, index: int) -> void:
	if index < _scales.size():
		_scales[index] = value
		queue_redraw()


func _set_ring(value: float, index: int) -> void:
	if index < _rings.size():
		_rings[index] = value
		queue_redraw()


func _draw() -> void:
	var n: int = _states.size()
	if n == 0:
		return
	var side: float = clampf(floorf((size.x - _GAP * float(n - 1)) / float(n)), 14.0, minf(54.0, size.y))
	var total: float = side * float(n) + _GAP * float(n - 1)
	var x: float = (size.x - total) / 2.0 + side / 2.0
	var y: float = size.y / 2.0
	for i: int in n:
		# The row fills in reading order: from the right in Hebrew.
		var slot: int = n - 1 - i if is_layout_rtl() else i
		var center: Vector2 = Vector2(x + float(slot) * (side + _GAP), y)
		var d: float = side * _scales[i]
		if not _art.is_empty():
			Art.draw_fit(self, _art[_states[i]], center, d)
		else:
			draw_circle(center, d * 0.4, _COLORS[_states[i]], true, -1.0, true)
		var ring: float = _rings[i] if i < _rings.size() else 0.0
		if ring > 0.0:
			var ring_color: Color = _COLORS[_states[i]]
			ring_color.a = 1.0 - ring
			draw_arc(center, side * (0.45 + 0.45 * ring), 0.0, TAU, 32, ring_color, maxf(2.0, side * 0.08 * (1.0 - ring)), true)


static func _cut_art() -> void:
	if not _art.is_empty():
		return
	var tex: Texture2D = Art.memory_art("H-10_dots")
	if tex == null:
		return
	var solid: Rect2 = Art.used_region(tex)
	var third: float = solid.size.x / 3.0
	var image: Image = tex.get_image()
	if image != null and image.is_compressed():
		image.decompress()
	for i: int in 3:
		var cut: AtlasTexture = AtlasTexture.new()
		cut.atlas = tex
		cut.region = Rect2(solid.position + Vector2(third * i, 0), Vector2(third, solid.size.y))
		if image != null:
			cut.region = _tight(image, Rect2i(cut.region))
		if i == 0 and image != null:
			_art.append(_filled_ring(image.get_region(Rect2i(cut.region))))
			continue
		_art.append(cut)


## The "not done yet" dot is painted as a thin ring: its inside is filled with soft white, so it
## reads as a dot. Fills the see-through pixels reachable from the middle, inside the ring.
static func _filled_ring(ring: Image) -> Texture2D:
	ring.resize(128, maxi(1, int(128.0 * ring.get_height() / ring.get_width())), Image.INTERPOLATE_LANCZOS)
	var w: int = ring.get_width()
	var h: int = ring.get_height()
	var fill: Color = Color(1, 1, 1, 0.32)
	var seen: PackedByteArray = PackedByteArray()
	seen.resize(w * h)
	var stack: PackedInt32Array = PackedInt32Array([(h / 2) * w + w / 2])
	while not stack.is_empty():
		var p: int = stack[stack.size() - 1]
		stack.resize(stack.size() - 1)
		if seen[p] == 1:
			continue
		seen[p] = 1
		var x: int = p % w
		var y: int = p / w
		var c: Color = ring.get_pixel(x, y)
		if c.a > 0.5:
			continue  # the ring itself: the fill stops here
		ring.set_pixel(x, y, fill.blend(c) if c.a > 0.0 else fill)
		if x > 0: stack.append(p - 1)
		if x < w - 1: stack.append(p + 1)
		if y > 0: stack.append(p - w)
		if y < h - 1: stack.append(p + w)
	return ImageTexture.create_from_image(ring)


## The part of `area` in `image` that is really painted (not the empty space around a dot).
static func _tight(image: Image, area: Rect2i) -> Rect2:
	var low: Vector2i = area.end
	var high: Vector2i = area.position - Vector2i.ONE
	for y: int in range(area.position.y, area.end.y, 3):
		for x: int in range(area.position.x, area.end.x, 3):
			if image.get_pixel(x, y).a > 0.5:
				low = Vector2i(mini(low.x, x), mini(low.y, y))
				high = Vector2i(maxi(high.x, x), maxi(high.y, y))
	if high.x < low.x:
		return Rect2(area)
	return Rect2(Vector2(low), Vector2(high - low + Vector2i(3, 3)))
