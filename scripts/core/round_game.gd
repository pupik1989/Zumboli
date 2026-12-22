class_name RoundGame
extends MiniGame
## Base for the round games. It builds the screen in code (top bar with Home, progress and "?", a
## prompt, the play field, the "You did it!" panel) and fills in MiniGame's session hooks, so each
## game only supplies its trials:
## - the plan, ladder and session length come from MiniGame, over config.levels;
## - rounds of `trials_per_round` trials; a round is the adaptation block (PaceCheck holds a step up);
## - the demo on the first session and on "?", never recorded;
## - the GameResult, saved by MiniGame, and `finished` for the Adventure path.
## No timers shown, no scores to beat, gentle feedback.
##
## A game overrides:
##   _begin_trial(params)  coroutine: builds and shows one trial; returns when the child may answer.
##   _cancel_trial()       clears the trial on screen ("?" was pressed during it).
##   _run_demo()           coroutine: "show me how", with `_pointer`; nothing in it is recorded.
##   _rule_text()          the short rule shown and said before play ("" for none).
##   _summary_text()       optional: the line under "You did it!".
##   _misses_allowed(params)  optional: wrong tries a trial may have and still count as right.
##   _build_field()        optional: what stays in the field for the whole session, made once.
##   _begin_round(params)  optional coroutine: what a round needs before its first trial.
##   _trials_in_round(params)  optional: trials in this level's rounds (config.trials_per_round).
##   _keeps_trial()        optional: true if "?" brings the same trial back instead of a new one.
## and calls `_answer(correct)` once the child has finished a trial. Only the first answer of a
## trial is scored; a game that lets the child try again reports each `_wrong_try(kind)` (true: show the
## hint now), and at the finishing tap calls `_settle()`: from then on taps and "?" do nothing and the
## response time has stopped. After its animation it calls `_answer_settled()`. A game that
## scores the first try at once, not at the finishing tap, calls `_score_first_try(correct)` at each try.

enum Phase { IDLE, DEMO, SHOW, PLAY, FEEDBACK, DONE }

const _FEEDBACK_TIME: float = 0.9
const _PRAISE: Array[String] = ["Great job!", "Well done!", "Yes!"]

signal _trial_done(outcome: Dictionary)

@export var config: RoundGameConfig

## Where the game puts its trial (fills the screen under the prompt).
var field: Control
var prompt_label: Label
var _progress_dots: ProgressDots
var _home_button: Button
var _help_button: Button

var _phase: Phase = Phase.IDLE
var _pointer: DemoPointer
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _round: int = 0
var _trial_in_round: int = 0
var _round_trials: int = 1
## The trial on screen is already scored (see _score_first_try).
var _scored: bool = false
## The trial on screen comes back after "?" (see _keeps_trial).
var _back_again: bool = false
var _correct: int = 0
var _incorrect: int = 0
var _round_results: Array[bool] = []
var _round_rts: Array[float] = []


func _ready() -> void:
	layout_direction = Control.LAYOUT_DIRECTION_LTR
	_build_screen()
	_home_button.pressed.connect(_go_home)
	summary_home_button.pressed.connect(_go_home)
	play_again_button.pressed.connect(_start_session)
	_help_button.pressed.connect(_on_help_pressed)
	BigButton.dress_top_bar(_home_button, _help_button, prompt_label, area_color())
	BigButton.dress_summary(play_again_button, summary_home_button, game_id)
	_pointer = DemoPointer.new()
	add_child(_pointer)
	_rng.randomize()
	_build_field()
	_start_session()


# --- Session --------------------------------------------------------------------------------------

func _game_config() -> GameConfig:
	return config


func _session_ladder() -> Vector4i:
	return Vector4i(1, config.levels.size(), config.up_after_good_rounds, config.down_after_hard_rounds)


func _prepare_session() -> void:
	_round = 0
	_correct = 0
	_incorrect = 0
	_round_rts.clear()
	_back_again = false
	_progress_dots.setup(_progress_steps())
	_set_phase(Phase.IDLE)
	# Let the containers give the field its size (games lay out their boards from it).
	for i: int in 10:
		await get_tree().process_frame
		if field.size.y > 0.0:
			break


