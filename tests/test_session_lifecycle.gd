extends RefCounted
## MiniGame runs every game's session from start to saved result: the demo before counted play, the
## save before `finished`, the summary (or none on the Adventure path), one saved result for a run
## stopped early and finished later, nothing saved for a game left during its demo, a stale session
## that stops, and the level moved by a round. Tested through a stand-in game
## (tests/support/fake_session_game.gd). Every test puts the active child's data back as it was.

const FakeGame: GDScript = preload("res://tests/support/fake_session_game.gd")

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
	_saved = (GameState._player_data[_id] as Dictionary).duplicate(true)


func teardown() -> void:
	var data: Dictionary = GameState._player_data[_id]
	data.clear()
	data.merge(_saved)
	GameState.save_data()


## A stand-in game with a game id never played before (so its demo flag starts unset), in the tree.
func _open(game_id: String = "", in_playlist: bool = false) -> MiniGame:
	var game: MiniGame = FakeGame.new()
	game.game_id = game_id if not game_id.is_empty() else "test-fake-%d" % Time.get_ticks_usec()
	game.in_playlist = in_playlist
	_host.add_child(game)
	return game


## Waits (up to `seconds`) until `done` returns true; a timeout is a failure.
func _until(done: Callable, seconds: float = 3.0) -> void:
	var end_ms: int = Time.get_ticks_msec() + int(seconds * 1000.0)
	while not done.call() and Time.get_ticks_msec() < end_ms:
		await _host.get_tree().process_frame
	if not done.call():
		failures.append("timed out after %s s waiting for a condition" % seconds)


func _seconds(seconds: float) -> void:
	await _host.get_tree().create_timer(seconds).timeout


func _play_all(game: MiniGame) -> void:
	while not game.call("_is_done"):
		game.call("play_trial", true)


func _plays(game: MiniGame) -> int:
	return (game.get("events") as Array[String]).count("play")


func test_demo_first_then_counted_play() -> void:
	var game: MiniGame = _open()
	await _until(func() -> bool: return _plays(game) >= 1)
	var events: Array[String] = game.get("events")
	check(events == ["before:true", "play"], "the first time: the demo, then counted play (%s)" % [events])
	var results: Array[GameResult] = []
	game.finished.connect(func(result: GameResult) -> void: results.append(result))
	_play_all(game)
	check(results.size() == 1, "finished once")
	if results.size() == 1:
		check(results[0].duration_seconds < float(game.get("demo_seconds")),
			"the demo is not counted in the duration (%s s)" % results[0].duration_seconds)
	game.play_again_button.pressed.emit()
	await _until(func() -> bool: return _plays(game) >= 2)
	check(events.slice(2) == ["before:false", "play"], "Play again: no demo, then counted play (%s)" % [events])
	game.queue_free()


func test_saved_before_finished() -> void:
	var game: MiniGame = _open()
	await _until(func() -> bool: return _plays(game) >= 1)
	var saved_at_finish: Array[int] = []
	game.finished.connect(func(_result: GameResult) -> void:
		saved_at_finish.append(GameState.results_for(_id, game.game_id).size()))
	_play_all(game)
	check(saved_at_finish == [1], "the result is saved before `finished` (%s)" % [saved_at_finish])
	game.queue_free()


func test_playlist_skips_summary() -> void:
	var game: MiniGame = _open("", true)
	await _until(func() -> bool: return _plays(game) >= 1)
	_play_all(game)
	check(not game.summary_panel.visible, "on the Adventure path: no summary")
	game.queue_free()
	var free_play: MiniGame = _open()
	await _until(func() -> bool: return _plays(free_play) >= 1)
	_play_all(free_play)
	check(free_play.summary_panel.visible, "in free play: the summary shows")
	check(free_play.summary_label.text.begins_with(Loc.t("You did it!")), "the summary says \"You did it!\"")
	free_play.queue_free()


func test_stopped_early_then_finished_saves_once() -> void:
	var game: MiniGame = _open()
	await _until(func() -> bool: return _plays(game) >= 1)
	game.call("play_trial", true)
	game.save_unfinished()
	game.save_unfinished()
	var results: Array[Dictionary] = GameState.results_for(_id, game.game_id)
	check(results.size() == 1 and not bool(results[0].get("completed", true)), "stopped early: one result, not completed")
	_play_all(game)
	results = GameState.results_for(_id, game.game_id)
	check(results.size() == 1 and bool(results[0].get("completed", false)), "finished later: the same result, now completed")
	game.queue_free()


