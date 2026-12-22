extends TrialStreamGame
## Stop & Go (impulse control and response inhibition): one big light at a time.
## Green: tap. Red: don't tap. Each light is one trial. Difficulty is checked after every block of
## lights and moves one level at a time on the ladder in StopAndGoConfig; each level changes one field.
## No visible timer, no score to beat; a wrong tap just makes the light wobble away.
## Top levels add the waiting rule (older children): a sleepy light must not be tapped until it
## wakes up. It wakes after a random delay, so it can't be counted. A tap while it still sleeps is a
## premature response: the light yawns and drifts off and the trial ends.
## The same game plays its forms (_rules().rule, one scene and config each): Opposite Day (red tap,
## green stop), Sound Stop (high bell tap, low drum stop) and Freeze Animals (tap the animals that pop
## up around the field, leave the sleeping one). The forms have no sleepy lights.

const _BACKDROP: GDScript = preload("res://scenes/games/stop_and_go/stop_go_backdrop.gd")
const _FIRST_LIGHT_DELAY: float = 0.8
const _MAX_STOPS_IN_A_ROW: int = 2
const _MAX_GOES_IN_A_ROW: int = 4

var _rule_hint: StopGoRuleHint
var _gap_timer: Timer
var _wake_timer: Timer
var _window_timer: Timer
var _light: StopGoLight = null


## Sound Stop is played by ear: no background music.
func needs_quiet() -> bool:
	return config != null and _rules().rule == StopAndGoConfig.Rule.SOUNDS


func _ready() -> void:
	_rule_hint = StopGoRuleHint.new()
	_build_stream_screen(_BACKDROP.new() as Control, _rule_hint)
	_gap_timer = _make_timer(_on_gap_timer)
	_wake_timer = _make_timer(_on_wake_timer)
	_window_timer = _make_timer(_on_window_timer)
	_start_session()


func _rules() -> StopAndGoConfig:
	return config as StopAndGoConfig


func _say_rule() -> void:
	match _rules().rule:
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
			if _has_extra_rule():
				_say(Loc.t("Green, tap! Red, stop! Sleepy ones: wait until they wake up!"))
			else:
				_say(Loc.t("Green, tap! Red, stop!"))


func _start_stream() -> void:
	_gap_timer.start(_FIRST_LIGHT_DELAY)


func _stop_stream() -> void:
	_gap_timer.stop()
	_wake_timer.stop()
	_window_timer.stop()


func _put_away() -> int:
	if _light == null:
		return 0
	_light.vanish()
	_light = null
	return 1


func _level_params() -> StopAndGoLevel:
	return _rules().levels[_session.level() - 1]


## Sleepy lights: the rule that only the top levels have.
func _has_extra_rule() -> bool:
	return _level_params().sleepy_ratio > 0.0


func _extra_demo_flag() -> String:
	return game_id + ".sleepy-demo-seen"


func _time_window() -> float:
	return _level_params().response_window


## A block of 6 lights has only 3-4 go lights, so 3 tap times are enough for the pace check.
func _pace_samples() -> int:
	return 3


func _apply_level() -> void:
	_rule_hint.set_rules(_level_params().shape_cue, _has_extra_rule(), _rules().rule)


# --- Lights -------------------------------------------------------------------------------------

func _on_gap_timer() -> void:
	if not is_playing() or _light != null or not _more_to_show():
		return
	var params: StopAndGoLevel = _level_params()
	var at: Vector2 = Vector2(0.5, 0.5)
	if _rules().rule == StopAndGoConfig.Rule.ANIMALS:
		at = Vector2(randf_range(0.28, 0.72), randf_range(0.25, 0.75))
	_light = _make_light(_choose_kind(params), params.shape_cue, at)
	_light.tapped.connect(_on_light_tapped)
	_target_shown()
	_play_look_sound(_light)
	if _light.asleep:
		_wake_timer.start(randf_range(_rules().wake_delay_min, _rules().wake_delay_max))
	else:
		_window_timer.start(params.response_window * _pace)


## Never more than two red or four green lights in a row. Sleepy lights count as "go" lights for that
## rule; `sleepy_ratio` is their share of all lights.
func _choose_kind(params: StopAndGoLevel) -> StopGoLight.Kind:
	if not _choose_go(params.stop_ratio, _MAX_GOES_IN_A_ROW, _MAX_STOPS_IN_A_ROW):
		return StopGoLight.Kind.STOP
	var go_share: float = maxf(0.01, 1.0 - params.stop_ratio)
	if params.sleepy_ratio > 0.0 and randf() < params.sleepy_ratio / go_share:
		return StopGoLight.Kind.SLEEPY
	return StopGoLight.Kind.GO


