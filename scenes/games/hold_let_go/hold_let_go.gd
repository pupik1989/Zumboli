extends RoundGame
## Hold & Let Go (stopping an action that is already going): press and hold the big button. It
## glows green while held; when it turns red, let go! Letting go too early, or holding on too long,
## ends the try gently. On higher levels it sometimes flashes yellow first: keep holding, that is
## not red. The waits are random, so they can't be counted.
## Level fields: "window" (seconds to let go after red, times the age group's pace), "hold_min" and
## "hold_max" (seconds green before red), "fake" (chance of a yellow flash first).

enum Pad { WAITING, GREEN, YELLOW, RED, DONE }

const _YELLOW_TIME: float = 0.7
const _COLORS: Dictionary[int, Color] = {
	Pad.WAITING: AppTheme.CREAM, Pad.GREEN: ShapePainter.COLORS["green"], Pad.YELLOW: ShapePainter.COLORS["yellow"],
	Pad.RED: ShapePainter.COLORS["red"], Pad.DONE: AppTheme.CREAM,
}
## Each signal also has its own symbol, so it never depends on telling the colours apart.
const _SYMBOLS: Dictionary[int, HoldPad.Symbol] = {
	Pad.GREEN: HoldPad.Symbol.PRESS, Pad.YELLOW: HoldPad.Symbol.WAIT, Pad.RED: HoldPad.Symbol.LET_GO,
}

var _pad: HoldPad
var _state: Pad = Pad.WAITING
var _red_ms: int = 0
var _params: Dictionary = {}
## Bumped on every press, so timers of an earlier press do nothing.
var _press_token: int = 0
var _demo_mode: bool = false


## The big round button, flat like the app's other buttons: a round face with a rim, on a lip it
## sinks into while held. At rest it is cream with the rim in the area's colour, so green, yellow and
## red (the signals) are the only full colours it ever shows. Reports press and release.
class HoldPad extends Control:
	signal down
	signal up

	## The signal's symbol: arrow down (keep pressing), three dots (wait), arrow up on a stop-sign
	## shape (let go).
	enum Symbol { NONE, PRESS, WAIT, LET_GO }

	## How far the face stands above its lip, as a part of its radius: up, and held down.
	const LIP_UP: float = 0.13
	const LIP_DOWN: float = 0.03
	## The symbol's badge, as parts of the radius: how far above the middle (on the top edge, where
	## the finger holding the button does not cover it) and how big.
	const BADGE_UP: float = 0.88
	const BADGE_RADIUS: float = 0.27

	var color: Color = AppTheme.CREAM
	## The rim and lip at rest (the area's colour).
	var accent: Color = AppTheme.INK
	## Showing a signal: the rim and lip are a darker shade of `color`.
	var signalling: bool = false
	var symbol: Symbol = Symbol.NONE
	var icon: Texture2D
	var held: bool = false
	var _time: float = 0.0

	func _init() -> void:
		# Placed by `position` before it is in the tree: never mirrored by a right-to-left layout.
		layout_direction = Control.LAYOUT_DIRECTION_LTR
		mouse_filter = Control.MOUSE_FILTER_STOP

	func _gui_input(event: InputEvent) -> void:
		var press: InputEventMouseButton = event as InputEventMouseButton
		if press == null or press.button_index != MOUSE_BUTTON_LEFT:
			return
		accept_event()
		if press.pressed and not held:
			held = true
			queue_redraw()
			down.emit()
		elif not press.pressed and held:
			held = false
			queue_redraw()
			up.emit()

	func _process(delta: float) -> void:
		_time += delta
		queue_redraw()

	## Waiting: the button breathes gently, inviting a press. Held: soft rings ripple outwards.
	func _draw() -> void:
		var radius: float = minf(size.x, size.y) * 0.42 * (1.0 if held else 1.0 + sin(_time * 2.2) * 0.02)
		var rim: Color = color.darkened(0.28) if signalling else accent
		var ground: Vector2 = size / 2.0 + Vector2(0, radius * LIP_UP / 2.0)
		var center: Vector2 = ground - Vector2(0, radius * (LIP_DOWN if held else LIP_UP))
		if held:
			for k: int in 2:
				var age: float = fmod(_time * 0.8 + float(k) * 0.5, 1.0)
				draw_arc(ground, radius * (1.02 + age * 0.15), 0.0, TAU, 64, Color(color, 0.5 * (1.0 - age)), 6.0, true)
		draw_circle(ground + Vector2(0, radius * 0.05), radius * 1.02, Color(0, 0, 0, 0.1), true, -1.0, true)
		draw_circle(ground, radius, rim.darkened(0.18), true, -1.0, true)
		draw_circle(center, radius, rim, true, -1.0, true)
		draw_circle(center, radius * 0.9, color, true, -1.0, true)
		if icon != null:
			Art.draw_fit(self, icon, center, radius * 1.15)
		if symbol != Symbol.NONE:
			_draw_badge(center - Vector2(0, radius * BADGE_UP), radius * BADGE_RADIUS, rim)

	func _draw_badge(at: Vector2, radius: float, rim: Color) -> void:
		if symbol == Symbol.LET_GO:
			_draw_octagon(at, radius * 1.18, rim)
			_draw_octagon(at, radius * 0.98, AppTheme.CREAM)
		else:
			draw_circle(at, radius, rim, true, -1.0, true)
			draw_circle(at, radius * 0.82, AppTheme.CREAM, true, -1.0, true)
		match symbol:
			Symbol.PRESS:
				_draw_arrow(at, radius * 0.52, 1.0)
			Symbol.LET_GO:
				_draw_arrow(at, radius * 0.62, -1.0)
			Symbol.WAIT:
				for k: int in 3:
					draw_circle(at + Vector2(float(k - 1) * radius * 0.45, 0), radius * 0.16, AppTheme.INK, true, -1.0, true)

	func _draw_octagon(at: Vector2, radius: float, fill: Color) -> void:
		var points: PackedVector2Array = PackedVector2Array()
		for k: int in 8:
			points.append(at + Vector2.from_angle(TAU * (float(k) + 0.5) / 8.0) * radius)
		draw_colored_polygon(points, fill)
		points.append(points[0])
		draw_polyline(points, fill, 2.0, true)

	## An arrow `reach` long each way from `at`, pointing down (`way` 1) or up (-1).
	func _draw_arrow(at: Vector2, reach: float, way: float) -> void:
		var tip: Vector2 = at + Vector2(0, reach * way)
		var thick: float = reach * 0.42
		draw_line(at - Vector2(0, reach * way), tip, AppTheme.INK, thick, true)
		for side: float in [-1.0, 1.0]:
			draw_line(tip, tip + Vector2(side, -way) * reach * 0.8, AppTheme.INK, thick, true)
			draw_circle(tip + Vector2(side, -way) * reach * 0.8, thick / 2.0, AppTheme.INK, true, -1.0, true)
		draw_circle(tip, thick / 2.0, AppTheme.INK, true, -1.0, true)
		draw_circle(at - Vector2(0, reach * way), thick / 2.0, AppTheme.INK, true, -1.0, true)


