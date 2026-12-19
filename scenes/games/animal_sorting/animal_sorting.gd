extends MiniGame
## Animal Sorting (classification and selective attention): one picture card at a time, drag it into
## the right basket (or tap the basket). A wrong basket sends the card gently back to try again;
## only the first try is scored, and every card ends up sorted. A round (one set of baskets and a
## handful of cards) is also the adaptation block: the level, and with it the baskets, only changes
## between rounds. Each ladder level in AnimalSortingConfig changes one field.
## No timers, no time pressure, no score to beat.

enum Phase { IDLE, DEMO, INTRO, PLAY, DONE }

const _NEXT_ITEM_DELAY: float = 0.45
const _BASKET_GAP: float = 16.0
const _MAX_BASKET_WIDTH: float = 240.0
const _DROP_MARGIN: float = 24.0
const _MAX_SAME_CATEGORY_IN_A_ROW: int = 2

@export var config: AnimalSortingConfig
@export var field: Control
@export var prompt_label: Label
@export var progress_dots: ProgressDots
@export var home_button: Button
@export var help_button: Button
@export var summary_panel: Control
@export var summary_label: Label
@export var play_again_button: Button
@export var summary_home_button: Button

var _phase: Phase = Phase.IDLE
var _pointer: DemoPointer
var _next_timer: Timer
var _tones: ToneBank = ToneBank.new()
var _note_player: AudioStreamPlayer
var _fx_player: AudioStreamPlayer
var _baskets: Array[SortBasket] = []
var _baskets_level: int = 0
## This round's cards: {"item": SortItem, "category": int}.
var _deck: Array[Dictionary] = []
var _deck_index: int = 0
var _current: SortItemView = null
var _tries: int = 0
var _demo_requested: bool = false

var _round: int = 0
var _sorted: int = 0
var _correct: int = 0
var _incorrect: int = 0
var _hit_streak: int = 0
var _round_results: Array[bool] = []
## First-try times in the current round only, for the pace check.
var _round_rts: Array[float] = []
## From the age group (AbilityEngine plan): above 1 allows more time before a round counts as slow.
var _pace: float = 1.0
## Rounds in this session (fewer for younger children).
var _rounds: int = 3


func _ready() -> void:
	home_button.pressed.connect(_go_home)
	summary_home_button.pressed.connect(_go_home)
	play_again_button.pressed.connect(_start_session)
	help_button.pressed.connect(_on_help_pressed)
	BigButton.dress_top_bar(home_button, help_button, prompt_label)
	BigButton.dress_summary(play_again_button, summary_home_button, game_id)
	field.resized.connect(_layout)

	_pointer = DemoPointer.new()
	add_child(_pointer)
	_next_timer = Timer.new()
	_next_timer.one_shot = true
	_next_timer.timeout.connect(_next_item)
	add_child(_next_timer)
	_note_player = AudioStreamPlayer.new()
	_fx_player = AudioStreamPlayer.new()
	add_child(_note_player)
	add_child(_fx_player)
	_start_session()


func _start_session() -> void:
	summary_panel.hide()
	var plan: Dictionary = GameState.session_plan(game_id)
	_session = GameSession.new(game_id, plan, 1, config.levels.size(), config.up_after_good_rounds, config.down_after_hard_rounds)
	_pace = float(plan["pace"])
	_rounds = AgeGroups.scaled_count(config.rounds_per_session, str(plan["group"]), 2)
	_round = 0
	_sorted = 0
	_correct = 0
	_incorrect = 0
	_reset_process_counts()
	_hit_streak = 0
	_round_results.clear()
	_round_rts.clear()
	_baskets_level = 0
	progress_dots.setup(_rounds)
	_demo_requested = not GameState.has_flag(_demo_flag())
	await get_tree().process_frame  # let the field get its size
	_prepare_round()
	if _demo_requested:
		await _run_demo()
	_session.begin(Time.get_datetime_string_from_system(true), Time.get_ticks_msec())
	await _intro_round()
	_begin_play()


