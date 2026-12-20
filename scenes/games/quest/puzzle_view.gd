class_name PuzzleView
extends Control
## One Quest puzzle (QuestPuzzles) drawn over its story scene's painted background:
## - hide: hiding places on the ground, each in its colour; tap where the friend hides;
## - stars: star dots in the sky (numbers, dots to count, or none after a preview), tapped in order;
## - build: an outline of slots, and parts to pick and put in (on turning levels a second tap on a
##   picked part turns it).
## `hint_level` 1-3 makes it show more: (hide) the places the first clue rules out fade, then the
## answer glows; (stars) the next star glows; (build) the next slot glows, then its part.
## Pictures from res://assets/art/quest/ when made, else Twemoji and drawn shapes.

signal solved
signal wrong_try
## The right part at the wrong angle was put in: a reminder to turn it, not a wrong try.
signal needs_turn
## Any step by the child (right or wrong), so the quiet-time hint can wait.
signal stepped

const _ART_DIR: String = "res://assets/art/quest/"
const _PLACE_EMOJI: Dictionary[String, String] = {"bush": "1f33f", "rock": "1faa8", "shell": "1f41a", "log": "1fab5", "basket": "1f9fa"}
const _COLORS: Dictionary[String, Color] = {"red": Color(0.9, 0.25, 0.25), "blue": Color(0.25, 0.5, 0.95),
	"yellow": Color(0.98, 0.8, 0.15), "green": Color(0.3, 0.75, 0.3)}
## The hint glow (the shared calm storybook glow).
const GLOW_COLOR: Color = AppTheme.GLOW
const _PREVIEW_SECONDS: float = 2.8

var kind: String = ""
var puzzle: Dictionary = {}
var hint_level: int = 0
var interactive: bool = true
## The friend who pops out of the right hiding place.
var reveal: Texture2D

var _background: Texture2D
var _tint: Array[Color] = [Color(0.6, 0.8, 0.95), Color(0.45, 0.7, 0.4)]
var _time: float = 0.0
var _done: bool = false
var _shake: Dictionary[String, float] = {}
var _place_tex: Dictionary[String, Texture2D] = {}
var _star_tex: Texture2D
## Village parts (Q-B-plank...) when painted; else drawn shapes.
var _part_tex: Dictionary[String, Texture2D] = {}
# hide
var _found: int = -1
var _found_at: float = 0.0
# stars
var _tapped: Array[int] = []
# build
var _selected: int = -1
var _turns: Array[int] = []
var _placed: Dictionary[int, int] = {}


func _init() -> void:
	layout_direction = Control.LAYOUT_DIRECTION_LTR
	mouse_filter = Control.MOUSE_FILTER_STOP
	# The painting is drawn to cover the view: keep it off the top bar.
	clip_contents = true


func setup(story_id: String, moment: int, data: Dictionary) -> void:
	puzzle = data
	kind = str(data.get("kind", "hide"))
	var scene: Dictionary = StoryCatalog.scene(story_id, moment)
	_background = Art.texture(StoryCatalog.art(story_id, str(scene.get("bg", ""))))
	var tint: Array = scene.get("tint", [])
	if tint.size() == 2:
		_tint = [tint[0], tint[1]]
	for place: String in _PLACE_EMOJI:
		var tex: Texture2D = Art.texture(_ART_DIR + "Q-H-%s.png" % place)
		_place_tex[place] = tex if tex != null else AvatarView.texture_for(_PLACE_EMOJI[place])
	_star_tex = Art.texture(_ART_DIR + "Q-S-dot.png")
	if _star_tex == null:
		_star_tex = AvatarView.texture_for("2b50")
	for shape: String in QuestPuzzles.SHAPES:
		_part_tex[shape] = Art.texture(_ART_DIR + "Q-B-%s.png" % shape)
	_turns.clear()
	for part: Dictionary in data.get("choices", []):
		_turns.append(int(part.get("turn", 0)))
	_time = 0.0
	queue_redraw()


func is_done() -> bool:
	return _done


func _process(delta: float) -> void:
	_time += delta
	for key: String in _shake.keys():
		_shake[key] = maxf(0.0, _shake[key] - delta)
	queue_redraw()


# --- Layout ---------------------------------------------------------------------------------------

