extends RoundGame
## Growing Pattern (number patterns, "what comes next?"): flower plants that grow (or shrink) by
## the same number of flowers: 1, 2, 3, ? Tap the plant that comes next among the cards below. Right: it hops into
## the empty spot and the towers play rising notes. Only the first try counts; a wrong card wobbles,
## and after two wrong tries the right one glows.
## Level fields: "start" (first tower), "step" (added each time; below 0 shrinks), "shown" (towers
## shown before the empty spot), "choices".

const _MAX_BLOCKS: int = 10
## Every plant's card, in the row and among the answers, is the same size, so plants compare fairly:
## as wide as four in a row allow, and tall, as plants are (shares of the width and the play field).
const _CARD_GAP: float = 14.0
const _MAX_CARD: float = 190.0
const _CARD_TALL: float = 2.0
const _CARD_SHARE: float = 0.44
const _CARD_PAD: float = 0.07
const _GAP_FILL: Color = Color(AppTheme.CREAM, 0.55)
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


## Draws a flower plant with `count` flowers growing out of a painted pot at the bottom of `rect`.
## Every plant uses the same step per flower, so a plant with more flowers is taller: the pattern is
## seen as growing. Flowers sit left and right of the stem in turn, so each one can be counted.
static func _tower(count: int, max_count: int) -> Callable:
	return func(canvas: CanvasItem, rect: Rect2) -> void:
		var pot: Texture2D = Art.texture("res://assets/art/patterns/L-43_flower_pot.png")
		var flower: Texture2D = _flower_texture()
		var pot_h: float = minf(rect.size.y * 0.2, rect.size.x * 0.5)
		var pot_top: float = rect.end.y - pot_h
		var room: float = pot_top - rect.position.y
		var spots: Vector2 = _flower_steps(room, rect.size.x, max_count)
		var step: float = spots.x
		var head: float = spots.y
		var cx: float = rect.get_center().x
		var first: float = pot_top - head * 0.55  # clear of the pot, so it can be counted
		var top: float = first - step * (float(count) - 1.0) - head * 0.2
		# The stem, gently curved.
		var stem: PackedVector2Array = PackedVector2Array()
		for i: int in 13:
			var t: float = float(i) / 12.0
			var y: float = lerpf(pot_top + pot_h * 0.2, top, t)
			stem.append(Vector2(cx + sin(t * PI * 1.5) * rect.size.x * 0.035, y))
		canvas.draw_polyline(stem, _STEM, maxf(4.0, rect.size.x * 0.06), true)
		for i: int in count:
			var side: float = -1.0 if i % 2 == 0 else 1.0
			var y: float = first - step * float(i)
			var at: Vector2 = Vector2(cx + side * maxf(head * 0.45, rect.size.x * 0.17), y)
			var base: Vector2 = Vector2(cx, minf(pot_top, y + step * 0.45))
			canvas.draw_line(base, at, _STEM, maxf(3.0, rect.size.x * 0.045), true)
			_leaf(canvas, base.lerp(at, 0.45) + Vector2(0, step * 0.12), -side, head * 0.32)
			if flower != null:
				Art.draw_fit(canvas, flower, at, head)
			else:
				canvas.draw_circle(at, head * 0.4, _BLOCK_COLORS[i % _BLOCK_COLORS.size()])
		if pot != null:
			var painted: Rect2 = Art.used_region(pot)
			var pot_w: float = pot_h * painted.size.x / painted.size.y
			canvas.draw_texture_rect_region(pot, Rect2(cx - pot_w / 2.0, pot_top, pot_w, pot_h), painted)


## How far apart a plant's flowers are and how wide each one is (x, y), so that `max_count` of them
## fit in `room` above the pot, the lowest one clear of it.
static func _flower_steps(room: float, width: float, max_count: int) -> Vector2:
	var gaps: float = float(maxi(1, max_count - 1))
	var head: float = width * 0.52
	var step: float = (room - head * 1.05) / gaps
	if head > step * 1.75:
		step = room / (gaps + 1.75 * 1.05)
		head = step * 1.75
	return Vector2(step, head)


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
	var card_size: Vector2 = _card_size()
	var spare: float = maxf(0.0, field.size.y - card_size.y * 2.0) / 3.0
	for i: int in shown + 1:
		var card: PictureCard = _plant_card(i, shown + 1, spare, card_size)
		card.tappable = false
		if i < shown:
			card.painter = _tower(counts[i], tallest)
		else:
			card.face_color = _GAP_FILL
			card.outline = area_color()
			card.lifted = false
			card.painter = func(canvas: CanvasItem, rect: Rect2) -> void: Art.draw_question(canvas as Control, rect, area_color())
			_gap = card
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
	for i: int in options.size():
		var card: PictureCard = _plant_card(i, options.size(), spare * 2.0 + card_size.y, card_size)
		card.painter = _tower(options[i], tallest)
		card.value = options[i]
		card.tappable = interactive
		card.pressed.connect(_on_choice)
		card.appear(0.3 + i * 0.06)
		_choices.append(card)


func _card_size() -> Vector2:
	var width: float = minf(_MAX_CARD, (field.size.x - _CARD_GAP * 3.0) / 4.0)
	return Vector2(width, minf(width * _CARD_TALL, field.size.y * _CARD_SHARE)).floor()


## A cream card, number `index` of `count` in a centred row with its top at `y`.
func _plant_card(index: int, count: int, y: float, card_size: Vector2) -> PictureCard:
	var card: PictureCard = PictureCard.new().setup("", card_size)
	var left: float = (field.size.x - card_size.x * float(count) - _CARD_GAP * float(count - 1)) / 2.0
	card.position = Vector2(left + (card_size.x + _CARD_GAP) * float(index), y)
	card.face_color = AppTheme.CREAM
	card.pad = _CARD_PAD
	card.lifted = true
	field.add_child(card)
	return card


func _on_choice(card: PictureCard) -> void:
	if not is_playing():
		return
	if int(card.value) == _answer_count:
		_settle()
		await _complete(card)
		_answer_settled()
		return
	var hint: bool = _wrong_try("sameAsLast" if int(card.value) == _counts[_counts.size() - 2] else "wrongStep")
	card.wobble()
	_play_fx(_tones.try_again())
	if hint:
		for choice: PictureCard in _choices:
			choice.glowing = int(choice.value) == _answer_count
			if choice.glowing:
				_guide_point(choice.get_global_rect())


## The right tower hops into the empty spot, then every tower plays a note in turn.
func _complete(card: PictureCard) -> void:
	card.tappable = false
	card.glowing = false
	_gap.painter = card.painter
	_gap.face_color = AppTheme.CREAM
	_gap.outline = Color.TRANSPARENT
	_gap.lifted = true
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
	await _demo_wait(0.8)
	for card: PictureCard in _choices:
		if int(card.value) == _answer_count:
			await _pointer.tap_at(_center_in_self(card))
			await _complete(card)
	await _demo_wait(0.6)
	_clear_field()
