extends MiniGame
## Stop & Go (impulse control and response inhibition): one big light at a time.
## Green: tap. Red: don't tap. Each light is one trial. Difficulty is checked after every block of
## lights and moves one level at a time on the ladder in StopAndGoConfig; each level changes one field.
## No visible timer, no score to beat; a wrong tap just makes the light wobble away.
## Top levels add the waiting rule (older children): a sleepy light must not be tapped until it
## wakes up. It wakes after a random delay, so it can't be counted. A tap while it still sleeps is a
## premature response: the light yawns and drifts off and the trial ends.
## The same game plays its forms (config.rule, one scene and config each): Opposite Day (red tap,
## green stop), Sound Stop (high bell tap, low drum stop) and Freeze Animals (tap the animals that pop
## up around the field, leave the sleeping one). The forms have no sleepy lights.

enum Phase { IDLE, DEMO, PLAY, DONE }

const _FIRST_LIGHT_DELAY: float = 0.8
const _MAX_STOPS_IN_A_ROW: int = 2
const _MAX_GOES_IN_A_ROW: int = 4

@export var config: StopAndGoConfig
@export var field: Control
@export var rule_hint: StopGoRuleHint
@export var prompt_label: Label
@export var progress_dots: ProgressDots
@export var home_button: Button
@export var help_button: Button
@export var summary_panel: Control
@export var summary_label: Label
@export var play_again_button: Button
@export var summary_home_button: Button

var _phase: Phase = Phase.IDLE
## Counts calls of _begin_play, so a start that waited for the voice knows if it was overtaken.
var _play_token: int = 0
var _pointer: DemoPointer
var _gap_timer: Timer
var _wake_timer: Timer
var _window_timer: Timer
var _tones: ToneBank = ToneBank.new()
var _note_player: AudioStreamPlayer
var _fx_player: AudioStreamPlayer
var _light: StopGoLight = null
var _demo_requested: bool = false

var _shown: int = 0
var _resolved: int = 0
var _hits: int = 0
var _false_taps: int = 0
var _misses: int = 0
var _inhibitions: int = 0
var _premature: int = 0
var _hit_streak: int = 0
var _block: Array[bool] = []
## Reaction times of go taps in the current block only, for the pace check.
var _block_rts: Array[float] = []
var _last_was_stop: bool = false
var _same_kind_run: int = 0
## From the age group (AbilityEngine plan): above 1 gives more time to look and answer.
var _pace: float = 1.0
## Lights in this session (fewer for younger children).
var _session_lights: int = 24


## Sound Stop is played by ear: no background music.
func needs_quiet() -> bool:
	return config != null and config.rule == StopAndGoConfig.Rule.SOUNDS


func _ready() -> void:
	home_button.pressed.connect(_go_home)
	summary_home_button.pressed.connect(_go_home)
	play_again_button.pressed.connect(_start_session)
	help_button.pressed.connect(_on_help_pressed)
	BigButton.dress_top_bar(home_button, help_button, prompt_label)
	BigButton.dress_summary(play_again_button, summary_home_button, game_id)
	# The forms' rules are longer sentences: wrap them instead of widening the screen.
	prompt_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	prompt_label.custom_minimum_size.x = 1.0

	_pointer = DemoPointer.new()
	add_child(_pointer)
	_gap_timer = _make_timer(_on_gap_timer)
	_wake_timer = _make_timer(_on_wake_timer)
	_window_timer = _make_timer(_on_window_timer)
	_note_player = AudioStreamPlayer.new()
	_fx_player = AudioStreamPlayer.new()
	add_child(_note_player)
	add_child(_fx_player)
	_start_session()


func _start_session() -> void:
	summary_panel.hide()
	var plan: Dictionary = GameState.session_plan(game_id)
	_session = GameSession.new(game_id, plan, 1, config.levels.size(), config.up_after_good_blocks, config.down_after_hard_blocks)
	_pace = float(plan["pace"])
	_session_lights = AgeGroups.scaled_count(config.lights_per_session, str(plan["group"]), config.block_size)
	_shown = 0
	_resolved = 0
	_hits = 0
	_false_taps = 0
	_reset_process_counts()
	_misses = 0
	_inhibitions = 0
	_premature = 0
	_hit_streak = 0
	_same_kind_run = 0
	_block.clear()
	_block_rts.clear()
	progress_dots.setup(ProgressDots.steps_for(_session_lights, ceili(float(_session_lights) / float(maxi(1, config.block_size)))))
	_apply_level()
	_demo_requested = not GameState.has_flag(_demo_flag())
	await get_tree().process_frame  # let the field get its size
	await _run_needed_demos(false)
	_session.begin(Time.get_datetime_string_from_system(true), Time.get_ticks_msec())
	_begin_play()