func test_left_during_demo_saves_nothing() -> void:
	var game: MiniGame = _open()
	var id: String = game.game_id
	var demo_seconds: float = game.get("demo_seconds")
	await _until(func() -> bool: return (game.get("events") as Array[String]).has("before:true"))
	game.save_unfinished()  # what leaving the game runs: no counted trial yet, so nothing to save
	check(GameState.results_for(_id, id).is_empty(), "leaving during the demo records nothing")
	game.free()
	await _seconds(demo_seconds * 2.0)
	check(GameState.results_for(_id, id).is_empty(), "nothing is saved after the demo would have ended")
	check(not GameState.has_flag(id + ".demo-seen"), "the demo is not marked as seen")


func test_stale_session_stops() -> void:
	var game: MiniGame = _open()
	await _until(func() -> bool: return (game.get("events") as Array[String]).has("before:true"))
	game.call("_start_session")
	await _until(func() -> bool: return _plays(game) >= 1)
	await _seconds(float(game.get("demo_seconds")) * 2.0)
	check(_plays(game) == 1, "only the latest session plays (%s)" % [game.get("events")])
	game.queue_free()


func test_judge_round_moves_the_level() -> void:
	# A catalog game, so its levels can move (an unknown id gets min = max = 1).
	var game: MiniGame = _open("pattern-train")
	game.set("demo_seconds", 0.05)
	await _until(func() -> bool: return _plays(game) >= 1)
	var plan: Dictionary = GameState.session_plan("pattern-train")
	var low: int = maxi(1, int(plan["min"]))
	var high: int = mini(5, int(plan["max"]))
	var start: int = game._level_now()
	var no_rts: Array[float] = []
	check(high > low, "pattern-train's levels can move (%d..%d)" % [low, high])
	if start < high:
		game.call("_judge_round", 1.0, 0.8, 0.5, no_rts, 0.0, 0.0)
		check(game._level_now() == start + 1, "a good round moves the level up (%d → %d)" % [start, game._level_now()])
		game.call("_judge_round", 0.6, 0.8, 0.5, no_rts, 0.0, 0.0)
		check(game._level_now() == start + 1, "a round in between keeps the level")
		game.call("_judge_round", 0.2, 0.8, 0.5, no_rts, 0.0, 0.0)
		check(game._level_now() == start, "a hard round moves the level down")
	else:
		game.call("_judge_round", 0.2, 0.8, 0.5, no_rts, 0.0, 0.0)
		check(game._level_now() == start - 1, "a hard round moves the level down (%d → %d)" % [start, game._level_now()])
		game.call("_judge_round", 0.6, 0.8, 0.5, no_rts, 0.0, 0.0)
		check(game._level_now() == start - 1, "a round in between keeps the level")
		game.call("_judge_round", 1.0, 0.8, 0.5, no_rts, 0.0, 0.0)
		check(game._level_now() == start, "a good round moves the level up")
	game.queue_free()


func test_memory_demo_not_timed() -> void:
	var scene: PackedScene = load("res://scenes/games/memory/memory_challenge.tscn")
	var game: MiniGame = scene.instantiate()
	game.game_id = "test-memory-%d" % Time.get_ticks_usec()
	# Quiet and mute, on a copy so the shared config resource is left alone.
	var config: MemoryConfig = game.get("config").duplicate()
	config.sound_enabled = false
	config.speak_prompts = false
	game.set("config", config)
	_host.add_child(game)
	var flag: String = game.game_id + ".demo-seen"
	var started_ms: int = Time.get_ticks_msec()
	# The base sets the demo flag right before counted play begins.
	await _until(func() -> bool: return GameState.has_flag(flag), 30.0)
	var demo_seconds: float = float(Time.get_ticks_msec() - started_ms) / 1000.0
	check(GameState.has_flag(flag), "the opening demo ran and set its flag")
	check(demo_seconds > 1.0, "the opening demo took a while (%s s)" % demo_seconds)
	var result: GameResult = game._make_result()
	check(result.duration_seconds < 1.0, "the demo is not counted in the duration (%s s, demo %s s)" % [result.duration_seconds, demo_seconds])
	game.queue_free()


func test_pattern_train_play_again_starts_a_round() -> void:
	var scene: PackedScene = load("res://scenes/games/pattern_train/pattern_train.tscn")
	var game: MiniGame = scene.instantiate()
	game.game_id = "test-pattern-%d" % Time.get_ticks_usec()
	var config: PatternConfig = game.get("config").duplicate()
	config.sound_enabled = false
	config.speak_prompts = false
	game.set("config", config)
	GameState.set_flag(game.game_id + ".demo-seen")  # no opening demo
	_host.add_child(game)
	var play: int = game.Phase.PLAY
	await _until(func() -> bool: return int(game.get("_phase")) == play, 30.0)
	check(int(game.get("_phase")) == play, "the first session reaches play")
	game._finish_session()
	check(int(game.get("_phase")) == game.Phase.DONE, "the finished session is done")
	game._start_session()  # what Play again does
	await _until(func() -> bool: return int(game.get("_phase")) == play, 30.0)
	check(int(game.get("_phase")) == play, "Play again shows a train and reaches play")
	game.queue_free()
