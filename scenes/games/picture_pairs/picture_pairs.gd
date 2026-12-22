extends RoundGame
## Picture Pairs (memory for places): cards lie face down; turn two at a time to find the pairs. A
## pair stays face up; two different cards turn back over. A board is one trial: it counts as right
## when the child needed no more wrong turns than the board has pairs. Low levels let the child peek
## at all the cards first. Level fields: "pairs", "columns", "peek" (seconds face up first, 0 = none).

const _TURN_BACK: float = 0.9

var _cards: Array[PictureCard] = []
var _open: Array[PictureCard] = []
var _matched: int = 0
var _pairs: int = 0
var _pairs_found: int = 0
## Ignores taps while two unmatched cards are turning back.
var _busy: bool = false


func _rule_text() -> String:
	return Loc.t("Find the pairs!")


func _begin_trial(params: Dictionary) -> void:
	_pairs = int(params["pairs"])
	_deal(_pairs, int(params["columns"]), true)
	var peek: float = float(params.get("peek", 0.0)) * _pace
	if peek > 0.0:
		prompt_label.text = Loc.t("Look!")
		for card: PictureCard in _cards:
			card.face_up = true
		await _wait(peek)
		for card: PictureCard in _cards:
			card.flip(false)
		await _wait(0.3)
	prompt_label.text = Loc.t("Find the pairs!")


func _misses_allowed(params: Dictionary) -> int:
	return int(params["pairs"])


func _deal(pairs: int, columns: int, interactive: bool) -> void:
	_clear_field()
	_cards.clear()
	_open.clear()
	_matched = 0
	_busy = false
	var codes: Array[String] = PicturePool.pick(_rng, pairs)
	var values: Array = []
	for i: int in pairs:
		values.append(i)
		values.append(i)
	PicturePool.shuffle(_rng, values)
	var cells: Array[Rect2] = _grid_cells(values.size(), columns, Rect2(Vector2.ZERO, field.size), 16.0, 200.0)
	for i: int in values.size():
		var card: PictureCard = _add_card(codes[int(values[i])], cells[i])
		card.value = values[i]
		card.face_up = false
		card.tappable = interactive
		card.pressed.connect(_on_card_pressed)
		card.appear(i * 0.03)
		_cards.append(card)


func _on_card_pressed(card: PictureCard) -> void:
	if not is_playing() or _busy or card.face_up:
		return
	card.flip(true)
	_play_fx(_tones.card_flip())
	_play_note(int(card.value) % 9)
	_open.append(card)
	if _open.size() < 2:
		return
	var first: PictureCard = _open[0]
	var second: PictureCard = _open[1]
	_open.clear()
	if first.value == second.value:
		first.tappable = false
		second.tappable = false
		_matched += 1
		_pairs_found += 1
		if _matched == _pairs:
			_settle()
		await _wait(0.25)
		first.pop()
		second.pop()
		_play_fx(_tones.success_chime())
		if _matched == _pairs:
			await _wait(0.5)
			_answer_settled()
		return
	_wrong_try("noMatch")
	_busy = true
	await _wait(_TURN_BACK)
	first.flip(false)
	second.flip(false)
	await _wait(0.25)
	_busy = false


func _summary_text() -> String:
	return Loc.plural(_pairs_found, "You found 1 pair!", "You found %d pairs!")


func _run_demo() -> void:
	prompt_label.text = Loc.t("Find the pairs!")
	_say(Loc.t("Turn two cards. Find two the same!"))
	_deal(2, 2, false)
	await _wait(0.6)
	await _until_said()
	var first: PictureCard = _cards[0]
	var partner: PictureCard = null
	for card: PictureCard in _cards:
		if card != first and card.value == first.value:
			partner = card
	await _pointer.tap_at(_center_in_self(first))
	await first.flip(true)
	await _wait(0.3)
	await _pointer.tap_at(_center_in_self(partner))
	await partner.flip(true)
	first.pop()
	partner.pop()
	_play_fx(_tones.success_chime())
	prompt_label.text = Loc.t("A pair!")
	await _wait(0.8)
	await _until_said()
	_clear_field()
