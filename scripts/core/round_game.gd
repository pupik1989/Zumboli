class_name RoundGame
extends MiniGame
## Base for the round-based games (Picture Pairs, What's Missing?, Hold & Let Go, Switch Sort, Odd One
## Out, Spot the Difference, Growing Pattern, Mirror Picture, Maze Mouse, Tower Stack). It builds the
## screen in code (top bar with Home, progress and "?", a prompt, the play field, the "You did it!"
## panel) and runs the session the same way for each of them:
## - the session plan from GameState (start level, pace, length), a Staircase over config.levels;
## - rounds of `trials_per_round` trials; a round is the adaptation block (PaceCheck holds a step up);
## - the demo on the first session and on "?", never recorded;
## - the GameResult, saved by GameState, and `finished` for the Adventure path.
## No timers shown, no scores to beat, gentle feedback.
##
## A game overrides:
##   _begin_trial(params)  coroutine: builds and shows one trial; returns when the child may answer.
##   _cancel_trial()       clears the trial on screen ("?" was pressed during it).
##   _run_demo()           coroutine: "show me how", with `_pointer`; nothing in it is recorded.
##   _rule_text()          the short rule shown and said before play ("" for none).
##   _summary_text()       optional: the line under "You did it!".
## and calls `_answer(correct)` once the child has finished a trial. Only the first answer of a
## trial is scored; a game that lets the child try again calls `_answer` once, at the end.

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
var _summary_panel: Control
var _summary_label: Label
var _play_again_button: Button
var _summary_home_button: Button

var _phase: Phase = Phase.IDLE
var _pointer: DemoPointer
var _tones: ToneBank = ToneBank.new()
var _note_player: AudioStreamPlayer
var _fx_player: AudioStreamPlayer
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
## From the age group (AbilityEngine plan): above 1 gives more time to look.
var _pace: float = 1.0
var _rounds: int = 4
var _round: int = 0
var _trial_in_round: int = 0
var _correct: int = 0
var _incorrect: int = 0
var _round_results: Array[bool] = []
var _round_rts: Array[float] = []
var _trial_start_ms: int = 0
## Bumped when a session starts: a loop left over from an earlier session stops at its next step.
var _session_token: int = 0


func _ready() -> void:
	layout_direction = Control.LAYOUT_DIRECTION_LTR
	_build_screen()
	_home_button.pressed.connect(_go_home)
	_summary_home_button.pressed.connect(_go_home)
	_play_again_button.pressed.connect(_start_session)
	_help_button.pressed.connect(_on_help_pressed)
	BigButton.dress_top_bar(_home_button, _help_button, prompt_label)
	BigButton.dress_summary(_play_again_button, _summary_home_button, game_id)
	_pointer = DemoPointer.new()
	add_child(_pointer)
	_note_player = AudioStreamPlayer.new()
	_fx_player = AudioStreamPlayer.new()
	add_child(_note_player)
	add_child(_fx_player)
	_rng.randomize()
	_start_session()


# --- Session --------------------------------------------------------------------------------------

func _start_session() -> void:
	_session_token += 1
	var token: int = _session_token
	_summary_panel.hide()
	var plan: Dictionary = GameState.session_plan(game_id)
	_session = GameSession.new(game_id, plan, 1, config.levels.size(), config.up_after_good_rounds, config.down_after_hard_rounds)
	_pace = float(plan["pace"])
	_rounds = AgeGroups.scaled_count(config.rounds_per_session, str(plan["group"]), config.min_rounds)
	_round = 0
	_correct = 0
	_incorrect = 0
	_reset_process_counts()
	_round_rts.clear()
	_progress_dots.setup(ProgressDots.steps_for(_rounds * config.trials_per_round, _rounds))
	_set_phase(Phase.IDLE)
	# Let the containers give the field its size (games lay out their boards from it).
	for i: int in 10:
		await get_tree().process_frame
		if field.size.y > 0.0:
			break
	if token != _session_token or not is_inside_tree():
		return
	if not GameState.has_flag(_demo_flag()):
		await _demo()
		if token != _session_token or not is_inside_tree():
			return
	_session.begin(Time.get_datetime_string_from_system(true), Time.get_ticks_msec())
	await _say_rule()
	_play_rounds(token)


func _play_rounds(token: int) -> void:
	while _round < _rounds:
		_trial_in_round = 0
		_round_results.clear()
		_round_rts.clear()
		while _trial_in_round < config.trials_per_round:
			var outcome: Dictionary = await _run_trial()
			if token != _session_token or not is_inside_tree():
				return
			if outcome.get("cancelled", false):
				await _demo()
				if token != _session_token or not is_inside_tree():
					return
				await _say_rule()
				continue
			_record_trial(outcome)
			await _feedback(bool(outcome["correct"]), bool(outcome.get("quiet", false)))
			if token != _session_token or not is_inside_tree():
				return
		_end_round()
	_finish_session()


## One trial: the game sets it up and shows it, then the child answers (or presses "?").
func _run_trial() -> Dictionary:
	_set_phase(Phase.SHOW)
	await _begin_trial(level_params())
	if _phase != Phase.SHOW:
		return {"cancelled": true}
	_set_phase(Phase.PLAY)
	_trial_start_ms = Time.get_ticks_msec()
	var outcome: Dictionary = await _trial_done
	return outcome