## Where the puzzle is drawn (this control's own coordinates).
func content_rect() -> Rect2:
	return Rect2(size * 0.04, size * 0.92)


func place_center(i: int) -> Vector2:
	var area: Rect2 = content_rect()
	var count: int = (puzzle.get("places", []) as Array).size()
	return Vector2(area.position.x + area.size.x * (float(i) + 0.5) / float(maxi(1, count)), area.position.y + area.size.y * 0.7)


func place_side() -> float:
	var area: Rect2 = content_rect()
	var count: int = (puzzle.get("places", []) as Array).size()
	return minf(area.size.x / float(maxi(1, count)) * 0.82, area.size.y * 0.3)


func sky_rect() -> Rect2:
	var area: Rect2 = content_rect()
	var side: float = minf(area.size.x, area.size.y * 0.8)
	return Rect2(Vector2(area.position.x + (area.size.x - side) / 2.0, area.position.y + area.size.y * 0.02), Vector2(side, side))


func star_center(i: int) -> Vector2:
	var sky: Rect2 = sky_rect()
	var point: Vector2 = (puzzle["points"] as Array)[i]
	return sky.position + point * sky.size


func star_radius() -> float:
	return sky_rect().size.x * 0.06


func slot_center(i: int) -> Vector2:
	var area: Rect2 = content_rect()
	var count: int = (puzzle.get("slots", []) as Array).size()
	return Vector2(area.position.x + area.size.x * (float(i) + 0.5) / float(maxi(1, count)), area.position.y + area.size.y * 0.3)


func part_side() -> float:
	var area: Rect2 = content_rect()
	var slots: int = maxi(1, (puzzle.get("slots", []) as Array).size())
	var per_row: int = mini(4, maxi(1, (puzzle.get("choices", []) as Array).size()))
	return minf(minf(area.size.x / float(slots) * 0.8, area.size.x / float(per_row) * 0.8), area.size.y * 0.24)


func choice_center(c: int) -> Vector2:
	var area: Rect2 = content_rect()
	var count: int = (puzzle.get("choices", []) as Array).size()
	var per_row: int = mini(4, count)
	var row: int = c / per_row
	var in_row: int = mini(per_row, count - row * per_row)
	var col: int = c % per_row
	return Vector2(area.position.x + area.size.x * (float(col) + 0.5) / float(in_row),
		area.position.y + area.size.y * (0.66 + 0.2 * float(row)))


# --- Input ----------------------------------------------------------------------------------------

func _gui_input(event: InputEvent) -> void:
	if not interactive or _done:
		return
	var at: Vector2 = Vector2(-1, -1)
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		at = (event as InputEventMouseButton).position
	elif event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed:
		at = (event as InputEventScreenTouch).position
	if at.x < 0.0:
		return
	accept_event()
	press(at)


## A tap at a point (the same path as a real tap).
func press(at: Vector2) -> void:
	match kind:
		"hide":
			for i: int in (puzzle["places"] as Array).size():
				if at.distance_to(place_center(i)) <= place_side() * 0.55:
					tap_place(i)
					return
		"stars":
			# The nearest star within reach (close stars must not catch each other's taps).
			var best: int = -1
			var best_distance: float = star_radius() * 1.7
			for i: int in (puzzle["points"] as Array).size():
				var distance: float = at.distance_to(star_center(i))
				if distance <= best_distance:
					best = i
					best_distance = distance
			if best >= 0:
				tap_star(best)
		"build":
			for c: int in (puzzle["choices"] as Array).size():
				if not _placed.values().has(c) and at.distance_to(choice_center(c)) <= part_side() * 0.55:
					tap_choice(c)
					return
			for s: int in (puzzle["slots"] as Array).size():
				if at.distance_to(slot_center(s)) <= part_side() * 0.6:
					tap_slot(s)
					return


func tap_place(i: int) -> void:
	if _done or kind != "hide":
		return
	stepped.emit()
	if i == int(puzzle["answer"]):
		_found = i
		_found_at = _time
		_finish()
	else:
		_shake["p%d" % i] = 0.45
		wrong_try.emit()


