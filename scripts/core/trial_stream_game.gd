class_name TrialStreamGame
extends MiniGame
## Base for the trial-stream games: targets come one after another, each open for a short time. Tap
## the "go" ones, leave the "stop" ones. It owns what such games share:
## - the outcomes of a trial, counted once each and saved in their own GameResult fields;
## - blocks of `config.block_size` trials, judged together (PaceCheck holds a step up);
## - the opening demo, "?" and the demo of a rule met for the first time, during which play stops and
##   what is on screen is put away uncounted;
## - the wait for the voice before the first target.
## No visible timer, no score to beat.
##
## A game overrides:
##   _say_rule()           shows and says the rule before play.
##   _start_stream()       the rule has been said: start the timers that bring targets.
##   _stop_stream()        stop those timers (a demo, or the end).
##   _put_away()           clear the targets on screen; returns how many there were.
##   _apply_level()        the level may have changed: update the rule picture and the like.
##   _time_window()        how long a target stays open at this level, in seconds.
##   _run_demo()           coroutine: "show me how", with `_pointer`; nothing in it is recorded.
##   _has_extra_rule(), _run_extra_demo(), _extra_demo_flag()  optional: a rule only higher levels have.
##   _trial_over()         optional: a trial ended and more are to come.
##   _pace_samples()       optional: tap times a block needs for the pace check.
## It calls `_target_shown()` for each target it brings (while `_more_to_show()`), and exactly one of
## these when it is over: `_tapped_go`, `_tapped_stop`, `_tapped_early` or `_ran_out`.

enum Phase { IDLE, DEMO, PLAY, DONE }

@export var config: TrialStreamConfig

var _phase: Phase = Phase.IDLE
## Counts calls of _begin_play, so a start that waited for the voice knows if it was overtaken.
var _play_token: int = 0
var _pointer: DemoPointer

## Targets brought so far, and how many of them are over.
var _shown: int = 0
var _resolved: int = 0
var _hits: int = 0
var _false_taps: int = 0
var _misses: int = 0
var _inhibitions: int = 0
var _premature: int = 0
var _hit_streak: int = 0
var _block: Array[bool] = []
## Tap times in the current block only, for the pace check.
var _block_rts: Array[float] = []
var _last_was_go: bool = true
var _same_kind_run: int = 0


# --- Session --------------------------------------------------------------------------------------

func _game_config() -> GameConfig:
	return config


func _session_ladder() -> Vector4i:
	return Vector4i(1, config.level_count(), config.up_after_good_blocks, config.down_after_hard_blocks)


func _prepare_session() -> void:
	_set_phase(Phase.IDLE)  # a finished session left it at DONE, which would stall the new one
	_shown = 0
	_resolved = 0
	_hits = 0
	_false_taps = 0
	_misses = 0
	_inhibitions = 0
	_premature = 0
	_hit_streak = 0
	_same_kind_run = 0
	_block.clear()
	_block_rts.clear()
	_progress_dots.setup(ProgressDots.steps_for(_session_length, ceili(float(_session_length) / float(maxi(1, config.block_size)))))
	_apply_level()
	await get_tree().process_frame  # let the field get its size


## The opening demo (the first session only), then the extra rule's demo if this level has the rule and
## it was not seen yet. Over before counted play, so never timed.
func _before_counted_play(first_time: bool) -> void:
	if first_time:
		await _demo()
	if _extra_rule_is_new():
		await _extra_demo()


func _play_session(_token: int) -> void:
	_begin_play()


func _end_play() -> void:
	_stop_stream()
	_set_phase(Phase.DONE)
	prompt_label.text = ""


## The first target waits until the rule has been said.
func _begin_play() -> void:
	_set_phase(Phase.PLAY)
	_play_token += 1
	var token: int = _play_token
	_say_rule()
	await _until_said()
	if token != _play_token or not is_playing() or not is_inside_tree():
		return
	_start_stream()


## Stops play for a demo: what is on screen is put away without being counted.
func _pause_play() -> void:
	_stop_stream()
	_shown -= _put_away()


# --- For the games --------------------------------------------------------------------------------

## True while targets come and the child may tap them.
func is_playing() -> bool:
	return _phase == Phase.PLAY


## True until the session has brought all its targets.
func _more_to_show() -> bool:
	return _shown < _session_length


func _target_shown() -> void:
	_shown += 1


## The kind of the next target, "go" (true) or "stop": random, but never more than `max_go` or
## `max_stop` of a kind in a row (keeps it fair and engaging).
func _choose_go(stop_ratio: float, max_go: int, max_stop: int) -> bool:
	var go: bool = randf() >= stop_ratio
	if go == _last_was_go and _same_kind_run >= (max_go if go else max_stop):
		go = not go
	_note_kind(go)
	return go


## A target of this kind comes next (a game that picked the kind itself says so here).
func _note_kind(go: bool) -> void:
	_same_kind_run = _same_kind_run + 1 if go == _last_was_go else 1
	_last_was_go = go