func _level_params() -> AnimalSortingLevel:
	return config.levels[_session.level() - 1]


func _begin_play() -> void:
	if _phase == Phase.DONE:
		return
	_set_phase(Phase.PLAY)
	prompt_label.text = Loc.t("Sort them!")
	_next_item()


# --- Rounds -------------------------------------------------------------------------------------

## Deals this round's cards and, if the level changed, puts out new baskets.
func _prepare_round() -> void:
	var params: AnimalSortingLevel = _level_params()
	if _baskets_level != _session.level():
		_build_baskets(params)
		_baskets_level = _session.level()
	_deck = deal(params, _MAX_SAME_CATEGORY_IN_A_ROW)
	_deck_index = 0
	_tries = 0
	_round_results.clear()


func _build_baskets(params: AnimalSortingLevel) -> void:
	for basket: SortBasket in _baskets:
		basket.queue_free()
	_baskets.clear()
	var count: int = params.basket_count
	var width: float = minf(_MAX_BASKET_WIDTH, (field.size.x - _BASKET_GAP * float(count - 1)) / float(count))
	for i: int in count:
		var basket: SortBasket = SortBasket.new()
		basket.setup(params.category_set.categories[i], i, width)
		basket.pressed.connect(_on_basket_pressed)
		field.add_child(basket)
		_baskets.append(basket)
	_layout()


func _layout() -> void:
	if _baskets.is_empty():
		return
	var width: float = _baskets[0].size.x
	var total: float = width * float(_baskets.size()) + _BASKET_GAP * float(_baskets.size() - 1)
	var x: float = (field.size.x - total) / 2.0
	for basket: SortBasket in _baskets:
		basket.position = Vector2(x, field.size.y - basket.size.y)
		x += width + _BASKET_GAP
	if _current != null and _current.is_alive() and not _current.is_dragging():
		_place_card(_current)


## Names each basket while it hops ("Animals, vehicles or food?"). Not interactive.
func _intro_round() -> void:
	_set_phase(Phase.INTRO)
	var names: PackedStringArray = PackedStringArray()
	for basket: SortBasket in _baskets:
		names.append(Loc.t(basket.category.name))
	var spoken: String = Loc.t("%s or %s?") % [", ".join(names.slice(0, names.size() - 1)), names[names.size() - 1]]
	prompt_label.text = spoken[0].to_upper() + spoken.substr(1)
	for basket: SortBasket in _baskets:
		basket.highlight()
		await _wait(0.7)
	await _wait(0.3)
	# The first card waits until every basket has been named.
	await _until_said()


## Builds the round's cards: evenly spread over the active categories, no repeats where possible,
## shuffled so the same category never comes more than `max_run` times in a row.
static func deal(params: AnimalSortingLevel, max_run: int) -> Array[Dictionary]:
	var count: int = params.basket_count
	var pools: Array[Array] = []
	for i: int in count:
		var pool: Array = params.category_set.categories[i].items.duplicate()
		pool.shuffle()
		pools.append(pool)
	var order: Array[int] = []
	for n: int in params.items_per_round:
		order.append(n % count)
	order.shuffle()
	_limit_runs(order, max_run)
	var deck: Array[Dictionary] = []
	var used: Array[int] = []
	used.resize(count)
	used.fill(0)
	for category: int in order:
		var pool: Array = pools[category]
		var item: SortItem = pool[used[category] % pool.size()]
		used[category] += 1
		deck.append({"item": item, "category": category})
	return deck


## Swaps entries forward until no value repeats more than `max_run` times in a row.
static func _limit_runs(order: Array[int], max_run: int) -> void:
	for attempt: int in 50:
		var fixed: bool = true
		var run: int = 1
		for i: int in range(1, order.size()):
			run = run + 1 if order[i] == order[i - 1] else 1
			if run > max_run:
				fixed = false
				var j: int = randi_range(0, order.size() - 1)
				var tmp: int = order[i]
				order[i] = order[j]
				order[j] = tmp
				break
		if fixed:
			return


