extends RefCounted
## Stop & Go and Space Focus played with real taps, on short time windows: every outcome is saved in its
## own field, "?" puts away what is on screen without counting it, and a rule met for the first time
## mid-session is shown once. Every test puts the active child's data back as it was.

var failures: Array[String] = []
var _host: Node
var _id: String = ""
var _saved: Dictionary = {}


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func setup(host: Node) -> void:
	_host = host
	_id = str(GameState.active_player()["playerId"])
	_saved = GameState.snapshot(_id)
	GameState.restore(_id, {})


func teardown() -> void:
	GameState.restore(_id, _saved)


## The game in the tree, silent and past its demo: 8 trials in blocks of 4, no pace check, and ten
## levels alike (`level` is copied for each).
func _open(game_id: String, level: Resource) -> MiniGame:
	GameState.set_flag(game_id + ".demo-seen")
	var game: MiniGame = (load(str(GameCatalog.find(game_id)["scene"])) as PackedScene).instantiate()
	var quick: GameConfig = game._game_config().duplicate() as GameConfig
	quick.sound_enabled = false
	quick.speak_prompts = false
	quick.session_count = 8
	quick.session_min = 8
	quick.set("block_size", 4)
	quick.set("slow_rt_share", 0.0)
	quick.set("max_rt_variation", 0.0)
	var levels: Array = (quick.get("levels") as Array).duplicate()
	for i: int in levels.size():
		levels[i] = level.duplicate()
	quick.set("levels", levels)
	game.set("config", quick)
	_host.add_child(game)
	game.set_anchors_preset(Control.PRESET_TOP_LEFT)
	game.size = Vector2(720, 1280)
	return game


func _lights_level(stop_ratio: float, sleepy: float = 0.0) -> StopAndGoLevel:
	var level: StopAndGoLevel = StopAndGoLevel.new()
	level.gap = 0.05
	level.response_window = 0.4
	level.stop_ratio = stop_ratio
	level.sleepy_ratio = sleepy
	return level


func _stars_level(distractor_ratio: float) -> SpaceFocusLevel:
	var level: SpaceFocusLevel = SpaceFocusLevel.new()
	level.spawn_interval = 0.15
	level.lifetime = 0.8
	level.max_on_screen = 1
	level.distractor_ratio = distractor_ratio
	return level


func _tap(target: Control) -> void:
	for down: bool in [true, false]:
		var event: InputEventMouseButton = InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		event.position = target.get_global_rect().get_center()
		event.global_position = event.position
		_host.get_viewport().push_input(event, true)


## What is on screen now and still unanswered (null: nothing).
func _target(game: MiniGame) -> Control:
	if game.game_id == "space-focus":
		var stars: Array = game.get("_stars")
		return null if stars.is_empty() else stars[0] as Control
	return game.get("_light") as Control


func _is_go(target: Control) -> bool:
	return (target as SpaceStar).is_target if target is SpaceStar else (target as StopGoLight).is_go()


## Plays until the session ends: `tap(target)` says whether to tap each one, asked once it is up.
func _play(game: MiniGame, tap: Callable, seconds: float = 30.0) -> GameResult:
	var results: Array[GameResult] = []
	game.finished.connect(func(result: GameResult) -> void: results.append(result))
	var asked: Array[int] = []
	var end: int = Time.get_ticks_msec() + int(seconds * 1000.0)
	while results.is_empty() and Time.get_ticks_msec() < end:
		await _host.get_tree().process_frame
		var target: Control = _target(game)
		if target == null or asked.has(target.get_instance_id()):
			continue
		if target is StopGoLight and (target as StopGoLight).asleep and not tap.call(target):
			continue  # asked again once it wakes
		asked.append(target.get_instance_id())
		if tap.call(target):
			_tap(target)
	check(results.size() == 1, "%s: finishes" % game.game_id)
	if results.is_empty():
		return GameResult.new()
	return results[0]


func _check_counts(game: MiniGame, result: GameResult) -> void:
	var parts: int = result.correct_answers + result.incorrect_answers + result.missed_targets + result.correct_inhibitions + result.premature_responses
	check(result.completed and result.total_trials == 8 and parts == 8, "%s: 8 trials, each counted once (%d, %d)" % [game.game_id, result.total_trials, parts])


func _right_answers(game: MiniGame) -> void:
	var result: GameResult = await _play(game, _is_go)
	_check_counts(game, result)
	check(result.correct_answers > 0 and result.correct_inhibitions > 0 and result.correct_answers + result.correct_inhibitions == 8,
		"%s: taps and held-back taps are both right (%d, %d)" % [game.game_id, result.correct_answers, result.correct_inhibitions])
	check(result.error_types.is_empty(), "%s: no mistakes" % game.game_id)
	check(result.average_reaction_time_ms > 0.0, "%s: tap times are kept" % game.game_id)
	check(result.difficulty_level == mini(result.start_level + 2, 10), "%s: two good blocks, two levels up (%d -> %d)" % [game.game_id, result.start_level, result.difficulty_level])
	game.queue_free()