func tap_star(i: int) -> void:
	if _done or kind != "stars" or _time < _preview_end() or _tapped.has(i):
		return
	stepped.emit()
	var order: Array = puzzle["order"]
	if i == int(order[_tapped.size()]):
		_tapped.append(i)
		if _tapped.size() == order.size():
			_finish()
	else:
		_shake["s%d" % i] = 0.45
		wrong_try.emit()


func tap_choice(c: int) -> void:
	if _done or kind != "build" or _placed.values().has(c):
		return
	if _selected == c and bool(puzzle.get("turning", false)):
		_turns[c] = (_turns[c] + 90) % 180
	_selected = c
	stepped.emit()


func tap_slot(s: int) -> void:
	if _done or kind != "build" or _selected < 0 or _placed.has(s):
		return
	stepped.emit()
	var slot: Dictionary = (puzzle["slots"] as Array)[s]
	var part: Dictionary = (puzzle["choices"] as Array)[_selected]
	if QuestPuzzles.fits(slot, part) and not _turn_ok(slot, _selected):
		_shake["c%d" % _selected] = 0.3
		needs_turn.emit()
		return
	if QuestPuzzles.fits(slot, part):
		_placed[s] = _selected
		_selected = -1
		if _placed.size() == (puzzle["slots"] as Array).size():
			_finish()
	else:
		_shake["c%d" % _selected] = 0.45
		_selected = -1
		wrong_try.emit()


func _turn_ok(slot: Dictionary, c: int) -> bool:
	return str(slot["shape"]) == "wheel" or _turns[c] == int(slot.get("turn", 0))


## Does the right thing, step by step, through the same path as taps (tests, and the demo).
func auto_solve() -> void:
	match kind:
		"hide":
			tap_place(int(puzzle["answer"]))
		"stars":
			_time = maxf(_time, _preview_end())
			for i: int in puzzle["order"]:
				tap_star(int(i))
		"build":
			var answer: Array[int] = QuestPuzzles.build_answer(puzzle)
			for s: int in answer.size():
				var slot: Dictionary = (puzzle["slots"] as Array)[s]
				tap_choice(answer[s])
				var turns: int = 0
				while not _turn_ok(slot, answer[s]) and turns < 2:
					tap_choice(answer[s])
					turns += 1
				tap_slot(s)


func _finish() -> void:
	_done = true
	solved.emit()


func _preview_end() -> float:
	return _PREVIEW_SECONDS if bool(puzzle.get("preview", false)) else 0.0


## The next right step's place on screen (for hints and the demo pointer).
func next_point() -> Vector2:
	match kind:
		"hide":
			return place_center(int(puzzle["answer"]))
		"stars":
			var order: Array = puzzle["order"]
			return star_center(int(order[mini(_tapped.size(), order.size() - 1)]))
		"build":
			var s: int = _next_slot()
			return slot_center(maxi(0, s))
	return size / 2.0


func _next_slot() -> int:
	for s: int in (puzzle.get("slots", []) as Array).size():
		if not _placed.has(s):
			return s
	return -1


# --- Drawing --------------------------------------------------------------------------------------

func _draw() -> void:
	_draw_background()
	match kind:
		"hide": _draw_hide()
		"stars": _draw_stars()
		"build": _draw_build()


func _draw_background() -> void:
	if _background != null:
		var tex: Vector2 = _background.get_size()
		var drawn: Vector2 = tex * maxf(size.x / tex.x, size.y / tex.y)
		draw_texture_rect(_background, Rect2((size - drawn) / 2.0, drawn), false)
		return
	draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(size.x, 0), size, Vector2(0, size.y)]),
		PackedColorArray([_tint[0], _tint[0], _tint[1], _tint[1]]))


func _pulse() -> float:
	return 0.5 + 0.5 * sin(_time * 5.0)