# --- Cards --------------------------------------------------------------------------------------

func _next_item() -> void:
	if _phase != Phase.PLAY or _current != null:
		return
	if _deck_index >= _deck.size():
		_end_round()
		return
	var card: Dictionary = _deck[_deck_index]
	_current = _make_card(card["item"] as SortItem, int(card["category"]))
	_current.dropped.connect(_on_item_dropped)


func _make_card(item: SortItem, category: int) -> SortItemView:
	var view: SortItemView = SortItemView.new()
	view.setup(item, category, _item_side())
	_place_card(view)
	field.add_child(view)
	return view


## The card as big as the config allows, but always leaving room above the baskets (and on a wide
## screen no wider than half the field).
func _item_side() -> float:
	var basket_top: float = field.size.y - (_baskets[0].size.y if not _baskets.is_empty() else 0.0)
	return maxf(120.0, minf(config.item_size, minf(field.size.x * 0.5, basket_top * 0.75)))


## The card rests centred in the open space above the baskets.
func _place_card(view: SortItemView) -> void:
	var basket_top: float = field.size.y - (_baskets[0].size.y if not _baskets.is_empty() else 0.0)
	view.home = Vector2((field.size.x - view.size.x) / 2.0, maxf(0.0, (basket_top - view.size.y) * 0.45))
	view.position = view.home


func _on_item_dropped(view: SortItemView, at: Vector2) -> void:
	if _phase != Phase.PLAY or view != _current:
		return
	var basket: SortBasket = _basket_at(at)
	if basket == null:
		view.bounce_back(false)
	else:
		_choose(basket)


func _on_basket_pressed(basket: SortBasket) -> void:
	if _phase != Phase.PLAY or _current == null or not _current.is_alive():
		return
	_choose(basket)


func _basket_at(global_point: Vector2) -> SortBasket:
	for basket: SortBasket in _baskets:
		if basket.get_global_rect().grow(_DROP_MARGIN).has_point(global_point):
			return basket
	return null


## The child picked a basket for the current card. Only the first try counts.
func _choose(basket: SortBasket) -> void:
	var view: SortItemView = _current
	var right: bool = basket.index == view.category_index
	if _tries == 0:
		var rt: float = float(Time.get_ticks_msec() - view.shown_ms)
		_session.add_reaction_time(rt)
		_round_rts.append(rt)
		_round_results.append(right)
		if right:
			_correct += 1
		else:
			_incorrect += 1
	if right:
		_current = null
		_deck_index += 1
		_tries = 0  # kept across a "?" re-deal, so a card's first try is only ever scored once
		_sorted += 1
		_guide_leave()
		view.fly_to(basket.drop_point())
		basket.accept()
		_play_fx(_tones.pop())
		_play_note(_hit_streak)
		_hit_streak += 1
		progress_dots.show_fraction((float(_round) + float(_deck_index) / float(maxi(1, _deck.size()))) / float(maxi(1, _rounds)))
		_next_timer.start(_NEXT_ITEM_DELAY)
	else:
		_tries += 1
		# Which category went into which basket (every wrong try), e.g. "sea animals->flying animals".
		_count_error("%s->%s" % [_baskets[view.category_index].category.name, basket.category.name])
		_hit_streak = 0
		view.bounce_back()
		_play_fx(_tones.try_again())
		if _tries >= config.hint_after_wrong:
			_baskets[view.category_index].wiggle()
			_count_hint_shown()
			_guide_point(_baskets[view.category_index].get_global_rect())


