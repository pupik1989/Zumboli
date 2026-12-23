extends RoundGame
## Tower Stack (planning ahead, like the Tower of London task): three balls sit on three poles; the
## poles hold 3, 2 and 1 balls. Make them look like the small picture at the top. Tap a pole to lift
## its top ball, then tap another pole to put it there (tap the same pole to put it back). A puzzle
## counts as right when it was done in no more than the fewest moves plus the level's "slack". After
## a few extra moves, the pole to move from next glows.
## Level fields: "moves" (fewest moves the puzzle needs), "slack".

## How high each painted pole reaches above the balls' floor, in ball radii.
const _POLE_TOPS: Array[float] = [6.7, 4.9, 3.2]
const _CAPACITY: Array[int] = [3, 2, 1]
const _BALL_COLORS: Array[Color] = [ShapePainter.COLORS["red"], ShapePainter.COLORS["green"], ShapePainter.COLORS["blue"]]
const _ART_DIR: String = "res://assets/art/planning/"
const _BALL_ART: Array[String] = ["L-31_ball_red", "L-32_ball_green", "L-33_ball_blue"]
## The painted base (L-30): where its poles stand (share of its width), where their sockets are and
## where the board's top edge is (share of its height), and the tallest pole's top.
const _BASE_POLES: Array[float] = [0.228, 0.5, 0.773]
const _BASE_SOCKET: float = 0.738
const _BASE_SPLIT: float = 0.62
const _BASE_TALL_TOP: float = 0.063

var _state: Array = [[], [], []]
var _goal: Array = [[], [], []]
var _held: int = -1
var _moves: int = 0
var _fewest: int = 0
var _slack: int = 0
## True once this puzzle's hint was counted: the glow then keeps guiding each move, but counts once.
var _hint_counted: bool = false
var _board: TowerView
var _goal_view: TowerView


