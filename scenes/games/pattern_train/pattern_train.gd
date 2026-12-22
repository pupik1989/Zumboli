extends RoundGame
## Pattern Train (spotting patterns, "what comes next?"): a train drives in, its wagons carry pictures
## in a repeating pattern (A B A B …) and one wagon is empty. Drag the right picture card into it (or
## just tap the card). Right: the card hops in, every wagon jumps in turn while its picture's note
## plays, so the pattern can be heard too, and the train drives away. Wrong: the card wobbles back to
## try again; after 2 wrong tries the wagons carrying the right picture glow. Only the first try is
## scored, and every train ends up complete. Each train is one trial. A round (a few trains) is also the adaptation block: the
## level only changes between rounds. Each ladder level in PatternConfig changes one field.
## No timers, no time pressure, no score to beat.
## Calm storybook look: cream answer cards, the empty wagon marked in the area colour, and Nuki (the
## Patterns buddy) standing quietly beside the answer cards.

## A card let go this close to where it rests counts as a tap on it (for children who find dragging hard).
const _TAP_DISTANCE: float = 24.0
const _DROP_MARGIN: float = 30.0
const _CARD_GAP: float = 18.0
## Where the train and the cards sit in the play field (shares of its height).
const _TRAIN_TOP: float = 0.12
const _TRAIN_HEIGHT: float = 0.4
const _CARDS_CENTER: float = 0.72
## A note per picture of the pattern (pentatonic steps that sound clearly different).
const _NOTES: Array[int] = [0, 2, 4, 5]
const _BUDDY_MAX: float = 110.0
const _BUDDY_MIN: float = 72.0
const _BUDDY_GAP: float = 12.0

var _train: TrainView
## The train on screen (PatternPuzzle.make()), and the trial's own one, kept while a demo train shows.
var _puzzle: Dictionary = {}
var _trial_puzzle: Dictionary = {}
var _cards: Array[SortItemView] = []
## The right card, on its way into the empty wagon.
var _chosen: SortItemView = null
## Nuki, the Patterns buddy (null without the picture).
var _buddy: TextureRect

var _trains_done: int = 0


func _build_field() -> void:
	_train = TrainView.new()
	_train.accent = area_color()
	field.add_child(_train)
	_add_buddy()
	field.resized.connect(_layout)


func _prepare_session() -> void:
	_trains_done = 0
	await super._prepare_session()
	_layout()


func _keeps_trial() -> bool:
	return true


func _hint_repeats() -> bool:
	return true


# --- Trains -------------------------------------------------------------------------------------

## The train drives in (a new one, or the same one again after "?"), then the cards appear.
func _begin_trial(params: Dictionary) -> void:
	if not _back_again:
		_trial_puzzle = PatternPuzzle.make(params, _rng, (config as PatternConfig).max_wagons)
	_puzzle = _trial_puzzle
	prompt_label.text = Loc.t("What comes next?")
	_clear_cards()
	_train.setup(_puzzle["sequence"], int(_puzzle["gap"]))
	await _train.drive_in()
	await _until_said()
	if _phase != Phase.SHOW:
		return
	_deal_cards(true)


func _cancel_trial() -> void:
	_clear_cards()
	_train.clear()


## The train has driven away; nothing else to clear.
func _after_trial() -> void:
	pass


func _deal_cards(interactive: bool) -> void:
	var choices: Array[SortItem] = _puzzle["choices"]
	var card_size: float = _card_size(choices.size())
	for i: int in choices.size():
		var view: SortItemView = SortItemView.new()
		view.cream = true
		view.setup(choices[i], i, card_size)
		if interactive:
			view.dropped.connect(_on_card_dropped)
		else:
			view.mouse_filter = Control.MOUSE_FILTER_IGNORE
		field.add_child(view)
		_cards.append(view)
	_layout()


func _clear_cards() -> void:
	for view: SortItemView in _cards:
		if is_instance_valid(view) and view.is_alive():
			view.vanish()
	_cards.clear()


func _card_size(count: int) -> float:
	return minf((config as PatternConfig).card_size, (field.size.x - _CARD_GAP * float(count - 1)) / float(maxi(1, count)))


func _layout() -> void:
	_train.position = Vector2(0, field.size.y * _TRAIN_TOP)
	_train.size = Vector2(field.size.x, field.size.y * _TRAIN_HEIGHT)
	if _cards.is_empty():
		return
	var card_size: float = _cards[0].size.x
	var total: float = card_size * float(_cards.size()) + _CARD_GAP * float(_cards.size() - 1)
	var x: float = (field.size.x - total) / 2.0
	for view: SortItemView in _cards:
		view.home = Vector2(x, field.size.y * _CARDS_CENTER - card_size / 2.0)
		if view.is_alive() and not view.is_dragging():
			view.position = view.home
		x += card_size + _CARD_GAP
	_place_buddy(Rect2(Vector2((field.size.x - total) / 2.0, field.size.y * _CARDS_CENTER - card_size / 2.0),
		Vector2(total, card_size)))


