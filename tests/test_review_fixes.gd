extends RefCounted
## Fixes from the final review: Adventures games never reach the path (even as a parent's focus
## game); a child who wins is not counted as missing a block, and the hint never hides their win;
## a right treehouse part at the wrong angle is a turning reminder, not a wrong try.

var failures: Array[String] = []
var _host: Node


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func setup(host: Node) -> void:
	_host = host


func test_focus_off_path_ignored() -> void:
	for game_id: String in ["quest", "garden-row"]:
		for group: String in ["little", "middle", "big"]:
			var stops: Array[String] = PathPlanner.games(40, 7, [{"from": 0, "game": game_id}], group)
			check(not stops.has(game_id), "%s focus (%s) stays off the path" % [game_id, group])


func test_focus_choices_skip_off_path() -> void:
	var source: String = FileAccess.get_file_as_string("res://scenes/parent/progress_panel.gd")
	check(source.contains("on_path_game"), "focus choices filter off-path games")


func _garden() -> Control:
	GameState.set_flag("garden-row.demo-seen")
	var game: Control = (load("res://scenes/games/garden_row/garden_row.tscn") as PackedScene).instantiate()
	_host.add_child(game)
	game.set_anchors_preset(Control.PRESET_TOP_LEFT)
	game.size = Vector2(720, 1280)
	return game


func _until(test: Callable, seconds: float = 8.0) -> bool:
	var end: int = Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < end:
		if test.call():
			return true
		await _host.get_tree().process_frame
	return bool(test.call())


func test_win_is_not_a_missed_block() -> void:
	var game: Control = _garden()
	check(await _until(func() -> bool: return game.call("is_child_turn")), "child's turn comes")
	var board: GardenBoard = GardenBoard.new(3, 3)
	game.set("_board", board)
	(game.get("_view") as GardenView).board = board
	board.place(Vector2i(0, 0), GardenBoard.CHILD)
	board.place(Vector2i(1, 0), GardenBoard.CHILD)
	board.place(Vector2i(0, 2), GardenBoard.FOX)
	board.place(Vector2i(1, 2), GardenBoard.FOX)
	game.call("_offer_hint", game.get("_token"), game.get("_moves"))
	await _host.get_tree().process_frame
	var view: GardenView = game.get("_view")
	check(view.glow != Vector2i(2, 2), "no block hint while the child can win")
	game.call("tap", Vector2i(2, 0))
	var errors: Dictionary = game.get("_error_types")
	check(not errors.has("missedBlock"), "a winning move is not a missed block")
	game.queue_free()


func test_wrong_angle_reminds_to_turn() -> void:
	var view: PuzzleView = PuzzleView.new()
	view.size = Vector2(720, 900)
	_host.add_child(view)
	view.setup("village", 1, {"kind": "build", "slots": [{"shape": "plank", "turn": 0}],
		"choices": [{"shape": "plank", "size": 1.0, "turn": 90}], "turning": true})
	var wrong: Array[int] = [0]
	var turn: Array[int] = [0]
	view.wrong_try.connect(func() -> void: wrong[0] += 1)
	if view.has_signal("needs_turn"):
		view.connect("needs_turn", func() -> void: turn[0] += 1)
	view.tap_choice(0)
	view.tap_slot(0)
	check(wrong[0] == 0, "the right part at the wrong angle is not a wrong try")
	check(turn[0] == 1, "it asks to turn the part")
	check(not view.is_done(), "not placed yet")
	view.tap_choice(0)
	view.tap_slot(0)
	check(view.is_done(), "placed once turned")
	view.queue_free()
