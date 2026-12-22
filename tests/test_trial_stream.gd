extends RefCounted
## TrialStreamGame, with a stand-in game: how outcomes, blocks, the pace check and pauses count. No
## targets are waited for. Every test puts the active child's data back as it was.

const _FAKE: String = "res://tests/support/fake_stream_game.gd"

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


## A catalog id, so the levels can move; past its demo and already playing.
func _open(extra_from_next: bool = false) -> TrialStreamGame:
	GameState.set_flag("space-focus.demo-seen")
	var game: TrialStreamGame = (load(_FAKE) as GDScript).new()
	game.game_id = "space-focus"
	_host.add_child(game)
	await _until(func() -> bool: return (game.get("events") as Array).has("start"))
	if extra_from_next:
		game.set("extra_from", game._level_now() + 1)
	return game


func _until(test: Callable, seconds: float = 5.0) -> void:
	var end: int = Time.get_ticks_msec() + int(seconds * 1000.0)
	while not test.call() and Time.get_ticks_msec() < end:
		await _host.get_tree().process_frame


## `count` targets tapped `ms` after they opened.
func _hits(game: TrialStreamGame, count: int, ms: int = 100) -> void:
	for i: int in count:
		game._target_shown()
		game._tapped_go(Time.get_ticks_msec() - ms)


func test_each_outcome_has_its_own_count() -> void:
	var game: TrialStreamGame = await _open()
	_hits(game, 2)
	game._target_shown()
	game._tapped_stop("tapRed")
	game._target_shown()
	game._tapped_early("tapSleepy")
	game._target_shown()
	game._ran_out(true)
	game._target_shown()
	game._ran_out(false)
	var result: GameResult = game._make_result()
	check(result.total_trials == 6 and result.correct_answers == 2 and result.incorrect_answers == 1, "taps")
	check(result.premature_responses == 1 and result.missed_targets == 1 and result.correct_inhibitions == 1, "early, missed, held back")
	check(result.error_types == {"tapRed": 1, "tapSleepy": 1}, "mistakes by kind (%s)" % result.error_types)
	game.queue_free()


func test_a_block_moves_the_level() -> void:
	var game: TrialStreamGame = await _open()
	var start: int = game._level_now()
	_hits(game, 3)
	check(game._level_now() == start, "not before the block is full")
	_hits(game, 1)
	check(game._level_now() == start + 1, "a good block: up")
	for i: int in 4:
		game._target_shown()
		game._ran_out(i < 2)
	check(game._level_now() == start + 1, "half right: stays")
	for i: int in 3:
		game._target_shown()
		game._ran_out(true)
	check(not game._is_done(), "one target to go")
	game._target_shown()
	game._ran_out(true)
	check(game._level_now() == start, "a hard block: down")
	check(game._is_done() and not game.is_playing(), "the last target ends the session")
	game.queue_free()


func test_a_slow_block_waits() -> void:
	var game: TrialStreamGame = await _open()
	var start: int = game._level_now()
	var slow: int = int(1000.0 * game._pace * 0.9)
	_hits(game, 4, slow)
	check(game._level_now() == start, "all right but slow: stays")
	_hits(game, 4, 100)
	check(game._level_now() == start + 1, "the slow block's times are forgotten: up")
	game.queue_free()


func test_no_more_than_the_limit_in_a_row() -> void:
	var game: TrialStreamGame = await _open()
	var longest: Dictionary[bool, int] = {true: 0, false: 0}
	var last: bool = true
	var run: int = 0
	for i: int in 400:
		var go: bool = game._choose_go(0.5, 4, 2)
		run = run + 1 if go == last else 1
		last = go
		longest[go] = maxi(longest[go], run)
	check(longest[true] == 4 and longest[false] == 2, "at most 4 go and 2 stop in a row (%s)" % longest)
	game.queue_free()


func test_a_pause_puts_targets_away_uncounted() -> void:
	var game: TrialStreamGame = await _open(true)
	_hits(game, 3)
	game._target_shown()
	game._target_shown()
	game.set("on_screen", 1)
	game._tapped_go(Time.get_ticks_msec() - 100)  # the fourth: the next level has the extra rule
	await _host.get_tree().process_frame
	check(game._counted_trials() == 4 and game._shown == 4, "the other target is put away (%d of %d)" % [game._counted_trials(), game._shown])
	check((game.get("events") as Array).slice(1) == ["stop", "extra demo"], "play stops, then the rule is shown (%s)" % [game.get("events")])
	check(not game.is_playing(), "nothing counts during the demo")
	await _until(func() -> bool: return (game.get("events") as Array).size() == 4)
	check((game.get("events") as Array)[-1] == "start" and game.is_playing(), "play goes on")
	_hits(game, 4)
	await _host.get_tree().process_frame
	check((game.get("events") as Array).count("extra demo") == 1, "shown once")
	game.queue_free()
