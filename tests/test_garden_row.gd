extends RefCounted
## The Garden Row game: taps on the fox's turn do nothing, a row ends the game as a win, blocks are
## counted, and the garden stays inside the play field (also in Hebrew, on a phone and a PC).

var failures: Array[String] = []
var _host: Node


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func setup(host: Node) -> void:
	_host = host


func _game(screen: Vector2) -> Control:
	GameState.set_flag("garden-row.demo-seen")
	var game: Control = (load("res://scenes/games/garden_row/garden_row.tscn") as PackedScene).instantiate()
	_host.add_child(game)
	game.set_anchors_preset(Control.PRESET_TOP_LEFT)
	game.position = Vector2.ZERO
	game.size = screen
	return game


## Waits until `test` is true (or `seconds` pass); returns whether it became true.
func _until(test: Callable, seconds: float = 8.0) -> bool:
	var end: int = Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < end:
		if test.call():
			return true
		await _host.get_tree().process_frame
	return bool(test.call())


func test_taps_ignored_on_fox_turn() -> void:
	var game: Control = _game(Vector2(720, 1280))
	check(await _until(func() -> bool: return game.call("is_child_turn")), "child's turn comes")
	game.call("tap", Vector2i(0, 0))
	check(not game.call("is_child_turn"), "fox's turn after the child plants")
	var board: GardenBoard = game.call("board")
	var free: Vector2i = board.free_cells()[0]
	game.call("tap", free)
	check(board.at(free) == GardenBoard.EMPTY, "a tap on the fox's turn plants nothing")
	check(await _until(func() -> bool: return game.call("is_child_turn")), "child's turn again")
	var before: int = board.free_cells().size()
	game.call("tap", Vector2i(0, 0))
	check(board.free_cells().size() == before and game.call("is_child_turn"), "a taken patch does nothing")
	game.queue_free()


func test_child_row_ends_trial_as_win() -> void:
	var game: Control = _game(Vector2(720, 1280))
	check(await _until(func() -> bool: return game.call("is_child_turn")), "child's turn comes")
	var board: GardenBoard = game.call("board")
	board.place(Vector2i(0, 0), GardenBoard.CHILD)
	board.place(Vector2i(1, 0), GardenBoard.CHILD)
	game.call("tap", Vector2i(2, 0))
	check(int(game.get("wins")) == 1, "the row is a win")
	check(await _until(func() -> bool: return int(game.get("_correct")) == 1, 6.0), "the trial counts as right")
	game.queue_free()


func test_block_counted() -> void:
	var game: Control = _game(Vector2(720, 1280))
	check(await _until(func() -> bool: return game.call("is_child_turn")), "child's turn comes")
	var board: GardenBoard = game.call("board")
	board.place(Vector2i(0, 2), GardenBoard.FOX)
	board.place(Vector2i(1, 2), GardenBoard.FOX)
	game.call("tap", Vector2i(2, 2))
	check(int(game.get("blocks")) == 1, "the block is counted")
	game.queue_free()


func test_board_inside_field() -> void:
	var locale: String = TranslationServer.get_locale()
	TranslationServer.set_locale("he")
	for screen: Vector2 in [Vector2(720, 1280), Vector2(1600, 900)]:
		var game: Control = _game(screen)
		check(await _until(func() -> bool: return game.call("is_child_turn")), "%s: game starts" % screen)
		var field: Control = game.get("field")
		var garden: Rect2 = game.call("board_rect")
		check(garden.size.x > 100.0 and field.get_global_rect().grow(1.0).encloses(garden),
			"%s: garden %s inside field %s" % [screen, garden, field.get_global_rect()])
		game.queue_free()
		await _host.get_tree().process_frame
	TranslationServer.set_locale(locale)