## The child finished the trial on screen. `quiet`: the game already gave its own feedback sound.
## `rt_ms`: the game's own response time (e.g. from a signal to the answer); by default, the time
## from the start of the trial.
func _answer(correct: bool, quiet: bool = false, rt_ms: float = -1.0) -> void:
	if _phase != Phase.PLAY:
		return
	_set_phase(Phase.FEEDBACK)
	_guide_leave()
	var rt: float = rt_ms if rt_ms >= 0.0 else float(Time.get_ticks_msec() - _trial_start_ms)
	_trial_done.emit({"correct": correct, "rt": rt, "quiet": quiet})


func _record_trial(outcome: Dictionary) -> void:
	var correct: bool = bool(outcome["correct"])
	var rt: float = float(outcome["rt"])
	_session.add_reaction_time(rt)
	_round_rts.append(rt)
	_round_results.append(correct)
	if correct:
		_correct += 1
	else:
		_incorrect += 1
	_trial_in_round += 1
	_progress_dots.show_fraction((float(_round) + float(_trial_in_round) / float(config.trials_per_round)) / float(maxi(1, _rounds)))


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


## A good round moves the level up, a hard round moves it down, anything in between keeps it.
func _end_round() -> void:
	var accuracy: float = float(_round_results.count(true)) / float(maxi(1, _round_results.size()))
	var hold: String = PaceCheck.hold_reason(_round_rts, config.slow_rt_ms * _pace, config.max_rt_variation,
		mini(4, config.trials_per_round))
	if accuracy >= config.good_round_accuracy:
		_session.judge(true, hold)
	elif accuracy < config.hard_round_accuracy:
		_session.judge(false)
	_round += 1
	_progress_dots.show_fraction(float(_round) / float(maxi(1, _rounds)))


func _finish_session() -> void:
	_set_phase(Phase.DONE)
	_cancel_trial()
	var result: GameResult = _make_result()
	_record(result, _level_now(), _level_decisions())
	finished.emit(result)
	if in_playlist:
		return  # the Adventure path shows the walk to the next stop instead
	prompt_label.text = ""
	var line: String = _summary_text()
	_summary_label.text = Loc.t("You did it!") + ("\n" + line if not line.is_empty() else "")
	_summary_panel.show()
	Juice.summary_in(_summary_panel, _summary_label, _play_again_button, _summary_home_button)
	_play_fx(_tones.celebration())
	Confetti.burst(self)


# --- Demo and help --------------------------------------------------------------------------------

func _on_help_pressed() -> void:
	if _phase != Phase.PLAY:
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
	GameState.set_flag(_demo_flag())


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


## True while the child may answer.
func is_playing() -> bool:
	return _phase == Phase.PLAY


func _center_in_self(control: Control) -> Vector2:
	return control.get_global_rect().get_center() - get_global_rect().position


func _play_note(index: int) -> void:
	if config.sound_enabled:
		_note_player.stream = _tones.tile_note(index)
		_note_player.play()


func _play_fx(stream: AudioStreamWAV) -> void:
	if config.sound_enabled:
		_fx_player.stream = stream
		_fx_player.play()


func _say(text: String) -> void:
	if config.speak_prompts:
		Speech.say(text)


## Waits using a child Timer, so pending waits are dropped safely if this scene is freed.
func _wait(seconds: float) -> void:
	var timer: Timer = Timer.new()
	timer.one_shot = true
	add_child(timer)
	timer.start(seconds)
	await timer.timeout
	timer.queue_free()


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


func _is_done() -> bool:
	return _phase == Phase.DONE


# --- Screen ---------------------------------------------------------------------------------------

func _set_phase(phase: Phase) -> void:
	_phase = phase
	if _help_button != null:
		_help_button.disabled = phase != Phase.PLAY


func _demo_flag() -> String:
	return game_id + ".demo-seen"


func _build_screen() -> void:
	var backdrop: SoftBackdrop = SoftBackdrop.new()
	backdrop.top_color = config.top_color
	backdrop.bottom_color = config.bottom_color
	backdrop.art_path = config.background_art
	backdrop.living = true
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

	_summary_panel = Control.new()
	_stretch(_summary_panel)
	_summary_panel.hide()
	add_child(_summary_panel)
	var shade: ColorRect = ColorRect.new()
	_stretch(shade)
	shade.color = Color(0, 0, 0, 0.6)
	_summary_panel.add_child(shade)
	var center: CenterContainer = CenterContainer.new()
	_stretch(center)
	_summary_panel.add_child(center)
	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = Vector2(560, 0)
	center.add_child(panel)
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override("separation", 28)
	panel.add_child(box)
	_summary_label = Label.new()
	_summary_label.add_theme_font_size_override("font_size", 44)
	_summary_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_summary_label)
	_play_again_button = Button.new()
	_play_again_button.text = "Play again"
	_play_again_button.custom_minimum_size = Vector2(0, 110)
	_play_again_button.add_theme_font_size_override("font_size", 40)
	box.add_child(_play_again_button)
	_summary_home_button = Button.new()
	_summary_home_button.text = "Home"
	_summary_home_button.custom_minimum_size = Vector2(0, 110)
	_summary_home_button.add_theme_font_size_override("font_size", 40)
	box.add_child(_summary_home_button)


static func _stretch(control: Control) -> void:
	control.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
