class_name ProgressDots
extends Control
## The games' progress in the top bar (the calm storybook look): a row of slim rounded bars in the
## game's area colour, one per step of the session. A bar is faint until its step is done, then full
## colour; Memory also marks a tried step, half strength. Same look in every game.
## Use: set `area_color`, `setup(count)` when a session starts, then `show_fraction(done / total)` as
## it goes, or `mark(i, state)` for one bar. `steps_for(total, rounds)` picks how many bars a session
## gets. The bars are as wide as fit the width the bar gives (12 to 28 px), so they never push the
## top bar's buttons aside.

## Bar states.
const EMPTY: int = 0
const DONE: int = 1
const TRIED: int = 2
## At most this many bars: a longer session gets one bar per round.
const MAX_DOTS: int = 12
const _GAP: float = 8.0
const _HEIGHT: float = 8.0
const _MIN_WIDTH: float = 12.0
const _MAX_WIDTH: float = 28.0
## How strong the area colour is per state (EMPTY, DONE, TRIED).
const _ALPHAS: Array[float] = [0.22, 1.0, 0.55]

## The game's area colour (MiniGame.area_color()).
var area_color: Color = AppTheme.INK:
	set(value):
		area_color = value
		queue_redraw()

var _states: Array[int] = []
## Each bar's size (1 = normal; a filled bar grows a little for a moment).
var _scales: Array[float] = []


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_FILL
	custom_minimum_size = Vector2(0, 54)


func _ready() -> void:
	resized.connect(queue_redraw)


## How many bars a session gets: one per step when `total_steps` fits, otherwise one per round
## (or, without rounds, groups of steps), never more than MAX_DOTS.
static func steps_for(total_steps: int, rounds: int = 0) -> int:
	if total_steps <= MAX_DOTS:
		return maxi(1, total_steps)
	if rounds > 0 and rounds <= MAX_DOTS:
		return rounds
	return clampi(ceili(float(total_steps) / ceilf(float(total_steps) / 10.0)), 1, MAX_DOTS)


## A new row of `count` empty bars.
func setup(count: int) -> void:
	_states.clear()
	_scales.clear()
	for i: int in maxi(0, count):
		_states.append(EMPTY)
		_scales.append(1.0)
	queue_redraw()


func count() -> int:
	return _states.size()


## Bar `index` shows `state` (EMPTY, DONE or TRIED); a newly filled bar grows for a moment.
func mark(index: int, state: int) -> void:
	if index < 0 or index >= _states.size():
		return
	_paint(index, state, true)


## The first bars up to `fraction` (0..1) of the session are done, the rest empty. A bar already
## marked TRIED stays so.
func show_fraction(fraction: float) -> void:
	var filled: int = int(floorf(clampf(fraction, 0.0, 1.0) * float(_states.size()) + 0.001))
	for i: int in _states.size():
		if i < filled:
			if _states[i] == EMPTY:
				_paint(i, DONE, true)
		elif _states[i] != EMPTY:
			_paint(i, EMPTY, false)


## The colour a bar in `state` is drawn in.
func bar_color(state: int) -> Color:
	var c: Color = area_color
	c.a = _ALPHAS[clampi(state, 0, _ALPHAS.size() - 1)]
	return c


## The bars as drawn (at normal size), in step order. They fill in reading order: from the right in Hebrew.
func bar_rects() -> Array[Rect2]:
	var rects: Array[Rect2] = []
	var n: int = _states.size()
	if n == 0:
		return rects
	var w: float = clampf(floorf((size.x - _GAP * float(n - 1)) / float(n)), _MIN_WIDTH, _MAX_WIDTH)
	var total: float = w * float(n) + _GAP * float(n - 1)
	var left: float = (size.x - total) / 2.0
	var top: float = (size.y - _HEIGHT) / 2.0
	for i: int in n:
		var slot: int = n - 1 - i if is_layout_rtl() else i
		rects.append(Rect2(left + float(slot) * (w + _GAP), top, w, _HEIGHT))
	return rects


func _paint(index: int, state: int, animate: bool) -> void:
	if _states[index] == state:
		return
	_states[index] = state
	queue_redraw()
	if animate and state != EMPTY and is_inside_tree():
		var tween: Tween = create_tween()
		tween.tween_method(_set_scale.bind(index), 1.0, 1.25, 0.1).set_trans(Tween.TRANS_SINE)
		tween.tween_method(_set_scale.bind(index), 1.25, 1.0, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _set_scale(value: float, index: int) -> void:
	if index < _scales.size():
		_scales[index] = value
		queue_redraw()


func _draw() -> void:
	var rects: Array[Rect2] = bar_rects()
	for i: int in rects.size():
		var rect: Rect2 = rects[i]
		var grow: float = _scales[i] if i < _scales.size() else 1.0
		var drawn: Rect2 = Rect2(rect.get_center() - rect.size * grow / 2.0, rect.size * grow)
		var box: StyleBoxFlat = StyleBoxFlat.new()
		box.bg_color = bar_color(_states[i])
		box.set_corner_radius_all(int(drawn.size.y / 2.0))
		box.anti_aliasing = true
		draw_style_box(box, drawn)