func _rule_text() -> String:
	return Loc.t("Hold the button. Let go on red!")


func _begin_trial(params: Dictionary) -> void:
	_params = params
	_make_pad()
	_set_pad(Pad.WAITING)
	prompt_label.text = Loc.t("Press and hold!")


func _make_pad() -> void:
	_clear_field()
	_pad = HoldPad.new()
	var side: float = minf(field.size.x, field.size.y) * 0.8
	_pad.size = Vector2(side, side)
	_pad.position = (field.size - _pad.size) / 2.0
	var hand: Texture2D = Art.ui_art("L-03_hand")
	_pad.icon = hand if hand != null else AvatarView.texture_for("270b")
	_pad.accent = area_color()
	_pad.down.connect(_on_down)
	_pad.up.connect(_on_up)
	field.add_child(_pad)


func _set_pad(state: Pad) -> void:
	_state = state
	if _pad != null:
		_pad.color = _COLORS[state]
		_pad.signalling = state != Pad.WAITING and state != Pad.DONE
		_pad.symbol = _SYMBOLS.get(state, HoldPad.Symbol.NONE)
		_pad.queue_redraw()


func _on_down() -> void:
	if (not is_playing() and not _demo_mode) or _state != Pad.WAITING:
		return
	_press_token += 1
	var token: int = _press_token
	_set_pad(Pad.GREEN)
	prompt_label.text = Loc.t("Hold… hold…")
	var hold: float = _rng.randf_range(float(_params["hold_min"]), float(_params["hold_max"]))
	if _rng.randf() < float(_params.get("fake", 0.0)):
		var at: float = _rng.randf_range(0.4, maxf(0.5, hold - _YELLOW_TIME - 0.4))
		await _wait(at)
		if token != _press_token or _state != Pad.GREEN:
			return
		_set_pad(Pad.YELLOW)
		_play_note(2)
		await _wait(_YELLOW_TIME)
		if token != _press_token or _state != Pad.YELLOW:
			return
		_set_pad(Pad.GREEN)
		hold -= at + _YELLOW_TIME
	await _wait(maxf(0.3, hold))
	if token != _press_token or _state != Pad.GREEN:
		return
	_set_pad(Pad.RED)
	_red_ms = Time.get_ticks_msec()
	prompt_label.text = Loc.t("Let go!")
	_play_fx(_tones.low_drum())
	await _wait(float(_params["window"]) * _pace)
	if token != _press_token or _state != Pad.RED:
		return
	# Still holding: too long this time.
	_set_pad(Pad.DONE)
	_count_error("heldTooLong")
	_answer(false)


func _on_up() -> void:
	if not is_playing() and not _demo_mode:
		return
	match _state:
		Pad.RED:
			var rt: float = float(Time.get_ticks_msec() - _red_ms)
			_set_pad(Pad.DONE)
			_answer(true, false, rt)
		Pad.GREEN, Pad.YELLOW:
			_count_error("letGoOnYellow" if _state == Pad.YELLOW else "letGoEarly")
			_set_pad(Pad.DONE)
			prompt_label.text = Loc.t("Wait for red!")
			_answer(false)


func _summary_text() -> String:
	return Loc.plural(_correct, "You let go in time 1 time!", "You let go in time %d times!") if _correct > 0 else Loc.t("Let's play again!")


func _run_demo() -> void:
	_params = {"hold_min": 1.6, "hold_max": 1.6, "window": 3.0, "fake": 0.0}
	_make_pad()
	_set_pad(Pad.WAITING)
	prompt_label.text = Loc.t("Press and hold!")
	_say(_rule_text())
	var center: Vector2 = _center_in_self(_pad)
	await _pointer.point_at(center)
	_set_pad(Pad.GREEN)
	_pad.held = true
	prompt_label.text = Loc.t("Hold… hold…")
	await _demo_wait(1.6)
	_set_pad(Pad.RED)
	_play_fx(_tones.low_drum())
	prompt_label.text = Loc.t("Let go!")
	await _demo_wait(0.5)
	_pad.held = false
	_pointer.hide()
	_set_pad(Pad.DONE)
	_play_fx(_tones.success_chime())
	await _demo_wait(0.8)
	await _until_said()
	_clear_field()
	_pad = null