func _wrong_answers(game: MiniGame, error: String) -> void:
	var result: GameResult = await _play(game, func(target: Control) -> bool: return not _is_go(target))
	_check_counts(game, result)
	check(result.incorrect_answers > 0 and result.missed_targets > 0 and result.incorrect_answers + result.missed_targets == 8,
		"%s: wrong taps and missed targets (%d, %d)" % [game.game_id, result.incorrect_answers, result.missed_targets])
	check(int(result.error_types.get(error, 0)) == result.incorrect_answers and result.error_types.size() == 1, "%s: wrong taps are %s (%s)" % [game.game_id, error, result.error_types])
	check(result.average_reaction_time_ms == 0.0, "%s: wrong taps have no tap time" % game.game_id)
	check(result.difficulty_level == maxi(result.start_level - 2, 1), "%s: two hard blocks, down (%d -> %d)" % [game.game_id, result.start_level, result.difficulty_level])
	game.queue_free()


## "?" while something is on screen: it goes away uncounted, and the session still has all its trials.
func _help_mid_trial(game: MiniGame) -> void:
	var helped: Array[bool] = []
	var result: GameResult = await _play(game, func(target: Control) -> bool:
		if helped.is_empty():
			helped.append(true)
			(game.get("_help_button") as Button).pressed.emit()
			check(game._counted_trials() == 0 and _target(game) == null, "%s: put away, not counted" % game.game_id)
			check((game.get("_help_button") as Button).disabled, "%s: \"?\" is off during the demo" % game.game_id)
			return false
		return _is_go(target))
	_check_counts(game, result)
	check(result.help_requests == 1, "%s: one request for help" % game.game_id)
	check(result.correct_answers + result.correct_inhibitions == 8, "%s: all right after the demo" % game.game_id)
	game.queue_free()


## The level after the first block brings a new rule (`field` above 0): shown once, then play goes on.
func _new_rule(game: MiniGame, field: String, flag: String) -> void:
	var levels: Array = game._game_config().get("levels")
	for i: int in range(game._level_now(), levels.size()):
		(levels[i] as Resource).set(field, 0.4)
	check(not GameState.has_flag(game.game_id + flag), "%s: the rule is new" % game.game_id)
	var result: GameResult = await _play(game, func(target: Control) -> bool:
		if game._counted_trials() == 4:
			check(GameState.has_flag(game.game_id + flag), "%s: the rule is shown before its first trial" % game.game_id)
		return _is_go(target) and not (target is StopGoLight and (target as StopGoLight).asleep))
	_check_counts(game, result)
	check(result.help_requests == 0, "%s: the demo is not a request for help" % game.game_id)
	game.queue_free()


func test_stop_and_go_right() -> void:
	await _right_answers(_open("stop-and-go", _lights_level(0.5)))


func test_stop_and_go_wrong() -> void:
	await _wrong_answers(_open("stop-and-go", _lights_level(0.5)), "tapRedOctagon")


func test_stop_and_go_help() -> void:
	await _help_mid_trial(_open("stop-and-go", _lights_level(0.5)))


func test_stop_and_go_new_rule() -> void:
	await _new_rule(_open("stop-and-go", _lights_level(0.3)), "sleepy_ratio", ".sleepy-demo-seen")


func test_stop_and_go_too_early() -> void:
	GameState.set_flag("stop-and-go.sleepy-demo-seen")
	var game: MiniGame = _open("stop-and-go", _lights_level(0.0, 0.5))
	for level: StopAndGoLevel in game._game_config().get("levels"):
		level.sleepy_ratio = 1.0
	var result: GameResult = await _play(game, func(_target_now: Control) -> bool: return true)
	_check_counts(game, result)
	check(result.premature_responses > 0 and int(result.error_types.get("tapSleepy", 0)) == result.premature_responses,
		"taps on sleeping lights are early (%d, %s)" % [result.premature_responses, result.error_types])
	game.queue_free()


func test_space_focus_right() -> void:
	await _right_answers(_open("space-focus", _stars_level(0.5)))


func test_space_focus_wrong() -> void:
	await _wrong_answers(_open("space-focus", _stars_level(0.5)), "tapRed")


func test_space_focus_help() -> void:
	await _help_mid_trial(_open("space-focus", _stars_level(0.5)))


func test_space_focus_new_rule() -> void:
	await _new_rule(_open("space-focus", _stars_level(0.3)), "yellow_ratio", ".yellow-demo-seen")
