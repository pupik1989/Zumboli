extends MiniGame
## Memory Challenge (working memory): tiles light up in a sequence, the child repeats it.
## Sequence length adapts with a Staircase. No timers, no scores to beat, gentle feedback.
## A "show me how" demo plays on the first ever session and whenever "?" is pressed;
## demo rounds are never recorded or fed to the Staircase.
## Its other form uses the same script with their own config: Backwards Memory (config.reverse: tap the
## sequence from the last tile back to the first).

enum Phase { IDLE, DEMO, WATCH, INPUT, FEEDBACK, REPLAY, DONE }

const _LEAD_IN: float = 0.8
const _FEEDBACK_TIME: float = 1.3
const _TAP_FLASH: float = 0.2
const _DEMO_TAP_GAP: float = 0.25

@export var config: MemoryConfig
@export var board: GridContainer
@export var prompt_label: Label
@export var progress_dots: ProgressDots
@export var home_button: Button
@export var summary_panel: Control
@export var summary_label: Label
@export var play_again_button: Button
@export var summary_home_button: Button
@export var help_button: Button

var _tiles: Array[MemoryTile] = []
var _tones: ToneBank = ToneBank.new()
var _note_player: AudioStreamPlayer
var _fx_player: AudioStreamPlayer
var _pointer: DemoPointer
var _demo_requested: bool = false
var _round_reaction_start: int = 0
var _phase: Phase = Phase.IDLE
var _sequence: Array[int] = []
## The taps expected: the sequence, or the sequence backwards (config.reverse).
var _answer: Array[int] = []
var _input_index: int = 0
var _round_index: int = 0
var _correct: int = 0
var _incorrect: int = 0
var _longest_correct: int = 0
## Tap gaps of the correct rounds in the current streak, for the pace check.
var _streak_rts: Array[float] = []
var _last_event_ms: int = 0
## From the age group (AbilityEngine plan): above 1 shows the sequence more slowly.
var _pace: float = 1.0
## Rounds in this session (shorter for younger children).
var _rounds: int = 8


func _ready() -> void:
	home_button.pressed.connect(_go_home)
	summary_home_button.pressed.connect(_go_home)
	play_again_button.pressed.connect(_start_session)
	help_button.pressed.connect(_on_help_pressed)
	BigButton.dress_top_bar(home_button, help_button, prompt_label)
	BigButton.dress_summary(play_again_button, summary_home_button, game_id)
	board.columns = config.columns
	for i: int in config.tile_count:
		var tile: MemoryTile = MemoryTile.new()
		tile.setup(i)
		tile.tapped.connect(_on_tile_tapped)
		board.add_child(tile)
		_tiles.append(tile)
	_note_player = AudioStreamPlayer.new()
	_fx_player = AudioStreamPlayer.new()
	add_child(_note_player)
	add_child(_fx_player)
	_pointer = DemoPointer.new()
	add_child(_pointer)
	_start_session()


func _start_session() -> void:
	summary_panel.hide()
	_demo_requested = not GameState.has_flag(_demo_flag())
	var plan: Dictionary = GameState.session_plan(game_id)
	_session = GameSession.new(game_id, plan, config.min_length, config.max_length, config.up_after_correct, config.down_after_wrong)
	_pace = float(plan["pace"])
	_rounds = AgeGroups.scaled_count(config.rounds, str(plan["group"]), 3)
	_round_index = 0
	_correct = 0
	_incorrect = 0
	_longest_correct = 0
	_streak_rts.clear()
	_reset_process_counts()
	_session.begin(Time.get_datetime_string_from_system(true), Time.get_ticks_msec())
	_build_progress()
	_play_round()


func _play_round() -> void:
	if _round_index >= _rounds:
		_finish_session()
		return
	if _demo_requested:
		await _run_demo()
	_sequence = _make_sequence(_session.level())
	_answer = _answer_for(_sequence)
	_set_phase(Phase.WATCH)
	await _wait(_LEAD_IN)
	# The tiles wait for "Watch!" (and the last round's "Great job!") to be heard.
	await _until_said()
	await _show_sequence(_sequence)
	_input_index = 0
	_round_reaction_start = _session.reaction_time_count()
	_last_event_ms = Time.get_ticks_msec()
	_set_phase(Phase.INPUT)


## Plays a sequence: tiles light up with their notes.
func _show_sequence(sequence: Array[int], slowdown: float = 1.0) -> void:
	for tile_index: int in sequence:
		_light_tile(tile_index, config.show_time * _pace * slowdown)
		await _wait((config.show_time + config.gap_time) * _pace * slowdown)


## After a wrong round: "Look again!" and the same sequence, a little slower. Not scored.
func _replay_sequence() -> void:
	_set_phase(Phase.REPLAY)
	_count_hint_shown()
	await _until_said()
	await _show_sequence(_sequence, config.replay_slowdown)


## "Show me how": the tiles light up, then a drawn finger taps them in order. Nothing is recorded.
func _run_demo() -> void:
	_demo_requested = false
	_set_phase(Phase.DEMO)
	prompt_label.text = Loc.t("Watch!")
	var demo_sequence: Array[int] = _make_sequence(config.demo_length)
	await _wait(_LEAD_IN)
	await _until_said()
	await _show_sequence(demo_sequence)
	if config.reverse:
		prompt_label.text = Loc.t("Tap them backwards!")
		_say(Loc.t("Now tap them backwards: the last one first!"))
	else:
		prompt_label.text = Loc.t("Tap the same ones!")
		_say(Loc.t("Now tap the same ones!"))
	await _until_said()
	for tile_index: int in _answer_for(demo_sequence):
		var tile: MemoryTile = _tiles[tile_index]
		var target: Vector2 = tile.get_global_rect().get_center() - get_global_rect().position
		await _pointer.tap_at(target)
		_light_tile(tile_index, _TAP_FLASH)
		await _wait(_DEMO_TAP_GAP)
	prompt_label.text = Loc.t("Great job!")
	_play_fx(_tones.success_chime())
	await _wait(_FEEDBACK_TIME)
	await _until_said()
	_pointer.hide()
	GameState.set_flag(_demo_flag())


