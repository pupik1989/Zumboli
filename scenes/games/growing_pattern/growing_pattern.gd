extends RoundGame
## Growing Pattern (number patterns, "what comes next?"): flower plants that grow (or shrink) by
## the same number of flowers: 1, 2, 3, ? Tap the plant that comes next among the cards below. Right: it hops into
## the empty spot and the towers play rising notes. Only the first try counts; a wrong card wobbles,
## and after two wrong tries the right one glows.
## Level fields: "start" (first tower), "step" (added each time; below 0 shrinks), "shown" (towers
## shown before the empty spot), "choices".

const _MAX_BLOCKS: int = 10
const _STEM: Color = Color(0.3, 0.62, 0.3)
const _LEAF: Color = Color(0.42, 0.75, 0.36)
const _BLOCK_COLORS: Array[Color] = [Color(0.93, 0.42, 0.36), Color(0.98, 0.7, 0.25), Color(0.4, 0.75, 0.4),
	Color(0.35, 0.6, 0.95), Color(0.7, 0.45, 0.92)]

var _row: Array[PictureCard] = []
var _choices: Array[PictureCard] = []
var _answer_count: int = 0
## The towers' heights, the empty spot's last.
var _counts: Array[int] = []
var _gap: PictureCard
var _tries: int = 0


## Draws a flower plant with `count` flowers growing out of a painted pot at the bottom of `rect`.
## Every plant uses the same step per flower, so a plant with more flowers is taller: the pattern is
## seen as growing. Flowers sit left and right of the stem in turn, so each one can be counted.
static func _tower(count: int, max_count: int) -> Callable:
	return func(canvas: CanvasItem, rect: Rect2) -> void:
		var pot: Texture2D = Art.texture("res://assets/art/patterns/L-43_flower_pot.png")
		var flower: Texture2D = _flower_texture()
		var pot_h: float = rect.size.y * 0.17
		var pot_top: float = rect.end.y - pot_h * 0.8
		var room: float = pot_top - rect.position.y
		var step: float = room / (float(max_count) + 0.6)
		var head: float = minf(rect.size.x * 0.5, step * 1.7)
		var cx: float = rect.get_center().x
		var top: float = pot_top - step * (float(count) + 0.3)
		# The stem, gently curved.
		var stem: PackedVector2Array = PackedVector2Array()
		for i: int in 13:
			var t: float = float(i) / 12.0
			var y: float = lerpf(pot_top, top, t)
			stem.append(Vector2(cx + sin(t * PI * 1.5) * rect.size.x * 0.035, y))
		canvas.draw_polyline(stem, _STEM, maxf(4.0, rect.size.x * 0.05), true)
		for i: int in count:
			var side: float = -1.0 if i % 2 == 0 else 1.0
			var y: float = pot_top - step * (float(i) + 0.9)
			var at: Vector2 = Vector2(cx + side * rect.size.x * 0.2, y)
			var base: Vector2 = Vector2(cx, y + step * 0.45)
			canvas.draw_line(base, at, _STEM, maxf(3.0, rect.size.x * 0.03), true)
			_leaf(canvas, base.lerp(at, 0.45) + Vector2(0, step * 0.12), -side, head * 0.32)
			if flower != null:
				Art.draw_fit(canvas, flower, at, head)
			else:
				canvas.draw_circle(at, head * 0.4, _BLOCK_COLORS[i % _BLOCK_COLORS.size()])
		if pot != null:
			Art.draw_anchored(canvas, pot, Vector2(cx, rect.end.y), Vector2(0.5, 1.0), minf(rect.size.x * 0.8, pot_h * 1.5))


## A small leaf at `at`, pointing to `side` (-1 left, 1 right).
static func _leaf(canvas: CanvasItem, at: Vector2, side: float, length: float) -> void:
	var points: PackedVector2Array = PackedVector2Array()
	for i: int in 12:
		var t: float = float(i) / 11.0
		points.append(at + Vector2(side * t * length, -sin(t * PI) * length * 0.32))
	for i: int in range(10, 0, -1):
		var t: float = float(i) / 11.0
		points.append(at + Vector2(side * t * length, sin(t * PI) * length * 0.18))
	canvas.draw_colored_polygon(points, _LEAF)


## The painted flower head (L-44), or the Twemoji cherry blossom without it.
static func _flower_texture() -> Texture2D:
	var painted: Texture2D = Art.texture("res://assets/art/patterns/L-44_flower_head.png")
	return painted if painted != null else AvatarView.texture_for("1f338")