func _begin_play() -> void:
	_set_phase(Phase.PLAY)
	_play_token += 1
	var token: int = _play_token
	match config.rule:
		StopAndGoConfig.Rule.OPPOSITE:
			prompt_label.text = Loc.t("Silly day! Red: tap! Green: stop!")
			_say(Loc.t("It's silly day! Red, tap! Green, stop!"))
		StopAndGoConfig.Rule.SOUNDS:
			prompt_label.text = Loc.t("Bell: tap! Drum: stop!")
			_say(Loc.t("Listen! Bell, tap! Drum, stop!"))
		StopAndGoConfig.Rule.ANIMALS:
			prompt_label.text = Loc.t("Tap the animals! Not the sleepy one!")
			_say(Loc.t("Tap the animals! Let the sleepy one sleep!"))
		_:
			prompt_label.text = Loc.t("Green: tap! Red: stop!")
			if _sleepy_active():
				_say(Loc.t("Green, tap! Red, stop! Sleepy ones: wait until they wake up!"))
			else:
				_say(Loc.t("Green, tap! Red, stop!"))
	# The first light waits until the rule has been said.
	await _until_said()
	if token != _play_token or _phase != Phase.PLAY or not is_inside_tree():
		return
	_gap_timer.start(_FIRST_LIGHT_DELAY)


## Stops play for a demo: the light on screen is put away without being counted.
func _pause_play() -> void:
	_gap_timer.stop()
	_wake_timer.stop()
	_window_timer.stop()
	if _light != null:
		_light.vanish()
		_light = null
		_shown -= 1


func _level_params() -> StopAndGoLevel:
	return config.levels[_session.level() - 1]


func _sleepy_active() -> bool:
	return _level_params().sleepy_ratio > 0.0


func _apply_level() -> void:
	rule_hint.set_rules(_level_params().shape_cue, _sleepy_active(), config.rule)


# --- Lights -------------------------------------------------------------------------------------

func _on_gap_timer() -> void:
	if _phase != Phase.PLAY or _light != null or _shown >= _session_lights:
		return
	var params: StopAndGoLevel = _level_params()
	var at: Vector2 = Vector2(0.5, 0.5)
	if config.rule == StopAndGoConfig.Rule.ANIMALS:
		at = Vector2(randf_range(0.28, 0.72), randf_range(0.25, 0.75))
	_light = _make_light(_choose_kind(params), params.shape_cue, at)
	_light.tapped.connect(_on_light_tapped)
	_shown += 1
	_play_look_sound(_light)
	if _light.asleep:
		_wake_timer.start(randf_range(config.wake_delay_min, config.wake_delay_max))
	else:
		_window_timer.start(params.response_window * _pace)


## Random kind, but never more than two red or four green lights in a row (keeps it fair).
## Sleepy lights count as "go" lights for that rule; `sleepy_ratio` is their share of all lights.
func _choose_kind(params: StopAndGoLevel) -> StopGoLight.Kind:
	var stop: bool = randf() < params.stop_ratio
	if stop and _last_was_stop and _same_kind_run >= _MAX_STOPS_IN_A_ROW:
		stop = false
	elif not stop and not _last_was_stop and _same_kind_run >= _MAX_GOES_IN_A_ROW:
		stop = true
	if stop == _last_was_stop:
		_same_kind_run += 1
	else:
		_same_kind_run = 1
	_last_was_stop = stop
	if stop:
		return StopGoLight.Kind.STOP
	var go_share: float = maxf(0.01, 1.0 - params.stop_ratio)
	if params.sleepy_ratio > 0.0 and randf() < params.sleepy_ratio / go_share:
		return StopGoLight.Kind.SLEEPY
	return StopGoLight.Kind.GO


func _make_light(kind: StopGoLight.Kind, shape_cue: bool, at: Vector2 = Vector2(0.5, 0.5)) -> StopGoLight:
	var light: StopGoLight = StopGoLight.new()
	var animal: int = randi() % StopGoLight.ANIMALS.size()
	light.setup(kind, shape_cue, config.light_size, config.rule, animal)
	light.position = Vector2(field.size.x * at.x, field.size.y * at.y) - light.size / 2.0
	field.add_child(light)
	return light


func _on_wake_timer() -> void:
	if _phase != Phase.PLAY or _light == null or not _light.asleep:
		return
	_light.wake()
	_play_fx(_tones.success_chime())
	_window_timer.start(_level_params().response_window * _pace)


# --- Responses ----------------------------------------------------------------------------------

