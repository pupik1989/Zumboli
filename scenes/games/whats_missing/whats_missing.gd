extends RoundGame
## What's Missing? (visual memory): a few pictures are shown; the cards turn over, one picture goes
## away, the others turn back. Which one went away? Tap it among the choice cards below. Only the
## first try counts; a wrong card wobbles, and after one wrong try the right card glows.
## Level fields: "items" (pictures shown), "look" (seconds to look, times the age group's pace),
## "choices" (choice cards).

const _BOARD_SHARE: float = 0.58

var _board: Array[PictureCard] = []
var _choices: Array[PictureCard] = []
var _missing: String = ""
var _gap: PictureCard
var _tries: int = 0


func _rule_text() -> String:
	return Loc.t("Look well. Which one goes away?")


func _begin_trial(params: Dictionary) -> void:
	_tries = 0
	await _show_and_hide(int(params["items"]), float(params["look"]) * _pace, int(params["choices"]), true)
	prompt_label.text = Loc.t("What's missing?")


## Lays out the pictures, waits `look` seconds, turns them over, takes one away and turns the rest
## back, then deals the choice cards.
func _show_and_hide(count: int, look: float, choice_count: int, interactive: bool) -> void:
	_clear_field()
	_board.clear()
	_choices.clear()
	var codes: Array[String] = PicturePool.pick(_rng, count + choice_count)
	var shown: Array[String] = codes.slice(0, count)
	var columns: int = mini(count, 4) if count != 5 and count != 6 else 3
	var cells: Array[Rect2] = _grid_cells(count, columns, Rect2(Vector2.ZERO, Vector2(field.size.x, field.size.y * _BOARD_SHARE)), 18.0, 190.0)
	for i: int in count:
		var card: PictureCard = _add_card(shown[i], cells[i])
		card.tappable = false
		card.appear(i * 0.05)
		_board.append(card)
	prompt_label.text = Loc.t("Look!")
	await _wait(look)
	for card: PictureCard in _board:
		card.flip(false)
	await _wait(0.5)
	var gone: int = _rng.randi_range(0, count - 1)
	_missing = shown[gone]
	_gap = _board[gone]
	_gap.texture = PicturePool.question_texture()
	_gap.face_color = Color(1, 1, 1, 0.35)
	_gap.empty_slot = Art.ui_art("L-11_empty_card") != null
	_play_fx(_tones.shush())
	await _wait(0.5)
	for card: PictureCard in _board:
		card.flip(true)
	await _wait(0.4)
	var options: Array[String] = [_missing]
	options.append_array(codes.slice(count, count + choice_count - 1))
	PicturePool.shuffle(_rng, options)
	var row: Array[Rect2] = _grid_cells(options.size(), options.size(),
		Rect2(Vector2(0, field.size.y * (_BOARD_SHARE + 0.04)), Vector2(field.size.x, field.size.y * (0.96 - _BOARD_SHARE))), 18.0, 170.0)
	for i: int in options.size():
		var card: PictureCard = _add_card(options[i], row[i])
		card.value = options[i]
		card.tappable = interactive
		card.face_color = Color(1.0, 0.96, 0.82)
		card.pressed.connect(_on_choice)
		card.appear(i * 0.06)
		_choices.append(card)


func _on_choice(card: PictureCard) -> void:
	if not is_playing():
		return
	if str(card.value) == _missing:
		_settle()
		_fill_gap(card)
		_play_fx(_tones.success_chime())
		await _wait(0.6)
		_answer(_tries == 0, true)
		return
	_tries += 1
	_count_error("wrongPicture" if _tries == 1 else "wrongAgain")
	card.wobble()
	_play_fx(_tones.try_again())
	if _tries == 1:
		_count_hint_shown()
		for choice: PictureCard in _choices:
			choice.glowing = str(choice.value) == _missing
			if choice.glowing:
				_guide_point(choice.get_global_rect())


## The right card hops back into its place.
func _fill_gap(card: PictureCard) -> void:
	card.tappable = false
	card.glowing = false
	var tween: Tween = create_tween()
	tween.tween_property(card, "position", _gap.position + (_gap.size - card.size) / 2.0, 0.3).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(func() -> void:
		_gap.texture = card.texture
		_gap.face_color = Color(1, 1, 1, 0.92)
		_gap.empty_slot = false
		_gap.queue_redraw()
		_gap.pop()
		card.vanish())


func _run_demo() -> void:
	_say(Loc.t("Look at the pictures. One will go away!"))
	await _until_said()
	await _show_and_hide(3, 2.5, 3, false)
	prompt_label.text = Loc.t("What's missing?")
	var right: PictureCard = null
	for card: PictureCard in _choices:
		if str(card.value) == _missing:
			right = card
	await _wait(0.4)
	await _pointer.tap_at(_center_in_self(right))
	_fill_gap(right)
	_play_fx(_tones.success_chime())
	await _wait(1.0)
	await _until_said()
	_clear_field()