func _before_counted_play(first_time: bool) -> void:
	if first_time:
		await _demo()


func _play_session(token: int) -> void:
	await _say_rule()
	_play_rounds(token)


func _end_play() -> void:
	_set_phase(Phase.DONE)
	_cancel_trial()
	prompt_label.text = ""


func _play_rounds(token: int) -> void:
	while _round < _session_length:
		_trial_in_round = 0
		_round_results.clear()
		_round_rts.clear()
		var params: Dictionary = level_params()
		_round_trials = maxi(1, _trials_in_round(params))
		await _begin_round(params)
		if token != _session_token or not is_inside_tree():
			return
		while _trial_in_round < _round_trials:
			var outcome: Dictionary = await _run_trial()
			if token != _session_token or not is_inside_tree():
				return
			if outcome.get("cancelled", false):
				await _demo()
				if token != _session_token or not is_inside_tree():
					return
				await _say_rule()
				_back_again = _keeps_trial()
				continue
			_back_again = false
			_finish_trial(outcome)
			await _feedback(bool(outcome["correct"]), bool(outcome.get("quiet", false)))
			if token != _session_token or not is_inside_tree():
				return
		_end_round()
	_finish_session()


## One trial: the game sets it up and shows it, then the child answers (or presses "?").
func _run_trial() -> Dictionary:
	_set_phase(Phase.SHOW)
	var params: Dictionary = level_params()
	if not _back_again:
		_trial = Trial.new(_misses_allowed(params), config.hint_after_wrong, _hint_repeats())
		_scored = false
	await _begin_trial(params)
	if _phase != Phase.SHOW:
		return {"cancelled": true}
	_trial.begin(Time.get_ticks_msec())
	_set_phase(Phase.PLAY)
	var outcome: Dictionary = await _trial_done
	return outcome


## The finishing tap: the trial's result is fixed now, while its animation plays (then `_answer`).
func _settle() -> void:
	if not is_playing():
		return
	_trial.settle(Time.get_ticks_msec())
	_help_button.disabled = true
	_guide_leave()


## The settled trial's animation is over: its result (right with few enough wrong tries) is recorded.
func _answer_settled() -> void:
	_answer(_trial.is_right(), true)


## The child finished the trial on screen. `quiet`: the game already gave its own feedback sound.
## `rt_ms`: the game's own response time (e.g. from a signal to the answer); by default, the time
## from the start of the trial to the finishing tap.
func _answer(correct: bool, quiet: bool = false, rt_ms: float = -1.0) -> void:
	if _phase != Phase.PLAY:
		return
	_settle()
	_set_phase(Phase.FEEDBACK)
	var rt: float = rt_ms if rt_ms >= 0.0 else _trial.response_ms(Time.get_ticks_msec())
	_trial_done.emit({"correct": correct, "rt": rt, "quiet": quiet})


## Scores the trial on screen by its first try, now; later tries at it change nothing.
func _score_first_try(correct: bool) -> void:
	if not _scored:
		_score(correct, _trial.response_ms(Time.get_ticks_msec()))


func _score(correct: bool, rt: float) -> void:
	_scored = true
	_session.add_reaction_time(rt)
	_round_rts.append(rt)
	_round_results.append(correct)
	if correct:
		_correct += 1
	else:
		_incorrect += 1


## The trial is over: scored (unless its first try already was) and shown on the progress bars.
func _finish_trial(outcome: Dictionary) -> void:
	if not _scored:
		_score(bool(outcome["correct"]), float(outcome["rt"]))
	_trial_in_round += 1
	_progress_dots.show_fraction((float(_round) + float(_trial_in_round) / float(_round_trials)) / float(maxi(1, _session_length)))


func _feedback(correct: bool, quiet: bool) -> void:
	if correct:
		prompt_label.text = Loc.t(_PRAISE[_rng.randi() % _PRAISE.size()])
		Juice.praise(prompt_label)
		Juice.star_pop(self)
		if not quiet:
			_play_fx(_tones.success_chime())
	else:
		prompt_label.text = Loc.t("Nice try!")
		Juice.sway(prompt_label)
		if not quiet:
			_play_fx(_tones.try_again())
	await _wait(_FEEDBACK_TIME)
	await _until_said()
	_after_trial()