func _rule_text() -> String:
	return Loc.t("The towers grow. What comes next?")


func _begin_trial(params: Dictionary) -> void:
	_tries = 0
	_deal(int(params["start"]), int(params["step"]), int(params["shown"]), int(params["choices"]), true)
	prompt_label.text = Loc.t("What comes next?")


func _deal(start: int, step: int, shown: int, choice_count: int, interactive: bool) -> void:
	_clear_field()
	_row.clear()
	_choices.clear()
	var counts: Array[int] = []
	for i: int in shown + 1:
		counts.append(start + step * i)
	_counts = counts
	_answer_count = counts[shown]
	var tallest: int = maxi(int(counts.max()), _answer_count + absi(step))
	tallest = mini(_MAX_BLOCKS, maxi(tallest, 4))
	var cells: Array[Rect2] = _grid_cells(shown + 1, shown + 1, Rect2(Vector2.ZERO, Vector2(field.size.x, field.size.y * 0.55)), 14.0, 160.0)
	for i: int in shown + 1:
		var cell: Rect2 = Rect2(cells[i].position - Vector2(0, cells[i].size.y * 0.5), Vector2(cells[i].size.x, cells[i].size.y * 1.5))
		var card: PictureCard = PictureCard.new().setup("", cell.size)
		card.position = cell.position
		card.tappable = false
		card.face_color = Color(1, 1, 1, 0.12)
		if i < shown:
			card.painter = _tower(counts[i], tallest)
		else:
			card.texture = PicturePool.question_texture()
			_gap = card
		field.add_child(card)
		card.appear(i * 0.1)
		_row.append(card)
	var options: Array[int] = [_answer_count]
	var near: Array[int] = [_answer_count + 1, _answer_count - 1, counts[shown - 1], _answer_count + step, _answer_count + 2, _answer_count - 2]
	for option: int in near:
		if options.size() >= choice_count:
			break
		if option >= 1 and option <= _MAX_BLOCKS and not options.has(option):
			options.append(option)
	PicturePool.shuffle(_rng, options)
	var row: Array[Rect2] = _grid_cells(options.size(), options.size(), Rect2(Vector2(0, field.size.y * 0.62), Vector2(field.size.x, field.size.y * 0.36)), 18.0, 170.0)
	for i: int in options.size():
		var card: PictureCard = PictureCard.new().setup("", row[i].size)
		card.position = row[i].position
		card.painter = _tower(options[i], tallest)
		card.face_color = Color(1.0, 0.96, 0.85)
		card.value = options[i]
		card.tappable = interactive
		card.pressed.connect(_on_choice)
		field.add_child(card)
		card.appear(0.3 + i * 0.06)
		_choices.append(card)


func _on_choice(card: PictureCard) -> void:
	if not is_playing():
		return
	if int(card.value) == _answer_count:
		_settle()
		await _complete(card)
		_answer(_tries == 0, true)
		return
	_tries += 1
	_count_error("sameAsLast" if int(card.value) == _counts[_counts.size() - 2] else "wrongStep")
	card.wobble()
	_play_fx(_tones.try_again())
	if _tries == 2:
		_count_hint_shown()
		for choice: PictureCard in _choices:
			choice.glowing = int(choice.value) == _answer_count
			if choice.glowing:
				_guide_point(choice.get_global_rect())


## The right tower hops into the empty spot, then every tower plays a note in turn.
func _complete(card: PictureCard) -> void:
	card.tappable = false
	card.glowing = false
	_gap.texture = null
	_gap.painter = card.painter
	_gap.queue_redraw()
	_gap.pop()
	card.vanish()
	for i: int in _row.size():
		_row[i].pop()
		_play_note(i + 1)
		await _wait(0.22)
	_play_fx(_tones.success_chime())
	await _wait(0.4)


func _run_demo() -> void:
	prompt_label.text = Loc.t("What comes next?")
	_say(Loc.t("One, two, three blocks. What comes next? Four!"))
	_deal(1, 1, 3, 3, false)
	await _wait(0.8)
	await _until_said()
	for card: PictureCard in _choices:
		if int(card.value) == _answer_count:
			await _pointer.tap_at(_center_in_self(card))
			await _complete(card)
	await _wait(0.6)
	_clear_field()