func _on_light_tapped(light: StopGoLight) -> void:
	if _phase != Phase.PLAY or light != _light or not light.is_alive():
		return
	_wake_timer.stop()
	_window_timer.stop()
	_light = null
	if light.asleep:
		_premature += 1
		_count_error("tapSleepy")  # before it woke up
		_hit_streak = 0
		light.yawn()
		_play_fx(_tones.shush())
		_end_trial(false)
	elif light.is_go():
		_hits += 1
		var rt: float = float(Time.get_ticks_msec() - light.woke_ms)
		_session.add_reaction_time(rt)
		_block_rts.append(rt)
		light.cheer()
		_play_note(_hit_streak)
		_hit_streak += 1
		_end_trial(true)
	else:
		_false_taps += 1
		# Red with the octagon (stop-sign) shape cue, or a round red light (no shape cue); in the
		# forms, the "stop" one (green on Opposite Day, the drum, the sleeping animal).
		if config.rule != StopAndGoConfig.Rule.LIGHTS:
			_count_error("tapStop")
		else:
			_count_error("tapRedOctagon" if light.shape_cue else "tapRedCircle")
		_hit_streak = 0
		light.decline()
		_play_fx(_tones.try_again())
		_end_trial(false)


## Nobody tapped before the response window ended (the child never sees this window).
func _on_window_timer() -> void:
	if _phase != Phase.PLAY or _light == null:
		return
	var light: StopGoLight = _light
	_light = null
	light.leave(light.is_go() and config.show_missed_targets)
	if light.is_go():
		_misses += 1
		_hit_streak = 0
		_end_trial(false)
	else:
		_inhibitions += 1
		_end_trial(true)


func _end_trial(good: bool) -> void:
	_resolved += 1
	progress_dots.show_fraction(float(_resolved) / float(maxi(1, _session_lights)))
	_block.append(good)
	if _block.size() >= config.block_size:
		_evaluate_block()
	if _resolved >= _session_lights:
		_finish_session()
	else:
		_gap_timer.start(_level_params().gap * _pace)


## A good block moves the level up, a hard block moves it down, anything in between keeps it.
func _evaluate_block() -> void:
	var good_count: int = _block.count(true)
	var accuracy: float = float(good_count) / float(_block.size())
	_block.clear()
	# A block of 6 lights has only 3-4 go lights, so 3 tap times are enough for the pace check.
	var hold: String = PaceCheck.hold_reason(_block_rts, config.slow_rt_share * _level_params().response_window * _pace * 1000.0, config.max_rt_variation, 3)
	_block_rts.clear()
	if accuracy >= config.good_block_accuracy:
		_session.judge(true, hold)
	elif accuracy < config.hard_block_accuracy:
		_session.judge(false)
	_apply_level()
	if _sleepy_active() and not GameState.has_flag(_sleepy_demo_flag()):
		_interrupt_for_sleepy_demo.call_deferred()


func _finish_session() -> void:
	_gap_timer.stop()
	_wake_timer.stop()
	_window_timer.stop()
	_set_phase(Phase.DONE)
	var result: GameResult = _make_result()
	_record(result, _level_now(), _level_decisions())
	finished.emit(result)
	if in_playlist:
		return  # the Adventure path shows the walk to the next stop instead

	prompt_label.text = ""
	if _inhibitions > 0:
		summary_label.text = Loc.t("You did it!") + "\n" + Loc.plural(_inhibitions, "You stopped 1 time!", "You stopped %d times!")
	elif _hits > 0 and config.rule == StopAndGoConfig.Rule.LIGHTS:
		summary_label.text = Loc.t("You did it!") + "\n" + Loc.plural(_hits, "You tapped 1 green light!", "You tapped %d green lights!")
	elif _hits > 0:
		summary_label.text = Loc.t("You did it!") + "\n" + Loc.plural(_hits, "You tapped 1 time!", "You tapped %d times!")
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


func _is_done() -> bool:
	return _phase == Phase.DONE


# --- Demo ---------------------------------------------------------------------------------------

func _on_help_pressed() -> void:
	if _phase != Phase.PLAY:
		return
	_count_help_request()
	_pause_play()
	await _run_needed_demos(true)
	_begin_play()


## The first time a sleepy level is reached mid-session, pause and show how the new rule works.
func _interrupt_for_sleepy_demo() -> void:
	if _phase != Phase.PLAY:
		return
	_pause_play()
	await _run_sleepy_demo()
	_begin_play()


## `force`: run them even if already seen (the "?" button).
func _run_needed_demos(force: bool) -> void:
	if force or _demo_requested:
		await _run_demo()
	if _sleepy_active() and (force or not GameState.has_flag(_sleepy_demo_flag())):
		await _run_sleepy_demo()