## Judges the round just played (see _judge_round) and moves on to the next.
func _end_round() -> void:
	var accuracy: float = float(_round_results.count(true)) / float(maxi(1, _round_results.size()))
	_judge_round(accuracy, config.good_round_accuracy, config.hard_round_accuracy, _round_rts,
		config.slow_rt_ms * _pace, config.max_rt_variation, mini(4, _round_trials))
	_round += 1
	_progress_dots.show_fraction(float(_round) / float(maxi(1, _session_length)))


# --- Demo and help --------------------------------------------------------------------------------

func _on_help_pressed() -> void:
	if not is_playing():
		return
	_count_help_request()
	_set_phase(Phase.IDLE)
	_cancel_trial()
	_trial_done.emit({"cancelled": true})


func _demo() -> void:
	_set_phase(Phase.DEMO)
	await _run_demo()
	_pointer.hide()
	if not is_inside_tree():
		return
	prompt_label.text = Loc.t("Your turn!")
	await _wait(0.8)
	await _until_said()


func _say_rule() -> void:
	var rule: String = _rule_text()
	if rule.is_empty():
		return
	prompt_label.text = rule
	_say(rule)
	await _until_said()


# --- For the games --------------------------------------------------------------------------------

## The current level's fields (config.levels).
func level_params() -> Dictionary:
	return config.levels[_session.level() - 1]


## True while the child may answer (not once the trial is settled).
func is_playing() -> bool:
	return _phase == Phase.PLAY and not _trial.is_settled()


func _play_note(index: int) -> void:
	if config.sound_enabled:
		_note_player.stream = _tones.tile_note(index)
		_note_player.play()


## `count` square cells in rows of `columns`, as large as fit in `area` (field coordinates), centred.
func _grid_cells(count: int, columns: int, area: Rect2, gap: float = 18.0, max_side: float = 220.0) -> Array[Rect2]:
	var rows: int = ceili(float(count) / float(maxi(1, columns)))
	var side: float = minf((area.size.x - gap * float(columns - 1)) / float(columns), (area.size.y - gap * float(rows - 1)) / float(rows))
	side = minf(side, max_side)
	var total: Vector2 = Vector2(side * columns + gap * (columns - 1), side * rows + gap * (rows - 1))
	var origin: Vector2 = area.position + (area.size - total) / 2.0
	var cells: Array[Rect2] = []
	for i: int in count:
		var row: int = i / columns
		var col: int = i % columns
		# A last row that is not full is centred too.
		var in_row: int = mini(columns, count - row * columns)
		var shift: float = float(columns - in_row) * (side + gap) / 2.0
		cells.append(Rect2(origin + Vector2(shift + col * (side + gap), row * (side + gap)), Vector2(side, side)))
	return cells


## A picture card placed in a cell of the field.
func _add_card(code: String, cell: Rect2) -> PictureCard:
	var card: PictureCard = PictureCard.new().setup(code, cell.size)
	card.position = cell.position
	field.add_child(card)
	return card


## Removes every child of the field.
func _clear_field() -> void:
	for child: Node in field.get_children():
		field.remove_child(child)
		child.queue_free()


# --- Overridden by each game ----------------------------------------------------------------------

func _begin_trial(_params: Dictionary) -> void:
	pass


func _cancel_trial() -> void:
	_clear_field()


## Wrong tries a trial may have and still count as right (`params`: the level's fields).
func _misses_allowed(_params: Dictionary) -> int:
	return 0


## A hint that is due shows again at every further wrong try (see Trial).
func _hint_repeats() -> bool:
	return false


## True if "?" puts the trial on screen away only for the demo: _begin_trial then runs again for the
## same trial, whose wrong tries and score are kept. Else "?" gives a new trial.
func _keeps_trial() -> bool:
	return false


## How many bars the progress shows.
func _progress_steps() -> int:
	return ProgressDots.steps_for(_session_length * config.trials_per_round, _session_length)


func _trials_in_round(_params: Dictionary) -> int:
	return config.trials_per_round


