extends RefCounted
## Animal Sorting and Pattern Train played with real taps: a whole one-round session, and "?" after a
## wrong try, which brings the same card or train back with its first try still scored once. Every
## test puts the active child's data back as it was.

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


func teardown() -> void:
	GameState.restore(_id, _saved)


## The game in the tree: silent, past its demo, one round long.
func _open(game_id: String) -> MiniGame:
	GameState.set_flag(game_id + ".demo-seen")
	var game: MiniGame = (load(str(GameCatalog.find(game_id)["scene"])) as PackedScene).instantiate()
	var quiet: GameConfig = game._game_config().duplicate() as GameConfig
	quiet.sound_enabled = false
	quiet.speak_prompts = false
	quiet.session_count = 1
	quiet.session_min = 1
	game.set("config", quiet)
	_host.add_child(game)
	game.set_anchors_preset(Control.PRESET_TOP_LEFT)
	game.size = Vector2(720, 1280)
	return game


func _until(test: Callable, seconds: float = 20.0) -> bool:
	var end: int = Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < end:
		if test.call():
			return true
		await _host.get_tree().process_frame
	return bool(test.call())


func _seconds(seconds: float) -> void:
	await _host.get_tree().create_timer(seconds).timeout


func _tap(target: Control) -> void:
	for down: bool in [true, false]:
		var event: InputEventMouseButton = InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		event.position = target.get_global_rect().get_center()
		event.global_position = event.position
		_host.get_viewport().push_input(event, true)


## The "?" button (enabled only while the child may answer).
func _help(game: MiniGame) -> Button:
	for button: Node in game.find_children("*", "Button", true, false):
		for face: Node in button.get_children():
			if face is FlatRoundFace and (face as FlatRoundFace).kind == "help":
				return button as Button
	return null


func _sorting_ready(game: MiniGame) -> bool:
	return game.get("_current") != null and not _help(game).disabled


func _train_ready(game: MiniGame) -> bool:
	return (game.get("_cards") as Array).size() > 1 and not _help(game).disabled


func _answer_card(game: MiniGame, right: bool) -> SortItemView:
	for card: SortItemView in game.get("_cards"):
		if (card.item == (game.get("_puzzle") as Dictionary)["answer"]) == right:
			return card
	return null


func _spot(game: MiniGame, right: bool) -> SortBasket:
	var spots: Array = game.get("_baskets")
	var index: int = (game.get("_current") as SortItemView).category_index
	return spots[index if right else (index + 1) % spots.size()]


## Checks the one finished session: `trials` played, all right but `wrong` of them, saved once, and the level
## moved by `level_step`.
func _check_finished(game: MiniGame, results: Array[GameResult], trials: int, wrong: int, level_step: int) -> void:
	check(await _until(func() -> bool: return results.size() > 0, 10.0), "%s: finishes" % game.game_id)
	await _seconds(0.3)
	check(results.size() == 1, "%s: finishes once" % game.game_id)
	if results.is_empty():
		return
	var result: GameResult = results[0]
	check(result.completed, "%s: marked finished" % game.game_id)
	check(result.total_trials == trials and result.correct_answers == trials - wrong and result.incorrect_answers == wrong,
		"%s: %d trials, %d wrong (got %d: %d right, %d wrong)" % [game.game_id, trials, wrong, result.total_trials, result.correct_answers, result.incorrect_answers])
	check(result.difficulty_level == result.start_level + level_step, "%s: the level moves by %d (%d -> %d)" % [game.game_id, level_step, result.start_level, result.difficulty_level])
	check(game.summary_panel.visible, "%s: \"You did it!\" shows" % game.game_id)


func test_animal_sorting_whole_session() -> void:
	var game: MiniGame = _open("animal-sorting")
	var results: Array[GameResult] = []
	game.finished.connect(func(result: GameResult) -> void: results.append(result))
	await _until(func() -> bool: return _sorting_ready(game))
	var trials: int = (game.get("_deck") as Array).size()
	check(trials >= 3, "a round of cards (%d)" % trials)
	var last: Object = null
	for i: int in trials:
		check(await _until(func() -> bool: return _sorting_ready(game) and game.get("_current") != last), "card %d comes" % i)
		last = game.get("_current")
		if i == 1:
			_tap(_spot(game, false))
		_tap(_spot(game, true))
	await _check_finished(game, results, trials, 1, 0)
	game.queue_free()


func test_pattern_train_whole_session() -> void:
	var game: MiniGame = _open("pattern-train")
	var results: Array[GameResult] = []
	game.finished.connect(func(result: GameResult) -> void: results.append(result))
	var last: Dictionary = {}
	for i: int in 3:
		check(await _until(func() -> bool: return _train_ready(game) and not is_same(game.get("_puzzle"), last)), "train %d comes" % i)
		last = game.get("_puzzle")
		_tap(_answer_card(game, true))
	await _check_finished(game, results, 3, 0, 1)
	game.queue_free()


## A wrong try, "?", the demo, then the right answer: one trial, wrong, one request for help.
func _check_after_help(game: MiniGame) -> void:
	game.save_unfinished()
	var all: Array[GameResult] = GameResult.list_from(GameState.results_for(_id, game.game_id))
	check(all.size() == 1, "%s: saved once" % game.game_id)
	if all.is_empty():
		return
	check(all[0].total_trials == 1 and all[0].incorrect_answers == 1, "%s: the first try is scored once (%d trials, %d wrong)" % [game.game_id, all[0].total_trials, all[0].incorrect_answers])
	check(all[0].help_requests == 1, "%s: one request for help" % game.game_id)


func test_animal_sorting_brings_the_card_back() -> void:
	GameState.restore(_id, {})
	var game: MiniGame = _open("animal-sorting")
	await _until(func() -> bool: return _sorting_ready(game))
	var card: Object = game.get("_current")
	var item: SortItem = card.get("item")
	_tap(_spot(game, false))
	await _seconds(0.1)
	_help(game).pressed.emit()
	check(await _until(func() -> bool: return _sorting_ready(game) and game.get("_current") != card), "a card comes after the demo")
	check((game.get("_current") as SortItemView).item == item, "the same card comes back")
	_tap(_spot(game, true))
	await _seconds(0.1)
	_check_after_help(game)
	game.queue_free()


func test_pattern_train_brings_the_train_back() -> void:
	GameState.restore(_id, {})
	var game: MiniGame = _open("pattern-train")
	await _until(func() -> bool: return _train_ready(game))
	var puzzle: Dictionary = game.get("_puzzle")
	_tap(_answer_card(game, false))
	await _seconds(0.6)
	_help(game).pressed.emit()
	await _seconds(0.1)
	check(await _until(func() -> bool: return _train_ready(game)), "a train comes after the demo")
	check(is_same(game.get("_puzzle"), puzzle), "the same train comes back")
	_tap(_answer_card(game, true))
	await _seconds(0.1)
	_check_after_help(game)
	game.queue_free()