func _draw_hide() -> void:
	var places: Array = puzzle["places"]
	var side: float = place_side()
	var ruled_out: Array[int] = []
	if hint_level >= 2:
		var first: Dictionary = (puzzle.get("rules", []) as Array)[0]
		for i: int in places.size():
			if not QuestPuzzles.fitting_places({"places": [places[i]], "rules": [first]}).has(0):
				ruled_out.append(i)
	for i: int in places.size():
		var place: Dictionary = places[i]
		var center: Vector2 = place_center(i) + Vector2(sin(_time * 40.0) * 10.0 * _shake.get("p%d" % i, 0.0), 0)
		var color: Color = _COLORS.get(str(place["color"]), Color.WHITE)
		var faded: float = 0.35 if ruled_out.has(i) else 1.0
		if (hint_level >= 3 or i == _found) and i == int(puzzle["answer"]):
			draw_circle(center, side * (0.6 + 0.05 * _pulse()), Color(GLOW_COLOR, 0.55))
		# The place's colour: a bold disc behind it and a rug under it (a colour clue must be easy to see).
		draw_circle(center, side * 0.5, Color(color, 0.5 * faded))
		draw_arc(center, side * 0.5, 0.0, TAU, 48, Color(color, faded), maxf(5.0, side * 0.06))
		draw_set_transform(center + Vector2(0, side * 0.36), 0.0, Vector2(1.0, 0.32))
		draw_circle(Vector2.ZERO, side * 0.5, Color(color, 0.95 * faded))
		draw_set_transform(Vector2.ZERO)
		var offset: Vector2 = Vector2.ZERO
		if i == _found:
			offset = Vector2(side * 0.45, side * 0.1) * clampf((_time - _found_at) / 0.5, 0.0, 1.0)
			if reveal != null:
				Art.draw_fit(self, reveal, center + Vector2(-side * 0.1, -side * 0.15), side * 0.8)
		Art.draw_fit(self, _place_tex.get(str(place["kind"])), center + offset, side * 0.9, Color.WHITE.lerp(color, 0.55) * Color(1, 1, 1, faded))


func _draw_stars() -> void:
	var points: Array = puzzle["points"]
	var order: Array = puzzle["order"]
	var r: float = star_radius()
	var line: Color = Color(1.0, 0.92, 0.55)
	if _time < _preview_end():
		for k: int in range(1, order.size()):
			draw_line(star_center(int(order[k - 1])), star_center(int(order[k])), Color(line, 0.8), maxf(3.0, r * 0.15))
	for k: int in range(1, _tapped.size()):
		draw_line(star_center(_tapped[k - 1]), star_center(_tapped[k]), line, maxf(4.0, r * 0.2))
	if _done:
		draw_line(star_center(_tapped[-1]), star_center(_tapped[0]), line, maxf(4.0, r * 0.2))
	var next: int = int(order[mini(_tapped.size(), order.size() - 1)])
	for i: int in points.size():
		var center: Vector2 = star_center(i) + Vector2(sin(_time * 40.0) * 8.0 * _shake.get("s%d" % i, 0.0), 0)
		var lit: bool = _tapped.has(i)
		if hint_level >= 1 and i == next and not _done:
			draw_circle(center, r * (1.5 + 0.2 * _pulse()), Color(GLOW_COLOR, 0.45))
		draw_circle(center, r * 1.15, Color(0.1, 0.12, 0.3, 0.55))
		Art.draw_fit(self, _star_tex, center, r * (2.2 if lit else 1.8), Color(1, 1, 1, 1.0 if lit else 0.85))
		var position_in_order: int = order.find(i) + 1
		match str(puzzle.get("labels", "numbers")):
			"numbers":
				_draw_number(center + Vector2(0, r * 1.45), position_in_order, r)
			"dots":
				for d: int in position_in_order:
					var angle: float = PI * 0.5 + (float(d) - float(position_in_order - 1) / 2.0) * 0.42
					draw_circle(center + Vector2(cos(angle), sin(angle)) * r * 1.45, maxf(3.0, r * 0.16), Color.WHITE)


func _draw_number(at: Vector2, value: int, r: float) -> void:
	var font: Font = get_theme_default_font()
	var font_size: int = int(maxf(18.0, r * 0.95))
	var text: String = str(value)
	var width: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size).x
	draw_circle(at, r * 0.55, Color(0.1, 0.12, 0.3, 0.75))
	draw_string(font, at + Vector2(-width / 2.0, font_size * 0.36), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color.WHITE)