func _begin_round(_params: Dictionary) -> void:
	pass


func _build_field() -> void:
	pass


## Called after the feedback of a trial (e.g. to clear the board).
func _after_trial() -> void:
	_clear_field()


func _run_demo() -> void:
	pass


func _rule_text() -> String:
	return ""


func _summary_text() -> String:
	return Loc.plural(_correct, "You got 1 right!", "You got %d right!") if _correct > 0 else Loc.t("Let's play again!")


# --- MiniGame overrides ---------------------------------------------------------------------------

func _make_result() -> GameResult:
	var result: GameResult = _session.result(Time.get_ticks_msec())
	result.total_trials = _correct + _incorrect
	result.correct_answers = _correct
	result.incorrect_answers = _incorrect
	_add_process_counts(result)
	return result


func _counted_trials() -> int:
	return _correct + _incorrect



# --- Screen ---------------------------------------------------------------------------------------

func _set_phase(phase: Phase) -> void:
	_phase = phase
	if _help_button != null:
		_help_button.disabled = phase != Phase.PLAY


func _build_screen() -> void:
	var backdrop: SoftBackdrop = SoftBackdrop.new()
	backdrop.top_color = config.top_color
	backdrop.bottom_color = config.bottom_color
	backdrop.art_path = config.background_art
	backdrop.soft = true
	backdrop.living_glitter = config.background_glitter
	backdrop.living_water_flows = config.background_water_flows
	backdrop.living_water_from_y = config.background_water_from_y
	_stretch(backdrop)
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(backdrop)

	var margin: MarginContainer = MarginContainer.new()
	_stretch(margin)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_top", 32)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_bottom", 24)
	add_child(margin)
	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_theme_constant_override("separation", 16)
	margin.add_child(vbox)

	var top_bar: HBoxContainer = HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 24)
	vbox.add_child(top_bar)
	_home_button = Button.new()
	_home_button.text = "Home"
	_home_button.custom_minimum_size = Vector2(140, 80)
	_home_button.add_theme_font_size_override("font_size", 30)
	top_bar.add_child(_home_button)
	_progress_dots = ProgressDots.new()
	_progress_dots.area_color = area_color()
	top_bar.add_child(_progress_dots)
	_help_button = Button.new()
	_help_button.text = "?"
	_help_button.tooltip_text = "Show me how"
	_help_button.custom_minimum_size = Vector2(80, 80)
	_help_button.add_theme_font_size_override("font_size", 40)
	top_bar.add_child(_help_button)

	prompt_label = Label.new()
	prompt_label.add_theme_font_size_override("font_size", 44)
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	prompt_label.custom_minimum_size = Vector2(1, 120)
	prompt_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	vbox.add_child(prompt_label)

	field = Control.new()
	field.layout_direction = Control.LAYOUT_DIRECTION_LTR
	field.size_flags_vertical = Control.SIZE_EXPAND_FILL
	field.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(field)

	summary_panel = Control.new()
	_stretch(summary_panel)
	summary_panel.hide()
	add_child(summary_panel)
	var shade: ColorRect = ColorRect.new()
	_stretch(shade)
	shade.color = Color(0, 0, 0, 0.6)
	summary_panel.add_child(shade)
	var center: CenterContainer = CenterContainer.new()
	_stretch(center)
	summary_panel.add_child(center)
	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = Vector2(560, 0)
	center.add_child(panel)
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override("separation", 28)
	panel.add_child(box)
	summary_label = Label.new()
	summary_label.add_theme_font_size_override("font_size", 44)
	summary_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(summary_label)
	play_again_button = Button.new()
	play_again_button.text = "Play again"
	play_again_button.custom_minimum_size = Vector2(0, 110)
	play_again_button.add_theme_font_size_override("font_size", 40)
	box.add_child(play_again_button)
	summary_home_button = Button.new()
	summary_home_button.text = "Home"
	summary_home_button.custom_minimum_size = Vector2(0, 110)
	summary_home_button.add_theme_font_size_override("font_size", 40)
	box.add_child(summary_home_button)


static func _stretch(control: Control) -> void:
	control.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