## Draws three poles with their balls; reports taps by pole. `held` lifts the top ball of a pole.
## Moves are animated: a lifted ball rises and hovers, a put-down ball flies in an arc to its pole.
class TowerView extends Control:
	signal pole_tapped(pole: int)

	const _LIFT_SECONDS: float = 0.18
	const _FLY_SECONDS: float = 0.3

	var state: Array = [[], [], []]
	var held: int = -1
	var glow_pole: int = -1
	var framed: bool = false

	var base_tex: Texture2D
	var frame_tex: Texture2D
	var ball_tex: Array[Texture2D] = []
	var _time: float = 0.0
	var _lift_t: float = 1.0
	var _fly_t: float = 1.0
	var _fly_pole: int = -1
	var _fly_from: Vector2 = Vector2.ZERO

	func _init() -> void:
		layout_direction = Control.LAYOUT_DIRECTION_LTR
		base_tex = Art.texture(_ART_DIR + "L-30_tower_base.png")
		frame_tex = Art.texture(_ART_DIR + "L-34_goal_frame.png")
		for id: String in _BALL_ART:
			ball_tex.append(Art.texture(_ART_DIR + id + ".png"))

	func pole_x(pole: int) -> float:
		if base_tex != null:
			return size.x * _BASE_POLES[pole]
		return size.x * (0.2 + 0.3 * float(pole))

	func ball_radius() -> float:
		# Room above the floor for a full tall pole plus a lifted ball (about 8.5 radii).
		return minf(size.x * 0.11, floor_y() / 9.0) if base_tex != null else minf(size.x * 0.11, size.y / 9.0)

	## Where the balls sit (the poles' sockets): high enough that the painted board fits below.
	func floor_y() -> float:
		if base_tex != null:
			var h: float = size.x * base_tex.get_size().y / base_tex.get_size().x
			return size.y - (1.0 - _BASE_SOCKET) * h
		return size.y - ball_radius() * 0.6

	func ball_center(pole: int, level: int) -> Vector2:
		var r: float = ball_radius()
		return Vector2(pole_x(pole), floor_y() - r - float(level) * r * 2.05)

	## Where a lifted ball hovers, above its pole.
	func lifted_center(pole: int) -> Vector2:
		var r: float = ball_radius()
		return Vector2(pole_x(pole), floor_y() - 3.0 * r * 2.05 - r * 1.4)

	## The top ball of the held pole has just been lifted: it rises from its place.
	func lift() -> void:
		_lift_t = 0.0

	## The top ball of `pole` has just been put there from `from`: it flies there in an arc.
	func land(pole: int, from: Vector2) -> void:
		_fly_pole = pole
		_fly_from = from
		_fly_t = 0.0

	func _process(delta: float) -> void:
		_time += delta
		var moving: bool = _lift_t < 1.0 or _fly_t < 1.0
		_lift_t = minf(1.0, _lift_t + delta / _LIFT_SECONDS)
		_fly_t = minf(1.0, _fly_t + delta / _FLY_SECONDS)
		if moving or held >= 0:
			queue_redraw()

	func _gui_input(event: InputEvent) -> void:
		var press: InputEventMouseButton = event as InputEventMouseButton
		if press != null and press.pressed and press.button_index == MOUSE_BUTTON_LEFT:
			accept_event()
			pole_tapped.emit(clampi(int(press.position.x / (size.x / 3.0)), 0, 2))

	func _draw() -> void:
		var r: float = ball_radius()
		if framed:
			if frame_tex == null or not Art.draw_panel(self, frame_tex, Rect2(Vector2.ZERO, size).grow(r * 0.5), 0.16):
				var box: StyleBoxFlat = StyleBoxFlat.new()
				box.bg_color = Color(1, 1, 1, 0.14)
				box.set_corner_radius_all(20)
				draw_style_box(box, Rect2(Vector2.ZERO, size))
		var base_y: float = floor_y()
		for pole: int in 3:
			if pole == glow_pole:
				var glow_top: float = base_y - float(_CAPACITY[pole]) * r * 2.05 - r * 0.5
				draw_line(Vector2(pole_x(pole), base_y), Vector2(pole_x(pole), glow_top), Color(1.0, 0.85, 0.3, 0.6), r * 0.75, true)
		if base_tex != null:
			_draw_base(base_y, r)
		else:
			draw_line(Vector2(size.x * 0.06, base_y), Vector2(size.x * 0.94, base_y), Color(0.55, 0.38, 0.25), r * 0.4, true)
		for pole: int in 3:
			var top: float = base_y - float(_CAPACITY[pole]) * r * 2.05 - r * 0.5
			if base_tex == null:
				draw_line(Vector2(pole_x(pole), base_y), Vector2(pole_x(pole), top), Color(0.65, 0.47, 0.3), r * 0.3, true)
			var balls: Array = state[pole]
			for level: int in balls.size():
				var center: Vector2 = ball_center(pole, level)
				var top_ball: bool = level == balls.size() - 1
				if pole == held and top_ball:
					var rise: float = ease(_lift_t, 0.4)
					center = center.lerp(lifted_center(pole), rise) + Vector2(0, sin(_time * 4.0) * r * 0.1 * rise)
				elif pole == _fly_pole and top_ball and _fly_t < 1.0:
					var e: float = ease(_fly_t, -1.8)
					var arc: float = sin(e * PI) * r * 1.2
					center = _fly_from.lerp(center, e) - Vector2(0, arc)
				var tex: Texture2D = ball_tex[int(balls[level])]
				if tex != null:
					Art.draw_fit(self, tex, center, r * 2.06)
				else:
					draw_circle(center, r, _BALL_COLORS[int(balls[level])])
					draw_circle(center + Vector2(-r * 0.3, -r * 0.35), r * 0.22, Color(1, 1, 1, 0.45))

	## The painted base as wide as the view, its sockets on `base_y`. The board is drawn as painted;
	## the part above it (the poles) is stretched up so the tallest pole holds three balls.
	func _draw_base(base_y: float, r: float) -> void:
		var tex_size: Vector2 = base_tex.get_size()
		var h: float = size.x * tex_size.y / tex_size.x
		var board_top: float = base_y - (_BASE_SOCKET - _BASE_SPLIT) * h
		var want: float = 3.0 * r * 2.05 + r * 0.5 - (_BASE_SOCKET - _BASE_SPLIT) * h
		var stretch: float = maxf(1.0, want / ((_BASE_SPLIT - _BASE_TALL_TOP) * h))
		var top_h: float = _BASE_SPLIT * h * stretch
		draw_texture_rect_region(base_tex, Rect2(0, board_top - top_h, size.x, top_h),
			Rect2(0, 0, tex_size.x, tex_size.y * _BASE_SPLIT))
		draw_texture_rect_region(base_tex, Rect2(0, board_top, size.x, (1.0 - _BASE_SPLIT) * h),
			Rect2(0, tex_size.y * _BASE_SPLIT, tex_size.x, tex_size.y * (1.0 - _BASE_SPLIT)))


