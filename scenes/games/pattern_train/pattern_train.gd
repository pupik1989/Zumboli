extends MiniGame
## Pattern Train (spotting patterns, "what comes next?"): a train drives in, its wagons carry pictures
## in a repeating pattern (A B A B …) and one wagon is empty. Drag the right picture card into it (or
## just tap the card). Right: the card hops in, every wagon jumps in turn while its picture's note
## plays, so the pattern can be heard too, and the train drives away. Wrong: the card wobbles back to
## try again; after 2 wrong tries the wagons carrying the right picture glow. Only the first try is
## scored, and every train ends up complete. A round (a few trains) is also the adaptation block: the
## level only changes between rounds. Each ladder level in PatternConfig changes one field.
## No timers, no time pressure, no score to beat.
## Calm storybook look: cream answer cards, the empty wagon marked in the area colour, and Nuki (the
## Patterns buddy) standing quietly beside the answer cards.

enum Phase { IDLE, DEMO, PLAY, ANSWERED, DONE }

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

@export var config: PatternConfig
@export var field: Control
@export var prompt_label: Label
@export var progress_dots: ProgressDots
@export var home_button: Button
@export var help_button: Button

var _phase: Phase = Phase.IDLE
var _pointer: DemoPointer
var _train: TrainView
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
## The train on screen (PatternPuzzle.make()).
var _puzzle: Dictionary = {}
var _cards: Array[SortItemView] = []
## Wrong tries on the current train (kept across a "?" replay, so its first try is scored once).
var _tries: int = 0
var _shown_ms: int = 0
## Nuki, the Patterns buddy (null without the picture).
var _buddy: TextureRect

var _round: int = 0
var _train_in_round: int = 0
var _trains_done: int = 0
var _correct: int = 0
var _incorrect: int = 0
var _round_results: Array[bool] = []
## First-try times in the current round only, for the pace check.
var _round_rts: Array[float] = []


func _ready() -> void:
	home_button.pressed.connect(_go_home)
	summary_home_button.pressed.connect(_go_home)
	play_again_button.pressed.connect(_start_session)
	help_button.pressed.connect(_on_help_pressed)
	BigButton.dress_top_bar(home_button, help_button, prompt_label, area_color())
	progress_dots.area_color = area_color()
	BigButton.dress_summary(play_again_button, summary_home_button, game_id)
	_train = TrainView.new()
	_train.accent = area_color()
	field.add_child(_train)
	_add_buddy()
	field.resized.connect(_layout)
	_pointer = DemoPointer.new()
	add_child(_pointer)
	_rng.randomize()
	_start_session()


func _session_ladder() -> Vector4i:
	return Vector4i(1, config.levels.size(), config.up_after_good_rounds, config.down_after_hard_rounds)


func _prepare_session() -> void:
	_set_phase(Phase.IDLE)  # a finished session left it at DONE, which would stall the new one
	_round = 0
	_trains_done = 0
	_correct = 0
	_incorrect = 0
	_round_rts.clear()
	progress_dots.setup(ProgressDots.steps_for(_session_length * config.trains_per_round, _session_length))
	await get_tree().process_frame  # let the field get its size
	_layout()


func _before_counted_play(first_time: bool) -> void:
	if first_time:
		await _run_demo()


func _play_session(token: int) -> void:
	if token != _session_token or not is_inside_tree():
		return
	_begin_round()


func _level_params() -> PatternLevel:
	return config.levels[_session.level() - 1]


# --- Rounds and trains --------------------------------------------------------------------------

func _begin_round() -> void:
	_train_in_round = 0
	_round_results.clear()
	prompt_label.text = Loc.t("What comes next?")
	_next_train()


func _next_train() -> void:
	if _phase == Phase.DONE:
		return
	if _train_in_round >= config.trains_per_round:
		_end_round()
		return
	_puzzle = PatternPuzzle.make(_level_params(), _rng, config.max_wagons)
	_tries = 0
	_show_puzzle()