func _draw_build() -> void:
	var slots: Array = puzzle["slots"]
	var choices: Array = puzzle["choices"]
	var side: float = part_side()
	var next: int = _next_slot()
	var answer: Array[int] = []
	if hint_level >= 2:
		answer = QuestPuzzles.build_answer(puzzle)
	# The outline board.
	var area: Rect2 = content_rect()
	var board: Rect2 = Rect2(Vector2(area.position.x, area.position.y + area.size.y * 0.3 - side * 0.75), Vector2(area.size.x, side * 1.5))
	draw_style_box(_rounded(Color(1, 1, 1, 0.35), 24.0), board)
	for s: int in slots.size():
		var slot: Dictionary = slots[s]
		var center: Vector2 = slot_center(s)
		if hint_level >= 1 and s == next and not _done:
			draw_circle(center, side * (0.62 + 0.05 * _pulse()), Color(GLOW_COLOR, 0.45))
		if _placed.has(s):
			var c: int = _placed[s]
			_draw_part(center, side, choices[c], int(slot.get("turn", 0)), false)
		else:
			_draw_part(center, side, slot, int(slot.get("turn", 0)), true)
	for c: int in choices.size():
		if _placed.values().has(c):
			continue
		var center: Vector2 = choice_center(c) + Vector2(sin(_time * 40.0) * 8.0 * _shake.get("c%d" % c, 0.0), 0)
		if c == _selected:
			center.y -= side * 0.12
			draw_circle(center, side * 0.58, Color(1, 1, 1, 0.5))
		elif answer.size() > next and next >= 0 and answer[next] == c:
			draw_circle(center, side * (0.58 + 0.05 * _pulse()), Color(GLOW_COLOR, 0.5))
		_draw_part(center, side, choices[c], _turns[c], false)


## A part (or a slot's outline): plank, post, roof or wheel, turned by `turn` degrees.
func _draw_part(center: Vector2, side: float, part: Dictionary, turn: int, outline: bool) -> void:
	var scale: float = float(part.get("size", 1.0))
	var wood: Color = Color(0.72, 0.48, 0.26)
	var dark: Color = Color(0.45, 0.28, 0.14)
	var fill: Color = Color(1, 1, 1, 0.25) if outline else wood
	var edge: Color = Color(1, 1, 1, 0.95) if outline else dark
	var width: float = maxf(3.0, side * 0.04)
	draw_set_transform(center, deg_to_rad(float(turn)), Vector2(scale, scale))
	var s: float = side
	var painted: Texture2D = _part_tex.get(str(part.get("shape", "")))
	if painted != null and not outline:
		Art.draw_fit(self, painted, Vector2.ZERO, s * 0.95)
		draw_set_transform(Vector2.ZERO)
		return
	match str(part.get("shape", "plank")):
		"plank":
			var rect: Rect2 = Rect2(Vector2(-s * 0.45, -s * 0.13), Vector2(s * 0.9, s * 0.26))
			draw_rect(rect, fill)
			draw_rect(rect, edge, false, width)
		"post":
			var body: PackedVector2Array = PackedVector2Array([Vector2(-s * 0.12, s * 0.42), Vector2(-s * 0.12, -s * 0.26),
				Vector2(0, -s * 0.42), Vector2(s * 0.12, -s * 0.26), Vector2(s * 0.12, s * 0.42)])
			draw_colored_polygon(body, fill)
			body.append(body[0])
			draw_polyline(body, edge, width)
		"roof":
			var roof: PackedVector2Array = PackedVector2Array([Vector2(-s * 0.45, s * 0.25), Vector2(0, -s * 0.32), Vector2(s * 0.45, s * 0.25)])
			draw_colored_polygon(roof, Color(1, 1, 1, 0.25) if outline else Color(0.85, 0.3, 0.25))
			roof.append(roof[0])
			draw_polyline(roof, edge, width)
		_:
			draw_circle(Vector2.ZERO, s * 0.38, fill)
			draw_arc(Vector2.ZERO, s * 0.38, 0.0, TAU, 40, edge, width)
			for k: int in 4:
				var a: float = PI * 0.25 * float(k)
				draw_line(Vector2(cos(a), sin(a)) * s * 0.36, -Vector2(cos(a), sin(a)) * s * 0.36, edge, width * 0.7)
	draw_set_transform(Vector2.ZERO)


static func _rounded(color: Color, radius: float) -> StyleBoxFlat:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = color
	box.set_corner_radius_all(int(radius))
	return box
