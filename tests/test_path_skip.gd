extends RefCounted
## Skip on the Adventure path: the child passes the stop they stand on without playing it. The stop
## is saved as skipped, the child stands on the next stop, and the skipped one is drawn without the
## done badge.

var failures: Array[String] = []
var _host: Node


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func setup(host: Node) -> void:
	_host = host


func test_skip_moves_the_child_on() -> void:
	var path: Dictionary = GameState.path()
	var saved: Dictionary = path.duplicate(true)
	var from: int = int(path["step"])
	var map: PathMap = (load("res://scenes/path/path_map.tscn") as PackedScene).instantiate() as PathMap
	map.sound_enabled = false
	_host.add_child(map)
	map.size = Vector2(720, 1280)
	for i: int in 4:
		await _host.get_tree().process_frame
	var skip: Button = map.go_holder.find_child("Skip", true, false) as Button
	check(skip != null, "a Skip button sits next to Go!")
	if skip != null:
		check(not skip.text.is_empty(), "Skip has a word on it")
		skip.pressed.emit()
		await _host.get_tree().create_timer(3.5).timeout
		var now: Dictionary = GameState.path()
		check(int(now["step"]) == from + 1, "skipping moves the child to the next stop")
		var last: Dictionary = (now["stops"] as Array).back()
		check(int(last.get("step", -1)) == from and bool(last.get("skipped", false)), "the stop is saved as skipped")
		check(map.path_view.is_skipped(from), "the map draws the stop as skipped")
		check(map.path_view.current_step() == from + 1, "the map stands on the next stop")
		check(map.current_game() == null, "no game started")
		check(map.go_holder.find_child("Skip", true, false) != null, "Skip is there again on the next stop")
	map.queue_free()
	path.clear()
	path.merge(saved)
	GameState.save_data()


## The path grows at the top when the child moves on: the map must not jump down for a moment and
## snap back (a flicker). The child's picture stays put on screen until it starts to walk.
func test_skip_does_not_flicker() -> void:
	var path: Dictionary = GameState.path()
	var saved: Dictionary = path.duplicate(true)
	var map: PathMap = (load("res://scenes/path/path_map.tscn") as PackedScene).instantiate() as PathMap
	map.sound_enabled = false
	_host.add_child(map)
	map.size = Vector2(720, 1280)
	for i: int in 4:
		await _host.get_tree().process_frame
	var avatar: Control = null
	for child: Node in map.path_view.get_children():
		if child is AvatarView:
			avatar = child as Control
	var skip: Button = map.go_holder.find_child("Skip", true, false) as Button
	check(skip != null and avatar != null, "the map has Skip and the child's picture")
	if skip != null and avatar != null:
		var before: float = avatar.get_global_rect().position.y
		skip.pressed.emit()
		var worst: float = 0.0
		for i: int in 4:
			await _host.get_tree().process_frame
			worst = maxf(worst, absf(avatar.get_global_rect().position.y - before))
		check(worst < 2.0, "the picture stays put on screen after Skip (moved %s px)" % worst)
		await _host.get_tree().create_timer(3.5).timeout
	map.queue_free()
	path.clear()
	path.merge(saved)
	GameState.save_data()


func test_parent_can_turn_skip_off_for_a_child() -> void:
	var child: String = str(GameState.active_player()["playerId"])
	var was: bool = GameState.path_skip_on(child)
	check(GameState.path_skip_on(child) == bool(GameState.path().get("skip", true)), "the setting lives in the child's path")
	GameState.set_path_skip_on(child, false)
	var map: PathMap = (load("res://scenes/path/path_map.tscn") as PackedScene).instantiate() as PathMap
	map.sound_enabled = false
	_host.add_child(map)
	map.size = Vector2(720, 1280)
	for i: int in 4:
		await _host.get_tree().process_frame
	check(map.go_holder.find_child("Skip", true, false) == null, "no Skip button when a parent turned it off")
	map.queue_free()
	GameState.set_path_skip_on(child, was)


func test_progress_page_switches_skip_for_that_child() -> void:
	var child: String = str(GameState.active_player()["playerId"])
	var was: bool = GameState.path_skip_on(child)
	ParentUi.select_player(child)
	var panel: ProgressPanel = ProgressPanel.new()
	_host.add_child(panel)
	await _host.get_tree().process_frame
	var off: Button = panel.find_child("SkipOff", true, false) as Button
	var on: Button = panel.find_child("SkipOn", true, false) as Button
	check(off != null and on != null, "the child's Adventure path card has Skip On / Off")
	if off != null and on != null:
		off.pressed.emit()
		check(not GameState.path_skip_on(child), "Off turns skip off for this child")
		check(off.button_pressed and not on.button_pressed, "Off shows as chosen")
		on.pressed.emit()
		check(GameState.path_skip_on(child), "On turns it back on")
	panel.queue_free()
	GameState.set_path_skip_on(child, was)


## Go! on the map hands the game a ticket for the stop the child stands on, and a finished run saved
## with that ticket moves the child on.
func test_go_gives_the_game_its_stop_ticket() -> void:
	var id: String = str(GameState.active_player()["playerId"])
	var data: Dictionary = GameState._player_data[id]
	var saved: Dictionary = data.duplicate(true)
	var map: PathMap = (load("res://scenes/path/path_map.tscn") as PackedScene).instantiate() as PathMap
	map.sound_enabled = false
	_host.add_child(map)
	map.size = Vector2(720, 1280)
	for i: int in 4:
		await _host.get_tree().process_frame
	var from: int = map.path_view.current_step()
	map._start_game()
	var game: MiniGame = map.current_game()
	check(game != null and game.path_ticket != null, "the game carries a path ticket")
	if game != null and game.path_ticket != null:
		check(game.path_ticket.step == from and game.path_ticket.player_id == id, "ticket for this child's current stop")
		var result: GameResult = GameResult.new()
		result.game_id = game.game_id
		result.started_at = "go-ticket-test"
		result.total_trials = 3
		game._record(result, 1, [])
		check(GameState.adventure_view().current == from + 1, "a finished run moves the child on")
	map.queue_free()
	await _host.get_tree().process_frame
	data.clear()
	data.merge(saved)
	GameState.save_data()


## A parent's Skip choice is saved in the child's path, so it must survive loading the save again.
func test_skip_choice_survives_loading() -> void:
	var off: Dictionary = GameState._clean_data({"path": {"step": 2, "skip": false}})
	check(not bool((off["path"] as Dictionary).get("skip", true)), "Skip off is kept on load")
	var old: Dictionary = GameState._clean_data({"path": {"step": 2}})
	check(bool((old["path"] as Dictionary).get("skip", true)), "an older save without the choice keeps Skip on")