func _rule_text() -> String:
	return Loc.t("Make it look like the little picture!")


func _begin_trial(params: Dictionary) -> void:
	_build(int(params["moves"]), true)
	_slack = int(params.get("slack", 1))
	prompt_label.text = Loc.t("Make it look like this!")


func _build(fewest: int, interactive: bool) -> void:
	_clear_field()
	_make_puzzle(fewest)
	_held = -1
	_moves = 0
	_hint_counted = false
	var goal_height: float = field.size.y * 0.3
	_goal_view = TowerView.new()
	_goal_view.framed = true
	_goal_view.state = _goal
	_goal_view.size = Vector2(minf(field.size.x * 0.5, goal_height * 1.3), goal_height)
	_goal_view.position = Vector2((field.size.x - _goal_view.size.x) / 2.0, 0)
	_goal_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	field.add_child(_goal_view)
	_board = TowerView.new()
	_board.state = _copy(_state)
	# No wider than its height allows (on a wide screen the painted board would otherwise grow huge
	# and cover the goal); centred. On a phone the field's width is the limit.
	var board_height: float = field.size.y * 0.66
	var board_width: float = minf(field.size.x, board_height * 1.15)
	_board.size = Vector2(board_width, board_height)
	_board.position = Vector2((field.size.x - board_width) / 2.0, field.size.y * 0.34)
	_board.mouse_filter = Control.MOUSE_FILTER_STOP if interactive else Control.MOUSE_FILTER_IGNORE
	_board.pole_tapped.connect(_on_pole)
	field.add_child(_board)


## A random start, and a goal exactly `fewest` moves away (found by a breadth-first search).
func _make_puzzle(fewest: int) -> void:
	for attempt: int in 20:
		_state = _random_state()
		var distances: Dictionary[String, int] = {_key(_state): 0}
		var states: Dictionary[String, Array] = {_key(_state): _state}
		var queue: Array[Array] = [_state]
		var at_distance: Array[Array] = []
		while not queue.is_empty():
			var here: Array = queue.pop_front()
			var d: int = distances[_key(here)]
			if d == fewest:
				at_distance.append(here)
				continue
			for next: Array in _next_states(here):
				var k: String = _key(next)
				if not distances.has(k):
					distances[k] = d + 1
					states[k] = next
					queue.append(next)
		if not at_distance.is_empty():
			_goal = at_distance[_rng.randi() % at_distance.size()]
			_fewest = fewest
			return
	_goal = _copy(_state)
	_fewest = 0


func _random_state() -> Array:
	var state: Array = [[], [], []]
	var balls: Array = [0, 1, 2]
	PicturePool.shuffle(_rng, balls)
	for ball: Variant in balls:
		var poles: Array[int] = []
		for pole: int in 3:
			if (state[pole] as Array).size() < _CAPACITY[pole]:
				poles.append(pole)
		(state[poles[_rng.randi() % poles.size()]] as Array).append(ball)
	return state


func _next_states(state: Array) -> Array[Array]:
	var out: Array[Array] = []
	for from: int in 3:
		if (state[from] as Array).is_empty():
			continue
		for to: int in 3:
			if to == from or (state[to] as Array).size() >= _CAPACITY[to]:
				continue
			var next: Array = _copy(state)
			(next[to] as Array).append((next[from] as Array).pop_back())
			out.append(next)
	return out


