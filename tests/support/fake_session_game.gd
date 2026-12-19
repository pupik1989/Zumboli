extends MiniGame
## A stand-in game for tests of MiniGame's session lifecycle: no board, no art. It builds the four
## summary nodes in code, writes what the lifecycle asked of it into `events`, and plays a trial
## whenever a test calls play_trial(). Loaded by path (no class_name); never run as a suite.

## Three trials a session at every age; no sound or speech in tests.
var config: GameConfig
## What the lifecycle did, in order: "before:true" / "before:false" (the hook ran, first time or
## not), "play" (counted play began).
var events: Array[String] = []
## How long the opening demo takes (only on the first time).
var demo_seconds: float = 0.6
## The game's own ladder: min level, max level, up after, down after.
var ladder: Vector4i = Vector4i(1, 5, 1, 1)

var _correct: int = 0
var _incorrect: int = 0


func _init() -> void:
	config = GameConfig.new()
	config.session_count = 3
	config.session_min = 3
	config.sound_enabled = false
	config.speak_prompts = false


func _ready() -> void:
	_build_summary()
	play_again_button.pressed.connect(_start_session)
	_start_session()


## One trial, right or wrong; the session finishes once `_session_length` trials are played.
func play_trial(correct: bool) -> void:
	if _done:
		return
	if correct:
		_correct += 1
	else:
		_incorrect += 1
	if _counted_trials() >= _session_length:
		_finish_session()


# --- MiniGame hooks -------------------------------------------------------------------------------

func _game_config() -> GameConfig:
	return config


func _session_ladder() -> Vector4i:
	return ladder


func _prepare_session() -> void:
	_correct = 0
	_incorrect = 0


func _before_counted_play(first_time: bool) -> void:
	events.append("before:%s" % first_time)
	if first_time:
		await _wait(demo_seconds)


func _play_session(_token: int) -> void:
	events.append("play")


func _make_result() -> GameResult:
	var result: GameResult = _session.result(Time.get_ticks_msec())
	result.total_trials = _counted_trials()
	result.correct_answers = _correct
	result.incorrect_answers = _incorrect
	_add_process_counts(result)
	return result


func _counted_trials() -> int:
	return _correct + _incorrect


# --- Screen ---------------------------------------------------------------------------------------

## The summary the way the games lay it out (Juice.summary_in looks for the shade and the panel).
func _build_summary() -> void:
	summary_panel = Control.new()
	summary_panel.hide()
	add_child(summary_panel)
	summary_panel.add_child(ColorRect.new())
	var center: CenterContainer = CenterContainer.new()
	summary_panel.add_child(center)
	var panel: PanelContainer = PanelContainer.new()
	center.add_child(panel)
	var box: VBoxContainer = VBoxContainer.new()
	panel.add_child(box)
	summary_label = Label.new()
	box.add_child(summary_label)
	play_again_button = Button.new()
	box.add_child(play_again_button)
	summary_home_button = Button.new()
	box.add_child(summary_home_button)