## The taps expected for a sequence: the same order, or backwards (config.reverse).
func _answer_for(sequence: Array[int]) -> Array[int]:
	var answer: Array[int] = sequence.duplicate()
	if config.reverse:
		answer.reverse()
	return answer


## Random tile indices; never the same tile twice in a row (hard to see for young children).
func _make_sequence(length: int) -> Array[int]:
	var sequence: Array[int] = []
	while sequence.size() < length:
		var next: int = randi() % _tiles.size()
		if sequence.is_empty() or next != sequence[-1]:
			sequence.append(next)
	return sequence


func _on_tile_tapped(tile: MemoryTile) -> void:
	if _phase != Phase.INPUT:
		return
	var now: int = Time.get_ticks_msec()
	_session.add_reaction_time(float(now - _last_event_ms))
	_last_event_ms = now
	_light_tile(tile.index, _TAP_FLASH)
	if tile.index != _answer[_input_index]:
		# A tile from the sequence in the wrong place, or one that wasn't in it; and the step it broke at.
		_count_error("wrongOrder" if _sequence.has(tile.index) else "notInSequence")
		_count_error("brokeAtStep%d" % (_input_index + 1))
		_end_round(false)
		return
	_input_index += 1
	if _input_index == _answer.size():
		_end_round(true)


func _end_round(correct: bool) -> void:
	_set_phase(Phase.FEEDBACK)
	if correct:
		_correct += 1
		_longest_correct = maxi(_longest_correct, _sequence.size())
		prompt_label.text = Loc.t("Great job!")
		Juice.praise(prompt_label)
		Juice.star_pop(self)
		_play_fx(_tones.success_chime())
	else:
		_incorrect += 1
		prompt_label.text = Loc.t("Nice try!")
		Juice.sway(prompt_label)
		_play_fx(_tones.try_again())
	progress_dots.mark(_round_index, ProgressDots.DONE if correct else ProgressDots.TRIED)
	var hold: String = ""
	if correct:
		_streak_rts.append_array(_session.reaction_times_since(_round_reaction_start))
		hold = PaceCheck.hold_reason(_streak_rts, config.slow_tap_ms * _pace, config.max_rt_variation)
	_session.judge(correct, hold)
	if _session.correct_streak() == 0:
		_streak_rts.clear()
	_round_index += 1
	await _wait(_FEEDBACK_TIME)
	if not correct and config.replay_after_miss and not _demo_requested:
		await _replay_sequence()
		await _wait(_FEEDBACK_TIME)
	_play_round()


func _finish_session() -> void:
	_set_phase(Phase.DONE)
	var result: GameResult = _make_result()
	_record(result, _level_now(), _level_decisions())
	finished.emit(result)
	if in_playlist:
		return  # the Adventure path shows the walk to the next stop instead

	if _longest_correct > 0:
		summary_label.text = Loc.t("You did it!") + "\n" + Loc.t("You remembered %d in a row!") % _longest_correct
	else:
		summary_label.text = Loc.t("You did it!\nLet's play again!")
	summary_panel.show()
	Juice.summary_in(summary_panel, summary_label, play_again_button, summary_home_button)
	_play_fx(_tones.celebration())
	Confetti.burst(self)


# --- MiniGame overrides (used for finished games and for games left part-way) ---------------------

## The result so far, built from the current counters.
func _make_result() -> GameResult:
	var result: GameResult = _session.result(Time.get_ticks_msec())
	result.total_trials = _round_index
	result.correct_answers = _correct
	result.incorrect_answers = _incorrect
	_add_process_counts(result)
	return result


func _counted_trials() -> int:
	return _correct + _incorrect


func _is_done() -> bool:
	return _phase == Phase.DONE


func _set_phase(phase: Phase) -> void:
	_phase = phase
	# "?" works whenever the child might be stuck, but not while a sequence is being shown.
	help_button.disabled = phase == Phase.WATCH or phase == Phase.DEMO or phase == Phase.REPLAY or phase == Phase.DONE
	match phase:
		Phase.WATCH:
			prompt_label.text = Loc.t("Watch!")
		Phase.REPLAY:
			prompt_label.text = Loc.t("Look again!")
		Phase.INPUT:
			if config.reverse:
				prompt_label.text = Loc.t("Backwards!")
			else:
				prompt_label.text = Loc.t("Your turn!")
		Phase.DONE:
			prompt_label.text = ""


func _on_help_pressed() -> void:
	match _phase:
		Phase.INPUT:
			# Abandon this round without recording it, show the demo, then replay the round.
			_count_help_request()
			_session.drop_reaction_times_since(_round_reaction_start)
			_demo_requested = true
			_play_round()
		Phase.FEEDBACK:
			if not _demo_requested:
				_count_help_request()
			_demo_requested = true


func _light_tile(tile_index: int, duration: float) -> void:
	_tiles[tile_index].flash(duration)
	if config.sound_enabled:
		_note_player.stream = _tones.tile_note(tile_index)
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


func _build_progress() -> void:
	progress_dots.setup(_rounds)


## Waits using a child Timer, so pending waits are dropped safely if this scene is freed.
func _wait(seconds: float) -> void:
	var timer: Timer = Timer.new()
	timer.one_shot = true
	add_child(timer)
	timer.start(seconds)
	await timer.timeout
	timer.queue_free()
