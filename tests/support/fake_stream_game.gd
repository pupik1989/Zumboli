extends TrialStreamGame
## A stand-in game for tests of TrialStreamGame: no targets and no art. A test brings targets
## (_target_shown) and says how each ended. Loaded by path (no class_name); never run as a suite.

## What the module asked of the game, in order: "start", "stop", "extra demo".
var events: Array[String] = []
## Targets on screen, for _put_away.
var on_screen: int = 0
## Levels from this one up have the extra rule (0: none).
var extra_from: int = 0


## Ten levels, 12 targets a session in blocks of 4, a window of one second.
class Rules extends TrialStreamConfig:
	func level_count() -> int:
		return 10


func _init() -> void:
	config = Rules.new()
	config.session_count = 12
	config.session_min = 12
	config.block_size = 4
	config.max_rt_variation = 0.0
	config.sound_enabled = false
	config.speak_prompts = false


func _ready() -> void:
	_build_stream_screen(Control.new(), Control.new())
	_start_session()


func _start_stream() -> void:
	events.append("start")


func _stop_stream() -> void:
	events.append("stop")


func _put_away() -> int:
	var count: int = on_screen
	on_screen = 0
	return count


func _time_window() -> float:
	return 1.0


func _has_extra_rule() -> bool:
	return extra_from > 0 and _session.level() >= extra_from


func _run_extra_demo() -> void:
	events.append("extra demo")