## Right: a "go" target was tapped. `open_since_ms`: when it could first be tapped.
func _tapped_go(open_since_ms: int) -> void:
	_hits += 1
	var rt: float = float(Time.get_ticks_msec() - open_since_ms)
	_session.add_reaction_time(rt)
	_block_rts.append(rt)
	_play_note(_hit_streak)
	_hit_streak += 1
	_end_trial(true)


## Wrong: a "stop" target was tapped. `error`: the kind of mistake (see _count_error).
func _tapped_stop(error: String) -> void:
	_false_taps += 1
	_count_error(error)
	_hit_streak = 0
	_play_fx(_tones.try_again())
	_end_trial(false)


## Wrong: a "go" target was tapped before it was ready.
func _tapped_early(error: String) -> void:
	_premature += 1
	_count_error(error)
	_hit_streak = 0
	_play_fx(_tones.shush())
	_end_trial(false)


## Nobody tapped the target in time: right for a "stop" one, missed for a "go" one.
func _ran_out(was_go: bool) -> void:
	if was_go:
		_misses += 1
		_hit_streak = 0
	else:
		_inhibitions += 1
	_end_trial(not was_go)


func _make_timer(on_timeout: Callable) -> Timer:
	var timer: Timer = Timer.new()
	timer.one_shot = true
	timer.timeout.connect(on_timeout)
	add_child(timer)
	return timer


func _play_note(step: int) -> void:
	if config.sound_enabled:
		_note_player.stream = _tones.tile_note(step % 6)
		_note_player.play()


# --- Blocks ---------------------------------------------------------------------------------------

func _end_trial(good: bool) -> void:
	_resolved += 1
	_progress_dots.show_fraction(float(_resolved) / float(maxi(1, _session_length)))
	_block.append(good)
	if _block.size() >= config.block_size:
		_evaluate_block()
	if _resolved >= _session_length:
		_finish_session()
	else:
		_trial_over()


## A good block moves the level up, a hard block moves it down, anything in between keeps it.
func _evaluate_block() -> void:
	var accuracy: float = float(_block.count(true)) / float(_block.size())
	_judge_round(accuracy, config.good_block_accuracy, config.hard_block_accuracy, _block_rts,
			config.slow_rt_share * _time_window() * _pace * 1000.0, config.max_rt_variation, _pace_samples())
	_block.clear()
	_block_rts.clear()
	_apply_level()
	if _extra_rule_is_new():
		_interrupt_for_extra_demo.call_deferred()


# --- Demos and help -------------------------------------------------------------------------------

func _on_help_pressed() -> void:
	if not is_playing():
		return
	_count_help_request()
	_pause_play()
	await _demo()
	if _has_extra_rule():
		await _extra_demo()
	_begin_play()


## The first time a level with the extra rule is reached mid-session: pause and show how it works.
func _interrupt_for_extra_demo() -> void:
	if not is_playing():
		return
	_pause_play()
	await _extra_demo()
	_begin_play()


func _extra_rule_is_new() -> bool:
	return _has_extra_rule() and not GameState.has_flag(_extra_demo_flag())


func _demo() -> void:
	_set_phase(Phase.DEMO)
	await _run_demo()
	await _hand_over()


func _extra_demo() -> void:
	_set_phase(Phase.DEMO)
	await _run_extra_demo()
	await _hand_over()
	GameState.set_flag(_extra_demo_flag())


func _hand_over() -> void:
	_pointer.hide()
	prompt_label.text = Loc.t("Your turn!")
	await _demo_wait(0.8)
	await _until_said()


# --- Result ---------------------------------------------------------------------------------------

func _make_result() -> GameResult:
	var result: GameResult = _session.result(Time.get_ticks_msec())
	result.total_trials = _resolved
	result.correct_answers = _hits
	result.incorrect_answers = _false_taps
	result.missed_targets = _misses
	result.correct_inhibitions = _inhibitions
	result.premature_responses = _premature
	_add_process_counts(result)
	return result


func _counted_trials() -> int:
	return _resolved


# --- Screen ---------------------------------------------------------------------------------------

## Builds the screen with `rule_picture` above the field, and the demo's pointer.
func _build_stream_screen(backdrop: Control, rule_picture: Control) -> void:
	_build_screen(backdrop)
	_screen.add_rule_picture(rule_picture)
	_pointer = DemoPointer.new()
	add_child(_pointer)


func _set_phase(phase: Phase) -> void:
	_phase = phase
	_help_button.disabled = phase != Phase.PLAY


# --- Overridden by each game ----------------------------------------------------------------------

func _say_rule() -> void:
	pass


func _start_stream() -> void:
	pass


func _stop_stream() -> void:
	pass


func _put_away() -> int:
	return 0


func _apply_level() -> void:
	pass


func _time_window() -> float:
	return 0.0


func _run_demo() -> void:
	pass


func _has_extra_rule() -> bool:
	return false


func _run_extra_demo() -> void:
	pass


func _extra_demo_flag() -> String:
	return game_id + ".extra-demo-seen"


func _trial_over() -> void:
	pass


func _pace_samples() -> int:
	return 4