func _make_light(kind: StopGoLight.Kind, shape_cue: bool, at: Vector2 = Vector2(0.5, 0.5)) -> StopGoLight:
	var light: StopGoLight = StopGoLight.new()
	var animal: int = randi() % StopGoLight.ANIMALS.size()
	light.setup(kind, shape_cue, _rules().light_size, _rules().rule, animal)
	light.position = Vector2(field.size.x * at.x, field.size.y * at.y) - light.size / 2.0
	field.add_child(light)
	return light


func _on_wake_timer() -> void:
	if not is_playing() or _light == null or not _light.asleep:
		return
	_light.wake()
	_play_fx(_tones.success_chime())
	_window_timer.start(_level_params().response_window * _pace)


# --- Responses ----------------------------------------------------------------------------------

func _on_light_tapped(light: StopGoLight) -> void:
	if not is_playing() or light != _light or not light.is_alive():
		return
	_wake_timer.stop()
	_window_timer.stop()
	_light = null
	if light.asleep:
		light.yawn()
		_tapped_early("tapSleepy")
	elif light.is_go():
		light.cheer()
		_tapped_go(light.woke_ms)
	else:
		light.decline()
		# Red with the octagon (stop-sign) shape cue, or a round red light (no shape cue); in the
		# forms, the "stop" one (green on Opposite Day, the drum, the sleeping animal).
		if _rules().rule != StopAndGoConfig.Rule.LIGHTS:
			_tapped_stop("tapStop")
		else:
			_tapped_stop("tapRedOctagon" if light.shape_cue else "tapRedCircle")


## Nobody tapped before the response window ended (the child never sees this window).
func _on_window_timer() -> void:
	if not is_playing() or _light == null:
		return
	var light: StopGoLight = _light
	_light = null
	light.leave(light.is_go() and config.show_missed_targets)
	_ran_out(light.is_go())


func _trial_over() -> void:
	_gap_timer.start(_level_params().gap * _pace)


## The line under "You did it!": what the child did best.
func _summary_text() -> String:
	if _inhibitions > 0:
		return Loc.plural(_inhibitions, "You stopped 1 time!", "You stopped %d times!")
	if _hits > 0 and _rules().rule == StopAndGoConfig.Rule.LIGHTS:
		return Loc.plural(_hits, "You tapped 1 green light!", "You tapped %d green lights!")
	if _hits > 0:
		return Loc.plural(_hits, "You tapped 1 time!", "You tapped %d times!")
	return Loc.t("Let's play again!")


# --- Demo ---------------------------------------------------------------------------------------

## "Show me how": the finger taps a green light, then points at a red one and shakes "no".
## Demo lights are not connected to the scoring, so nothing here is recorded.
func _run_demo() -> void:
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


## The demo's words for the rule: [go label, go speech, stop label, stop speech].
func _demo_words() -> Array[String]:
	match _rules().rule:
		StopAndGoConfig.Rule.OPPOSITE:
			return [Loc.t("Red: tap!"), Loc.t("Silly day! Today red means tap!"), Loc.t("Green: stop!"), Loc.t("And green means stop! Don't tap!")]
		StopAndGoConfig.Rule.SOUNDS:
			return [Loc.t("Bell: tap!"), Loc.t("A bell means tap!"), Loc.t("Drum: stop!"), Loc.t("A drum means stop! Don't tap!")]
		StopAndGoConfig.Rule.ANIMALS:
			return [Loc.t("Tap the animals!"), Loc.t("Tap the animals!"), Loc.t("Shh… sleeping!"), Loc.t("This one is sleeping. Don't tap!")]
	return [Loc.t("Green: tap!"), Loc.t("Green means tap!"), Loc.t("Red: stop!"), Loc.t("Red means stop! Don't tap!")]


## Sound Stop: a light rings its bell or drum as it appears.
func _play_look_sound(light: StopGoLight) -> void:
	if _rules().rule != StopAndGoConfig.Rule.SOUNDS or light == null:
		return
	_play_fx(_tones.high_bell() if light.kind == StopGoLight.Kind.GO else _tones.low_drum())


## "Show me how" for the waiting rule: the finger waits by a sleepy light, then taps once it wakes.
func _run_extra_demo() -> void:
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


func _make_demo_light(kind: StopGoLight.Kind, at: Vector2) -> StopGoLight:
	var light: StopGoLight = _make_light(kind, _level_params().shape_cue, at)
	light.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return light
