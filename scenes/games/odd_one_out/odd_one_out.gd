extends RoundGame
## Odd One Out (looking carefully, visual search): all the cards are the same except one. Tap the one
## that is different. First a different colour, then a different shape, then a different picture,
## and at the top the same picture turned the other way. Only the first try counts; a wrong card
## wobbles, and after two wrong tries the odd one glows and Googi (HintGuide) points at it.
## Level fields: "count" (cards), "columns", "kind" ("color", "shape", "picture", "mirror").

const _SHAPES: Array[int] = [ShapePainter.Shape.CIRCLE, ShapePainter.Shape.SQUARE, ShapePainter.Shape.TRIANGLE,
	ShapePainter.Shape.STAR, ShapePainter.Shape.HEART, ShapePainter.Shape.DIAMOND]
## Pairs of pictures that look alike (the odd one is the other of the pair).
const _LOOK_ALIKES: Array[Array] = [["1f436", "1f431"], ["1f34e", "1f352"], ["1f42f", "1f981"], ["1f43b", "1f43c"],
	["1f697", "1f68c"], ["1f34a", "1f34e"], ["1f430", "1f42d"], ["1f426", "1f99c"], ["1f41f", "1f42c"], ["1f353", "1f352"]]

var _cards: Array[PictureCard] = []
var _odd: PictureCard
var _tries: int = 0


func _rule_text() -> String:
	return Loc.t("Find the one that is different!")


func _begin_trial(params: Dictionary) -> void:
	_tries = 0
	_deal(int(params["count"]), int(params["columns"]), str(params["kind"]), true)
	prompt_label.text = Loc.t("Which one is different?")


func _deal(count: int, columns: int, kind: String, interactive: bool) -> void:
	_clear_field()
	_cards.clear()
	var cells: Array[Rect2] = _grid_cells(count, columns, Rect2(Vector2.ZERO, field.size), 16.0, 200.0)
	var odd_index: int = _rng.randi_range(0, count - 1)
	var colors: Array = ShapePainter.COLORS.keys()
	PicturePool.shuffle(_rng, colors)
	var shapes: Array = _SHAPES.duplicate()
	PicturePool.shuffle(_rng, shapes)
	var pair: Array = _LOOK_ALIKES[_rng.randi() % _LOOK_ALIKES.size()].duplicate()
	PicturePool.shuffle(_rng, pair)
	var turned: String = PicturePool.ASYMMETRIC[_rng.randi() % PicturePool.ASYMMETRIC.size()]
	for i: int in count:
		var odd: bool = i == odd_index
		var card: PictureCard
		match kind:
			"color":
				card = _add_card("", cells[i])
				card.painter = ShapePainter.painter(int(shapes[0]), ShapePainter.COLORS[str(colors[1 if odd else 0])])
			"shape":
				card = _add_card("", cells[i])
				card.painter = ShapePainter.painter(int(shapes[1 if odd else 0]), ShapePainter.COLORS[str(colors[0])])
			"picture":
				card = _add_card(str(pair[1 if odd else 0]), cells[i])
			_:
				card = _add_card(turned, cells[i])
				card.mirrored = odd
		card.value = odd
		card.tappable = interactive
		card.pressed.connect(_on_card)
		card.appear(i * 0.02)
		_cards.append(card)
		if odd:
			_odd = card


func _on_card(card: PictureCard) -> void:
	if not is_playing():
		return
	if bool(card.value):
		_guide_leave()
		card.glowing = false
		card.pop()
		_play_fx(_tones.success_chime())
		await _wait(0.5)
		_answer(_tries == 0, true)
		return
	_tries += 1
	_count_error("sameAsOthers")
	card.wobble()
	_play_fx(_tones.try_again())
	if _tries == 2:
		_count_hint_shown()
		_odd.glowing = true
		_guide_point(_odd.get_global_rect())


func _run_demo() -> void:
	prompt_label.text = Loc.t("Which one is different?")
	_say(Loc.t("They are all the same, but one is different. Tap it!"))
	_deal(4, 2, "color", false)
	await _wait(0.8)
	await _until_said()
	await _pointer.tap_at(_center_in_self(_odd))
	_odd.pop()
	_play_fx(_tones.success_chime())
	await _wait(0.8)
	_clear_field()