## The pole to move from next on a shortest way to the goal, or -1.
func _next_move_from(state: Array) -> int:
	var first: Dictionary[String, int] = {_key(state): -1}
	var queue: Array[Array] = [state]
	while not queue.is_empty():
		var here: Array = queue.pop_front()
		if _key(here) == _key(_goal):
			return first[_key(here)]
		for from: int in 3:
			if (here[from] as Array).is_empty():
				continue
			for to: int in 3:
				if to == from or (here[to] as Array).size() >= _CAPACITY[to]:
					continue
				var next: Array = _copy(here)
				(next[to] as Array).append((next[from] as Array).pop_back())
				var k: String = _key(next)
				if not first.has(k):
					first[k] = from if first[_key(here)] == -1 else first[_key(here)]
					queue.append(next)
	return -1


static func _key(state: Array) -> String:
	return str(state)


static func _copy(state: Array) -> Array:
	return [(state[0] as Array).duplicate(), (state[1] as Array).duplicate(), (state[2] as Array).duplicate()]


func _on_pole(pole: int) -> void:
	if not is_playing():
		return
	_move(pole)


## Lift, put down or put back, as a tap on a pole does.
func _move(pole: int) -> void:
	var state: Array = _board.state
	if _held == -1:
		if (state[pole] as Array).is_empty():
			return
		_held = pole
		_board.lift()
		_play_note(2)
	elif pole == _held:
		_board.land(pole, _board.lifted_center(pole))
		_held = -1
	elif (state[pole] as Array).size() >= _CAPACITY[pole]:
		_count_error("poleFull")
		_play_fx(_tones.try_again())
		return
	else:
		var from: Vector2 = _board.lifted_center(_held)
		(state[pole] as Array).append((state[_held] as Array).pop_back())
		_board.land(pole, from)
		_held = -1
		_moves += 1
		_play_note(4)
		_play_fx(_tones.pop())
		_board.glow_pole = -1
		_guide_leave()
		if _moves > _fewest + _slack:
			_count_error("extraMove")
		if _moves >= _fewest + _slack + 3 and _key(state) != _key(_goal):
			_board.glow_pole = _next_move_from(state)
			if not _hint_counted:
				_hint_counted = true
				_count_hint_shown()
				_guide_point(_pole_rect_global(_board.glow_pole))
	_board.held = _held
	_board.queue_redraw()
	if _held == -1 and _key(state) == _key(_goal) and is_playing():
		_play_fx(_tones.success_chime())
		await _wait(0.6)
		_answer(_moves <= _fewest + _slack, true)


## The top of a pole, where Boni lands to show it (clear of the balls on it).
func _pole_rect_global(pole: int) -> Rect2:
	var r: float = _board.ball_radius()
	var top: float = _board.floor_y() - _POLE_TOPS[pole] * r
	return Rect2(_board.get_global_rect().position + Vector2(_board.pole_x(pole) - r, top), Vector2(r * 2.0, r * 2.0))


func _run_demo() -> void:
	prompt_label.text = Loc.t("Make it look like this!")
	_say(Loc.t("Make the balls look like the little picture. Lift a ball, then put it on another pole."))
	_build(1, false)
	await _wait(0.8)
	await _until_said()
	var from: int = _next_move_from(_board.state)
	var to: int = -1
	for pole: int in 3:
		var trial: Array = _copy(_board.state)
		if pole != from and (trial[pole] as Array).size() < _CAPACITY[pole]:
			(trial[pole] as Array).append((trial[from] as Array).pop_back())
			if _key(trial) == _key(_goal):
				to = pole
	var board_origin: Vector2 = _board.get_global_rect().position - get_global_rect().position
	await _pointer.tap_at(board_origin + _board.ball_center(from, (_board.state[from] as Array).size() - 1))
	_held = from
	_board.held = from
	_board.queue_redraw()
	await _wait(0.4)
	await _pointer.tap_at(board_origin + _board.ball_center(to, 0))
	(_board.state[to] as Array).append((_board.state[from] as Array).pop_back())
	_held = -1
	_board.held = -1
	_board.queue_redraw()
	_play_fx(_tones.success_chime())
	await _wait(0.9)
	_clear_field()
