extends RoundGame
## Maze Mouse (planning ahead): help the mouse to the cheese. Draw the way with a finger, from the
## mouse through the open paths (or tap the squares one by one); slide back to take squares away.
## When the way reaches the cheese, the mouse walks it. Going into a dead end and back is fine, but
## it is counted: a maze counts as right when no more squares off the way were tried than the level
## allows. So it pays to look first, then draw. After a few squares off the way, the next right
## square glows.
## Level fields: "columns", "rows", "allow" (squares off the way still counted as right).

const _MOUSE: String = "1f42d"
const _CHEESE: String = "1f9c0"
const _ART_DIR: String = "res://assets/art/planning/"

var _view: MazeView
var _walls: Dictionary[Vector2i, int] = {}
var _size: Vector2i = Vector2i(3, 3)
var _solution: Array[Vector2i] = []
var _path: Array[Vector2i] = []
var _off_way: int = 0
var _allow: int = 0
var _dragging: bool = false
var _walking: bool = false
## The smoothed way the mouse is running.
var _walk_curve: Curve2D


## Walls are bits per cell: which sides are closed.
const _N: int = 1
const _E: int = 2
const _S: int = 4
const _W: int = 8
const _DIRS: Dictionary[int, Vector2i] = {_N: Vector2i(0, -1), _E: Vector2i(1, 0), _S: Vector2i(0, 1), _W: Vector2i(-1, 0)}
## Seconds the demo's finger takes from one square to the next.
const _DEMO_STEP_TIME: float = 0.2
const _OPPOSITE: Dictionary[int, int] = {_N: _S, _E: _W, _S: _N, _W: _E}


## The maze's ground and hedges: pale, quiet ground, and all the walls as one leafy hedge, darker than
## the ground so the ways stand out. Drawn once per maze, behind the MazeView that moves.
class MazeGround extends Control:
	const GROUND: Color = Color("#e6efbd")
	const HEDGE: Color = Color("#4f9a3f")
	const HEDGE_EDGE: Color = Color("#346b2c")
	const HEDGE_LIGHT: Color = Color("#7dbf5a")
	const HEDGE_SHADOW: Color = Color("#c3d392")
	## The hedge's thickness, as a part of a square's side.
	const THICK: float = 0.19

	var board: Rect2 = Rect2()
	var side: float = 100.0
	## Each wall once, as its two ends in squares (corners of the grid).
	var walls: Array[PackedVector2Array] = []

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		show_behind_parent = true

	## The walls of `cells` (bits per cell), each one once although two squares share it.
	static func walls_of(cells: Dictionary[Vector2i, int]) -> Array[PackedVector2Array]:
		var found: Dictionary[PackedVector2Array, bool] = {}
		for cell: Vector2i in cells:
			var p: Vector2 = Vector2(cell)
			var bits: int = cells[cell]
			if bits & _N:
				found[PackedVector2Array([p, p + Vector2.RIGHT])] = true
			if bits & _E:
				found[PackedVector2Array([p + Vector2.RIGHT, p + Vector2.ONE])] = true
			if bits & _S:
				found[PackedVector2Array([p + Vector2.DOWN, p + Vector2.ONE])] = true
			if bits & _W:
				found[PackedVector2Array([p, p + Vector2.DOWN])] = true
		return found.keys()

	func _draw() -> void:
		var ground: StyleBoxFlat = StyleBoxFlat.new()
		ground.bg_color = GROUND
		ground.set_corner_radius_all(int(side * THICK))
		draw_style_box(ground, board)
		# Each layer goes over all the walls before the next one starts, so where walls meet they grow
		# into one hedge: a shadow, a softly scalloped dark edge, the smooth body, a few light leaves.
		var r: float = side * THICK * 0.5
		_tufts(r * 1.05, Vector2(0, r * 0.6), HEDGE_SHADOW)
		_tufts(r * 1.05, Vector2.ZERO, HEDGE_EDGE)
		for wall: PackedVector2Array in walls:
			var from: Vector2 = board.position + wall[0] * side + Vector2(0, -r * 0.12)
			var to: Vector2 = board.position + wall[1] * side + Vector2(0, -r * 0.12)
			draw_line(from, to, HEDGE, r * 1.6)
			draw_circle(from, r * 0.8, HEDGE, true, -1.0, true)
			draw_circle(to, r * 0.8, HEDGE, true, -1.0, true)
		for wall: PackedVector2Array in walls:
			for i: int in 4:
				# Scattered, but the same every time this wall is drawn.
				var pick: int = hash(Vector3(wall[0].x * 7.0 + wall[1].x, wall[0].y * 7.0 + wall[1].y, i))
				var along: float = (float(i) + 0.2 + 0.6 * float(posmod(pick, 100)) / 100.0) / 4.0
				var across: float = (float(posmod(pick / 100, 100)) / 100.0 - 0.5) * 0.9
				var at: Vector2 = wall[0].lerp(wall[1], along) * side + (wall[1] - wall[0]).orthogonal() * across * r
				_leaf(board.position + at + Vector2(0, -r * 0.12), r * 0.42, float(posmod(pick / 10000, 628)) / 100.0)

	## Round tufts along every wall, every other one a little bigger.
	func _tufts(radius: float, offset: Vector2, color: Color) -> void:
		for wall: PackedVector2Array in walls:
			for i: int in 9:
				var at: Vector2 = wall[0].lerp(wall[1], float(i) / 8.0)
				draw_circle(board.position + at * side + offset, radius * (1.08 if i % 2 == 1 else 0.98), color, true, -1.0, true)

	func _leaf(at: Vector2, length: float, angle: float) -> void:
		var points: PackedVector2Array = PackedVector2Array()
		for i: int in 10:
			var a: float = TAU * float(i) / 10.0
			points.append(at + Vector2(cos(a) * length, sin(a) * length * 0.5).rotated(angle))
		draw_colored_polygon(points, HEDGE_LIGHT)