## "Show me how": the finger taps a green light, then points at a red one and shakes "no".
## Demo lights are not connected to the scoring, so nothing here is recorded.
func _run_demo() -> void:
	_demo_requested = false
	_set_phase(Phase.DEMO)
	var words: Array[String] = _demo_words()
	var green: StopGoLight = _make_demo_light(StopGoLight.Kind.GO, Vector2(0.27, 0.45))
	var red: StopGoLight = _make_demo_light(StopGoLight.Kind.STOP, Vector2(0.73, 0.45))
	prompt_label.text = words[0]
	_play_look_sound(green)
	await _wait(1.0)
	await _until_said()
	await _pointer.tap_at(_center_in_self(green))
	green.cheer()
	_play_note(0)
	await _wait(0.6)
	prompt_label.text = words[2]
	_play_look_sound(red)
	await _pointer.point_at(_center_in_self(red) + Vector2(0, 90))
	await _pointer.shake()
	red.decline()
	await _wait(0.8)
	await _until_said()
	_pointer.hide()
	prompt_label.text = Loc.t("Your turn!")
	await _wait(1.0)
	await _until_said()
	GameState.set_flag(_demo_flag())


## The demo's words for the rule: [go label, go speech, stop label, stop speech].
func _demo_words() -> Array[String]:
	match config.rule:
		StopAndGoConfig.Rule.OPPOSITE:
			return [Loc.t("Red: tap!"), Loc.t("Silly day! Today red means tap!"), Loc.t("Green: stop!"), Loc.t("And green means stop! Don't tap!")]
		StopAndGoConfig.Rule.SOUNDS:
			return [Loc.t("Bell: tap!"), Loc.t("A bell means tap!"), Loc.t("Drum: stop!"), Loc.t("A drum means stop! Don't tap!")]
		StopAndGoConfig.Rule.ANIMALS:
			return [Loc.t("Tap the animals!"), Loc.t("Tap the animals!"), Loc.t("Shh… sleeping!"), Loc.t("This one is sleeping. Don't tap!")]
	return [Loc.t("Green: tap!"), Loc.t("Green means tap!"), Loc.t("Red: stop!"), Loc.t("Red means stop! Don't tap!")]


## Sound Stop: a light rings its bell or drum as it appears.
func _play_look_sound(light: StopGoLight) -> void:
	if config.rule != StopAndGoConfig.Rule.SOUNDS or light == null:
		return
	_play_fx(_tones.high_bell() if light.kind == StopGoLight.Kind.GO else _tones.low_drum())


## "Show me how" for the waiting rule: the finger waits by a sleepy light, then taps once it wakes.
func _run_sleepy_demo() -> void:
	_set_phase(Phase.DEMO)
	var sleepy: StopGoLight = _make_demo_light(StopGoLight.Kind.SLEEPY, Vector2(0.5, 0.45))
	prompt_label.text = Loc.t("Shh… wait!")
	_say(Loc.t("This one is sleepy. Wait until it wakes up!"))
	await _wait(0.6)
	await _pointer.point_at(_center_in_self(sleepy) + Vector2(0, 130))
	await _wait(2.2)
	await _until_said()
	sleepy.wake()
	_play_fx(_tones.success_chime())
	prompt_label.text = Loc.t("Awake? Tap!")
	await _wait(0.8)
	await _until_said()
	await _pointer.tap_at(_center_in_self(sleepy))
	sleepy.cheer()
	_play_note(0)
	await _wait(0.8)
	_pointer.hide()
	prompt_label.text = Loc.t("Your turn!")
	await _wait(1.0)
	await _until_said()
	GameState.set_flag(_sleepy_demo_flag())


func _make_demo_light(kind: StopGoLight.Kind, at: Vector2) -> StopGoLight:
	var light: StopGoLight = _make_light(kind, _level_params().shape_cue, at)
	light.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return light


func _center_in_self(control: Control) -> Vector2:
	return control.get_global_rect().get_center() - get_global_rect().position


# --- Helpers ------------------------------------------------------------------------------------

func _make_timer(on_timeout: Callable) -> Timer:
	var timer: Timer = Timer.new()
	timer.one_shot = true
	timer.timeout.connect(on_timeout)
	add_child(timer)
	return timer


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


func _sleepy_demo_flag() -> String:
	return game_id + ".sleepy-demo-seen"


## Waits using a child Timer, so pending waits are dropped safely if this scene is freed.
func _wait(seconds: float) -> void:
	var timer: Timer = Timer.new()
	timer.one_shot = true
	add_child(timer)
	timer.start(seconds)
	await timer.timeout
	timer.queue_free()