## Nuki, the Patterns buddy, stands quietly beside the answer cards (still: nothing to watch). Hidden
## while the "You did it!" panel shows, which has its own cheering buddy.
func _add_buddy() -> void:
	_buddy = HintGuide.cheering_buddy(game_id, _BUDDY_MAX)
	if _buddy == null:
		return
	_buddy.name = "Nuki"
	_buddy.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_buddy.hide()  # shown beside the first cards
	field.add_child(_buddy)
	summary_panel.visibility_changed.connect(func() -> void:
		if summary_panel.visible:
			_buddy.hide())


## Puts Nuki beside the row of answer cards (field coordinates), centred on the row.
func _place_buddy(cards: Rect2) -> void:
	if _buddy == null:
		return
	if summary_panel.visible:
		_buddy.hide()
		return
	HintGuide.place_beside(_buddy, cards, field.size, field.size.y, _BUDDY_MIN, _BUDDY_MAX, _BUDDY_GAP)


func _on_card_dropped(view: SortItemView, at: Vector2) -> void:
	if not is_playing() or not _cards.has(view):
		view.bounce_back(false)
		return
	var tapped: bool = view.position.distance_to(view.home) < _TAP_DISTANCE
	if tapped or _train.gap_rect_global().grow(_DROP_MARGIN).has_point(at):
		_choose(view)
	else:
		view.bounce_back(false)


## The child picked a card for the empty wagon. Only the first try counts.
func _choose(view: SortItemView) -> void:
	var right: bool = view.item == _puzzle["answer"]
	_score_first_try(right)
	if right:
		_settle()
		_chosen = view
		_answer_settled()  # the train is completed in _feedback
		return
	var hint: bool = _wrong_try(PatternPuzzle.mistake_kind(_puzzle, view.item))
	view.bounce_back()
	_play_fx(_tones.try_again())
	if hint:
		_train.hint(_puzzle["answer"])
		# Googi points at the right card below, never at the train (it would hide the pattern).
		for card: SortItemView in _cards:
			if card.item == _puzzle["answer"]:
				_guide_point(card.get_global_rect())
				break


## Right: the card hops into the wagon, the train "sings" its pattern and drives away.
func _feedback(_correct_answer: bool, _quiet: bool) -> void:
	var view: SortItemView = _chosen
	_chosen = null
	_cards.erase(view)
	_clear_cards()
	view.fly_to(_train.wagon_center_global(int(_puzzle["gap"])))
	await _wait(0.32)
	_train.fill_gap()
	_trains_done += 1
	await _sing()
	Juice.praise(prompt_label)
	Juice.star_pop(self)
	_play_fx(_tones.success_chime())
	await _wait(0.35)
	await _train.drive_away()
	_after_trial()


## Every wagon hops in turn with its picture's note, so the pattern can be heard as well as seen.
func _sing() -> void:
	var sequence: Array[SortItem] = _puzzle["sequence"]
	for i: int in sequence.size():
		_train.hop(i)
		var letter: int = PatternPuzzle.letter_index(_puzzle, sequence[i])
		if letter >= 0:
			_play_note(_NOTES[letter % _NOTES.size()])
		await _wait(_train.hop_time() + 0.08)


func _summary_text() -> String:
	return Loc.plural(_trains_done, "You finished 1 train!", "You finished %d trains!")


# --- Demo ---------------------------------------------------------------------------------------

## "Show me how": a train comes in and the finger drags the right card into the empty wagon. Nothing
## here is recorded.
func _run_demo() -> void:
	_puzzle = PatternPuzzle.make(level_params(), _rng, (config as PatternConfig).max_wagons)
	_train.setup(_puzzle["sequence"], int(_puzzle["gap"]))
	await _train.drive_in()
	prompt_label.text = Loc.t("What comes next?")
	_say(Loc.t("Look at the train. What comes next?"))
	_deal_cards(false)
	await _wait(0.6)
	await _until_said()
	var card: SortItemView = null
	for view: SortItemView in _cards:
		if view.item == _puzzle["answer"]:
			card = view
	await _pointer.point_at(_center_in_self(card))
	await _wait(0.3)
	var gap_center: Vector2 = _train.wagon_center_global(int(_puzzle["gap"])) - get_global_rect().position
	await _pointer.drag_to(gap_center, card)
	_cards.erase(card)
	_clear_cards()
	card.fly_to(_train.wagon_center_global(int(_puzzle["gap"])))
	await _wait(0.32)
	_train.fill_gap()
	_pointer.hide()
	await _sing()
	await _train.drive_away()
