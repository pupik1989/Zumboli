extends MiniGame
## Memory Challenge (working memory): tiles light up in a sequence, the child repeats it.
## Sequence length adapts with a Staircase. No timers, no scores to beat, gentle feedback.
## A "show me how" demo plays on the first ever session and whenever "?" is pressed;
## demo rounds are never recorded or fed to the Staircase.
## Its other form uses the same script with their own config: Backwards Memory (config.reverse: tap the
## sequence from the last tile back to the first).

enum Phase { IDLE, DEMO, WATCH, INPUT, FEEDBACK, REPLAY, DONE }

const _TILE_GAP: int = 24
const _LEAD_IN: float = 0.8
const _FEEDBACK_TIME: float = 1.3
const _TAP_FLASH: float = 0.2
const _DEMO_TAP_GAP: float = 0.25

@export var config: MemoryConfig

var _tiles: Array[MemoryTile] = []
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


func _ready() -> void:
	_build_screen(_backdrop())
	_build_board()
	_pointer = DemoPointer.new()
	add_child(_pointer)
	_start_session()


func _backdrop() -> SoftBackdrop:
	var backdrop: SoftBackdrop = SoftBackdrop.new()
	backdrop.top_color = Color(0.25, 0.18, 0.42)
	backdrop.bottom_color = Color(0.12, 0.1, 0.24)
	backdrop.art_path = "res://assets/art/backgrounds/B-02_memory_garden.png"
	backdrop.soft = true
	return backdrop


## The tiles in a grid, in the middle of the field.
func _build_board() -> void:
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.grow_vertical = Control.GROW_DIRECTION_BOTH
	field.add_child(center)
	var board: GridContainer = GridContainer.new()
	board.columns = config.columns
	board.add_theme_constant_override("h_separation", _TILE_GAP)
	board.add_theme_constant_override("v_separation", _TILE_GAP)
	center.add_child(board)
	for i: int in config.tile_count:
		var tile: MemoryTile = MemoryTile.new()
		tile.setup(i)
		tile.tapped.connect(_on_tile_tapped)
		board.add_child(tile)
		_tiles.append(tile)


func _session_ladder() -> Vector4i:
	return Vector4i(config.min_length, config.max_length, config.up_after_correct, config.down_after_wrong)


func _prepare_session() -> void:
	_demo_requested = false
	_round_index = 0
	_correct = 0
	_incorrect = 0
	_longest_correct = 0
	_streak_rts.clear()
	_build_progress()
	_set_phase(Phase.IDLE)


## The opening demo (the first session only); it is over before counted play, so it is never timed.
func _before_counted_play(first_time: bool) -> void:
	if first_time:
		await _run_demo()


func _play_session(_token: int) -> void:
	_play_round()


func _end_play() -> void:
	_set_phase(Phase.DONE)


func _play_round() -> void:
	var token: int = _session_token
	if _round_index >= _session_length:
		_finish_session()
		return
	if _demo_requested:
		await _run_demo()
		if token != _session_token or not is_inside_tree():
			return
	_sequence = _make_sequence(_session.level())
	_answer = _answer_for(_sequence)
	_set_phase(Phase.WATCH)
	await _wait(_LEAD_IN)
	# The tiles wait for "Watch!" (and the last round's "Great job!") to be heard.
	await _until_said()
	if token != _session_token or not is_inside_tree():
		return
	await _show_sequence(_sequence)
	if token != _session_token or not is_inside_tree():
		return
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
		_cheer_buddy()
		_play_fx(_tones.success_chime())
	else:
		_incorrect += 1
		prompt_label.text = Loc.t("Nice try!")
		Juice.sway(prompt_label)
		_puzzle_buddy()
		_play_fx(_tones.try_again())
	_progress_dots.mark(_round_index, ProgressDots.DONE if correct else ProgressDots.TRIED)
	var rts: Array[float] = []
	if correct:
		_streak_rts.append_array(_session.reaction_times_since(_round_reaction_start))
		rts = _streak_rts
	_judge_round(1.0 if correct else 0.0, 1.0, 1.0, rts, config.slow_tap_ms * _pace, config.max_rt_variation)
	if _session.correct_streak() == 0:
		_streak_rts.clear()
	_round_index += 1
	var token: int = _session_token
	await _wait(_FEEDBACK_TIME)
	if token != _session_token or not is_inside_tree():
		return
	if not correct and config.replay_after_miss and not _demo_requested:
		await _replay_sequence()
		await _wait(_FEEDBACK_TIME)
		if token != _session_token or not is_inside_tree():
			return
	_play_round()


# --- MiniGame overrides (used for finished games and for games left part-way) ---------------------

func _game_config() -> GameConfig:
	return config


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


func _summary_text() -> String:
	if _longest_correct > 0:
		return Loc.t("You remembered %d in a row!") % _longest_correct
	return Loc.t("Let's play again!")


func _set_phase(phase: Phase) -> void:
	_phase = phase
	# "?" works whenever the child might be stuck, but not while a sequence is being shown.
	_help_button.disabled = phase == Phase.WATCH or phase == Phase.DEMO or phase == Phase.REPLAY or phase == Phase.DONE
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


func _build_progress() -> void:
	_progress_dots.setup(_session_length)