## Draws the way drawn so far, the mouse and the cheese (over its MazeGround); reports finger touches by cell.
class MazeView extends Control:
	## The way drawn so far, under the paw prints.
	const TRAIL: Color = Color("#fac59b")

	signal touched(cell: Vector2i, pressed: bool)
	signal released

	var game: Node
	var cell_side: float = 100.0
	var origin: Vector2 = Vector2.ZERO
	var mouse_at: Vector2 = Vector2.ZERO
	## Where the mouse is going (its picture faces left, tail right: it is turned for going right),
	## how high it is in its little hop, and how much it leans into a turn.
	var mouse_dir: Vector2 = Vector2.LEFT
	var mouse_hop: float = 0.0
	var mouse_lean: float = 0.0
	var mouse_tex: Texture2D
	## The mouse's trotting frames (empty: the single picture) and the one shown; it trots only
	## while it walks, its steps keeping pace with the ground it covers.
	var mouse_frames: Array[Texture2D] = []
	var mouse_frame: int = 0
	var cheese_tex: Texture2D
	## Painted paw print; without it, a plain line.
	var paw_tex: Texture2D
	var glow_cell: Vector2i = Vector2i(-1, -1)

	func _init() -> void:
		layout_direction = Control.LAYOUT_DIRECTION_LTR
		mouse_filter = Control.MOUSE_FILTER_STOP

	func cell_at(point: Vector2) -> Vector2i:
		var local: Vector2 = (point - origin) / cell_side
		return Vector2i(floori(local.x), floori(local.y))

	func center_of(cell: Vector2i) -> Vector2:
		return origin + (Vector2(cell) + Vector2(0.5, 0.5)) * cell_side

	func _gui_input(event: InputEvent) -> void:
		var press: InputEventMouseButton = event as InputEventMouseButton
		if press != null and press.button_index == MOUSE_BUTTON_LEFT:
			accept_event()
			if press.pressed:
				touched.emit(cell_at(press.position), true)
			else:
				released.emit()
			return
		var motion: InputEventMouseMotion = event as InputEventMouseMotion
		if motion != null and (motion.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
			accept_event()
			touched.emit(cell_at(motion.position), false)

	func _draw() -> void:
		var size_cells: Vector2i = game.get("_size")
		var path: Array = game.get("_path")
		if glow_cell.x >= 0:
			var glow: StyleBoxFlat = StyleBoxFlat.new()
			glow.bg_color = Color(1.0, 0.82, 0.25, 0.85)
			glow.set_corner_radius_all(int(cell_side * 0.18))
			draw_style_box(glow, Rect2(origin + Vector2(glow_cell) * cell_side, Vector2(cell_side, cell_side)).grow(-cell_side * 0.17))
		if path.size() > 1:
			var points: PackedVector2Array = PackedVector2Array()
			for cell: Variant in path:
				points.append(center_of(cell))
			var smooth: PackedVector2Array = rounded(points, cell_side).get_baked_points()
			if paw_tex != null:
				_trail(smooth)
				# Paw prints on the cells walked, each turned the way the mouse went.
				for i: int in range(1, path.size()):
					var step: Vector2 = points[i] - points[i - 1]
					var side: float = 1.0 if i % 2 == 0 else -1.0
					var at: Vector2 = points[i] - step * 0.25 + step.orthogonal().normalized() * side * cell_side * 0.1
					draw_set_transform(at, step.angle() + PI / 2.0, Vector2.ONE)
					Art.draw_fit(self, paw_tex, Vector2.ZERO, cell_side * 0.32)
					draw_set_transform_matrix(Transform2D.IDENTITY)
			else:
				draw_polyline(smooth, Color(0.3, 0.65, 0.95, 0.85), cell_side * 0.28, true)
		var icon: float = cell_side * 0.85
		if cheese_tex != null:
			Art.draw_fit(self, cheese_tex, center_of(size_cells - Vector2i.ONE), icon)
		if mouse_tex != null:
			# Turned the way it runs (flipped going right), leaning into turns, hopping a little.
			var flip: float = -1.0 if mouse_dir.x > 0.2 else 1.0
			draw_set_transform(mouse_at - Vector2(0, mouse_hop), mouse_lean, Vector2(flip, 1.0))
			Art.draw_fit(self, Art.frame_of(mouse_frames, mouse_frame, mouse_tex), Vector2.ZERO, icon)
			draw_set_transform_matrix(Transform2D.IDENTITY)

	## The way as one flat band with a round end (opaque, so its pieces don't show where they overlap).
	func _trail(smooth: PackedVector2Array) -> void:
		draw_polyline(smooth, TRAIL, cell_side * 0.24, true)
		draw_circle(smooth[smooth.size() - 1], cell_side * 0.12, TRAIL, true, -1.0, true)

	## The way through `points` (square centres) with its corners rounded into smooth turns.
	static func rounded(points: PackedVector2Array, side: float) -> Curve2D:
		var curve: Curve2D = Curve2D.new()
		curve.bake_interval = maxf(2.0, side / 14.0)
		for i: int in points.size():
			var handle_in: Vector2 = Vector2.ZERO
			var handle_out: Vector2 = Vector2.ZERO
			if i > 0 and i < points.size() - 1:
				var come: Vector2 = (points[i] - points[i - 1]).normalized()
				var go: Vector2 = (points[i + 1] - points[i]).normalized()
				if not come.is_equal_approx(go):
					# Along the turn's mean direction, so the way passes the corner without a kink.
					var through: Vector2 = (come + go).normalized()
					handle_in = -through * side * 0.36
					handle_out = through * side * 0.36
			curve.add_point(points[i], handle_in, handle_out)
		return curve


func _rule_text() -> String:
	return Loc.t("Show the mouse the way to the cheese!")


func _begin_trial(params: Dictionary) -> void:
	_build(Vector2i(int(params["columns"]), int(params["rows"])), true)
	_allow = int(params.get("allow", 0))
	prompt_label.text = Loc.t("Look first, then draw the way!")


func _build(maze_size: Vector2i, interactive: bool) -> void:
	_clear_field()
	_size = maze_size
	_make_maze()
	_solution = _solve()
	_path = [Vector2i.ZERO]
	_off_way = 0
	_walking = false
	_dragging = false
	_view = MazeView.new()
	_view.game = self
	_view.size = field.size
	_view.cell_side = minf(field.size.x / float(_size.x), field.size.y / float(_size.y)) * 0.92
	_view.cell_side = minf(_view.cell_side, 170.0)
	_view.origin = (field.size - Vector2(_size) * _view.cell_side) / 2.0
	_view.mouse_tex = _art_or_code("L-20_mouse", _MOUSE)
	_view.mouse_frames = Art.frames(_ART_DIR + "L-20_mouse")
	_view.mouse_frame = 0
	_view.cheese_tex = _art_or_code("L-21_cheese", _CHEESE)
	_view.paw_tex = Art.texture(_ART_DIR + "L-24_paw.png")
	_view.mouse_at = _view.center_of(Vector2i.ZERO)
	_view.mouse_filter = Control.MOUSE_FILTER_STOP if interactive else Control.MOUSE_FILTER_IGNORE
	_view.touched.connect(_on_touched)
	var ground: MazeGround = MazeGround.new()
	ground.board = Rect2(_view.origin, Vector2(_size) * _view.cell_side)
	ground.side = _view.cell_side
	ground.walls = MazeGround.walls_of(_walls)
	_view.add_child(ground)
	_view.released.connect(func() -> void: _dragging = false)
	field.add_child(_view)


## A perfect maze (one way between any two squares) by a random depth-first walk.
func _make_maze() -> void:
	_walls.clear()
	for y: int in _size.y:
		for x: int in _size.x:
			_walls[Vector2i(x, y)] = 15
	var stack: Array[Vector2i] = [Vector2i.ZERO]
	var seen: Dictionary[Vector2i, bool] = {Vector2i.ZERO: true}
	while not stack.is_empty():
		var here: Vector2i = stack[stack.size() - 1]
		var options: Array[int] = []
		for bit: int in _DIRS:
			var next: Vector2i = here + _DIRS[bit]
			if _inside(next) and not seen.has(next):
				options.append(bit)
		if options.is_empty():
			stack.pop_back()
			continue
		var bit: int = options[_rng.randi() % options.size()]
		var next: Vector2i = here + _DIRS[bit]
		_walls[here] &= ~bit
		_walls[next] &= ~_OPPOSITE[bit]
		seen[next] = true
		stack.append(next)


func _inside(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < _size.x and cell.y < _size.y


func _open_between(a: Vector2i, b: Vector2i) -> bool:
	for bit: int in _DIRS:
		if a + _DIRS[bit] == b:
			return (_walls[a] & bit) == 0
	return false


## The way from the mouse (top left) to the cheese (bottom right).
func _solve() -> Array[Vector2i]:
	var goal: Vector2i = _size - Vector2i.ONE
	var came: Dictionary[Vector2i, Vector2i] = {Vector2i.ZERO: Vector2i(-1, -1)}
	var queue: Array[Vector2i] = [Vector2i.ZERO]
	while not queue.is_empty():
		var here: Vector2i = queue.pop_front()
		if here == goal:
			break
		for bit: int in _DIRS:
			var next: Vector2i = here + _DIRS[bit]
			if _inside(next) and not came.has(next) and _open_between(here, next):
				came[next] = here
				queue.append(next)
	var way: Array[Vector2i] = []
	var at: Vector2i = goal
	while at != Vector2i(-1, -1):
		way.push_front(at)
		at = came[at]
	return way


func _on_touched(cell: Vector2i, pressed: bool) -> void:
	if not is_playing() or _walking or not _inside(cell):
		return
	if pressed:
		_dragging = true
	elif not _dragging:
		return
	var last: Vector2i = _path[_path.size() - 1]
	if cell == last:
		return
	if _path.size() > 1 and cell == _path[_path.size() - 2]:
		_path.pop_back()
		_view.queue_redraw()
		return
	if _path.has(cell) or not _open_between(last, cell):
		return
	_path.append(cell)
	_view.glow_cell = Vector2i(-1, -1)
	_guide_leave()  # Googi goes with the glow: the child is moving on
	if not _solution.has(cell):
		_off_way += 1
		_count_error("deadEnd")
		if _off_way == _allow + 2:
			_hint()
	_play_note(_path.size() % 9)
	_view.queue_redraw()
	if cell == _size - Vector2i.ONE:
		_walk()


## After several squares off the way: the next right square after the right part of the way glows.
func _hint() -> void:
	_count_hint_shown()
	var right: int = 0
	while right < _path.size() and right < _solution.size() and _path[right] == _solution[right]:
		right += 1
	if right < _solution.size():
		_view.glow_cell = _solution[right]
		var side: float = _view.cell_side
		var at: Vector2 = _view.get_global_rect().position + _view.center_of(_solution[right])
		_guide_point(Rect2(at - Vector2(side, side) / 2.0, Vector2(side, side)), 120.0, true)


## The mouse walks the drawn way to the cheese.
func _walk() -> void:
	_walking = true
	await _walk_mouse()
	_play_fx(_tones.success_chime())
	await _wait(0.5)
	_answer(_off_way <= _allow, true)


## The mouse runs the drawn way in one smooth go: rounding the corners, speeding up and slowing
## down at the ends, hopping lightly at each square and leaning into the turns.
func _walk_mouse() -> void:
	var points: PackedVector2Array = PackedVector2Array()
	for cell: Vector2i in _path:
		points.append(_view.center_of(cell))
	if points.size() < 2:
		return
	_walk_curve = MazeView.rounded(points, _view.cell_side)
	var length: float = _walk_curve.get_baked_length()
	var tween: Tween = create_tween()
	tween.tween_method(_move_mouse, 0.0, length, 0.2 + 0.14 * float(points.size() - 1)) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tween.finished
	_view.mouse_hop = 0.0
	_view.mouse_lean = 0.0
	_view.mouse_frame = 0
	_view.queue_redraw()


## The mouse `offset` pixels along the way.
func _move_mouse(offset: float) -> void:
	var at: Vector2 = _walk_curve.sample_baked(offset, true)
	var ahead: Vector2 = _walk_curve.sample_baked(minf(offset + _view.cell_side * 0.25, _walk_curve.get_baked_length()), true)
	var behind: Vector2 = _walk_curve.sample_baked(maxf(offset - _view.cell_side * 0.25, 0.0), true)
	if ahead.distance_to(at) > 0.5:
		var dir: Vector2 = (ahead - at).normalized()
		if absf(dir.x) > 0.2:
			_view.mouse_dir = dir
		# Turning: the way bends between behind and ahead; lean into it.
		var bend: float = (at - behind).normalized().angle_to(dir) if at.distance_to(behind) > 0.5 else 0.0
		_view.mouse_lean = lerpf(_view.mouse_lean, clampf(bend * 0.6, -0.35, 0.35), 0.3)
	_view.mouse_hop = absf(sin(offset / _view.cell_side * PI)) * _view.cell_side * 0.07
	# Four steps a square.
	_view.mouse_frame = int(offset / (_view.cell_side * 0.25))
	_view.mouse_at = at
	_view.queue_redraw()


## A square's centre in this game's coordinates (for the demo finger).
func _cell_in_self(cell: Vector2i) -> Vector2:
	return _view.get_global_rect().position - get_global_rect().position + _view.center_of(cell)


func _run_demo() -> void:
	prompt_label.text = Loc.t("Show the mouse the way!")
	_say(Loc.t("Draw the way from the mouse to the cheese. Then the mouse walks it!"))
	_build(Vector2i(3, 3), false)
	await _demo_wait(0.8)
	await _pointer.point_at(_cell_in_self(Vector2i.ZERO))
	for i: int in range(1, _solution.size()):
		await _pointer.point_at(_cell_in_self(_solution[i]), _DEMO_STEP_TIME)
		_path.append(_solution[i])
		_view.queue_redraw()
	_pointer.hide()
	_walking = true
	await _walk_mouse()
	_play_fx(_tones.success_chime())
	await _demo_wait(0.8)
	_clear_field()


## The painted picture `id` (assets/art/planning/), or the Twemoji picture `code` without it.
static func _art_or_code(id: String, code: String) -> Texture2D:
	var art: Texture2D = Art.texture(_ART_DIR + id + ".png")
	return art if art != null else AvatarView.texture_for(code)