## A good round moves the level up, a hard round moves it down, anything in between keeps it.
func _end_round() -> void:
	var accuracy: float = float(_round_results.count(true)) / float(maxi(1, _round_results.size()))
	var hold: String = PaceCheck.hold_reason(_round_rts, config.slow_rt_ms * _pace, config.max_rt_variation)
	_round_rts.clear()
	if accuracy >= config.good_round_accuracy:
		_session.judge(true, hold)
	elif accuracy < config.hard_round_accuracy:
		_session.judge(false)
	_round += 1
	progress_dots.show_fraction(float(_round) / float(maxi(1, _rounds)))
	if _round >= _rounds:
		_finish_session()
		return
	var new_baskets: bool = _baskets_level != _session.level()
	_prepare_round()
	if new_baskets:
		await _intro_round()
	_begin_play()


func _finish_session() -> void:
	_next_timer.stop()
	_set_phase(Phase.DONE)
	var result: GameResult = _make_result()
	_record(result, _level_now(), _level_decisions())
	finished.emit(result)
	if in_playlist:
		return  # the Adventure path shows the walk to the next stop instead

	prompt_label.text = ""
	summary_label.text = Loc.t("You did it!") + "\n" + Loc.plural(_sorted, "You sorted 1 thing!", "You sorted %d things!")
	summary_panel.show()
	Juice.summary_in(summary_panel, summary_label, play_again_button, summary_home_button)
	_play_fx(_tones.celebration())
	Confetti.burst(self)


# --- MiniGame overrides (used for finished games and for games left part-way) ---------------------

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


func _is_done() -> bool:
	return _phase == Phase.DONE


# --- Demo ---------------------------------------------------------------------------------------

func _on_help_pressed() -> void:
	if _phase != Phase.PLAY:
		return
	_count_help_request()
	# The card on screen is put away unscored and dealt again afterwards.
	_next_timer.stop()
	if _current != null:
		_current.vanish()
		_current = null
	await _run_demo()
	_begin_play()


## "Show me how": the finger drags a card into its basket. Nothing here is recorded.
func _run_demo() -> void:
	_demo_requested = false
	_set_phase(Phase.DEMO)
	var category: SortCategory = _baskets[0].category
	var view: SortItemView = _make_card(category.items[randi() % category.items.size()], 0)
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prompt_label.text = Loc.t("Put it where it belongs!")
	_say(Loc.t("Put it where it belongs!"))
	await _wait(0.9)
	await _until_said()
	await _pointer.point_at(_center_in_self(view))
	await _wait(0.3)
	var target: Vector2 = _baskets[0].drop_point() - get_global_rect().position
	await _pointer.drag_to(target, view)
	view.fly_to(_baskets[0].drop_point())
	_baskets[0].accept()
	_play_note(0)
	await _wait(0.8)
	_pointer.hide()
	prompt_label.text = Loc.t("Your turn!")
	await _wait(1.0)
	await _until_said()
	GameState.set_flag(_demo_flag())


func _center_in_self(control: Control) -> Vector2:
	return control.get_global_rect().get_center() - get_global_rect().position


# --- Helpers ------------------------------------------------------------------------------------

func _set_phase(phase: Phase) -> void:
	_phase = phase
	help_button.disabled = phase != Phase.PLAY


func _play_note(step: int) -> void:
	if config.sound_enabled:
		_note_player.stream = _tones.tile_note(step % 6)
		_note_player.play()


func _play_fx(stream: AudioStreamWAV) -> void:
	if config.sound_enabled:
		_fx_player.stream = stream
		_fx_player.play()


func _say(text: String) -> void:
	if config.speak_prompts:
		Speech.say(text)


func _demo_flag() -> String:
	return game_id + ".demo-seen"


## Waits using a child Timer, so pending waits are dropped safely if this scene is freed.
func _wait(seconds: float) -> void:
	var timer: Timer = Timer.new()
	timer.one_shot = true
	add_child(timer)
	timer.start(seconds)
	await timer.timeout
	timer.queue_free()