## The train drives in, then the cards appear and the child can choose.
func _show_puzzle() -> void:
	_set_phase(Phase.IDLE)
	_clear_cards()
	_train.setup(_puzzle["sequence"], int(_puzzle["gap"]))
	await _train.drive_in()
	await _until_said()
	_deal_cards(true)
	_shown_ms = Time.get_ticks_msec()
	_set_phase(Phase.PLAY)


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
	return minf(config.card_size, (field.size.x - _CARD_GAP * float(count - 1)) / float(maxi(1, count)))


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
	if _phase != Phase.PLAY or not _cards.has(view):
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
	if _tries == 0:
		var rt: float = float(Time.get_ticks_msec() - _shown_ms)
		_session.add_reaction_time(rt)
		_round_rts.append(rt)
		_round_results.append(right)
		if right:
			_correct += 1
		else:
			_incorrect += 1
	if right:
		_guide_leave()
		_complete_train(view)
		return
	_tries += 1
	_count_error(PatternPuzzle.mistake_kind(_puzzle, view.item))
	view.bounce_back()
	_play_fx(_tones.try_again())
	if _tries >= config.hint_after_wrong:
		_train.hint(_puzzle["answer"])
		_count_hint_shown()
		# Googi points at the right card below, never at the train (it would hide the pattern).
		for card: SortItemView in _cards:
			if card.item == _puzzle["answer"]:
				_guide_point(card.get_global_rect())
				break


## Right: the card hops into the wagon, the train "sings" its pattern and drives away.
func _complete_train(view: SortItemView) -> void:
	_set_phase(Phase.ANSWERED)
	_cards.erase(view)
	_clear_cards()
	view.fly_to(_train.wagon_center_global(int(_puzzle["gap"])))
	await _wait(0.32)
	_train.fill_gap()
	_trains_done += 1
	_train_in_round += 1
	progress_dots.show_fraction((float(_round) + float(_train_in_round) / float(config.trains_per_round)) / float(maxi(1, _session_length)))
	await _sing()
	Juice.praise(prompt_label)
	Juice.star_pop(self)
	_play_fx(_tones.success_chime())
	await _wait(0.35)
	await _train.drive_away()
	_next_train()


## Every wagon hops in turn with its picture's note, so the pattern can be heard as well as seen.
func _sing() -> void:
	var sequence: Array[SortItem] = _puzzle["sequence"]
	for i: int in sequence.size():
		_train.hop(i)
		_play_note(PatternPuzzle.letter_index(_puzzle, sequence[i]))
		await _wait(_train.hop_time() + 0.08)


## A good round moves the level up, a hard round moves it down, anything in between keeps it.
func _end_round() -> void:
	var accuracy: float = float(_round_results.count(true)) / float(maxi(1, _round_results.size()))
	_judge_round(accuracy, config.good_round_accuracy, config.hard_round_accuracy, _round_rts,
			config.slow_rt_ms * _pace, config.max_rt_variation)
	_round_rts.clear()
	_round += 1
	progress_dots.show_fraction(float(_round) / float(maxi(1, _session_length)))
	if _round >= _session_length:
		_finish_session()
		return
	_begin_round()


func _end_play() -> void:
	_set_phase(Phase.DONE)
	prompt_label.text = ""


func _summary_text() -> String:
	return Loc.plural(_trains_done, "You finished 1 train!", "You finished %d trains!")


# --- MiniGame overrides (used for finished games and for games left part-way) ---------------------

func _game_config() -> GameConfig:
	return config


## The result so far, built from the current counters.
func _make_result() -> GameResult:
	var result: GameResult = _session.result(Time.get_ticks_msec())
	result.total_trials = _correct + _incorrect
	result.correct_answers = _correct
	result.incorrect_answers = _incorrect
	_add_process_counts(result)
	return result


func _counted_trials() -> int:
	return _correct + _incorrect


# --- Demo ---------------------------------------------------------------------------------------

## "?": the train on screen is put away (its first try, if made, stays scored once), the demo plays,
## then the same train comes back.
func _on_help_pressed() -> void:
	if _phase != Phase.PLAY:
		return
	_count_help_request()
	var puzzle: Dictionary = _puzzle
	_clear_cards()
	_train.clear()
	await _run_demo()
	_puzzle = puzzle
	prompt_label.text = Loc.t("What comes next?")
	_show_puzzle()


## "Show me how": a train comes in and the finger drags the right card into the empty wagon. Nothing
## here is recorded.
func _run_demo() -> void:
	_set_phase(Phase.DEMO)
	_puzzle = PatternPuzzle.make(_level_params(), _rng, config.max_wagons)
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
	prompt_label.text = Loc.t("Your turn!")
	await _train.drive_away()
	await _until_said()


# --- Helpers ------------------------------------------------------------------------------------

func _set_phase(phase: Phase) -> void:
	_phase = phase
	help_button.disabled = phase != Phase.PLAY


func _play_note(letter: int) -> void:
	if config.sound_enabled and letter >= 0:
		_note_player.stream = _tones.tile_note(_NOTES[letter % _NOTES.size()])
		_note_player.play()
