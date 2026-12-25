extends RefCounted
## The winning window on the Adventure path (WinWindow): it shows after a finished game, waits for the
## child, and its button walks them on, once.

var failures: Array[String] = []
var _host: Node


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func setup(host: Node) -> void:
	_host = host


func _wait(seconds: float) -> void:
	await _host.get_tree().create_timer(seconds).timeout


func test_window_between_game_and_walk() -> void:
	var id: String = str(GameState.active_player()["playerId"])
	var saved: Dictionary = GameState.snapshot(id)
	var map: PathMap = (load("res://scenes/path/path_map.tscn") as PackedScene).instantiate() as PathMap
	map.sound_enabled = false
	_host.add_child(map)
	map.size = Vector2(720, 1280)
	for i: int in 4:
		await _host.get_tree().process_frame
	var from: int = map.path_view.current_step()
	await map._start_game()
	var game: MiniGame = map.current_game()
	var result: GameResult = GameResult.new()
	result.game_id = game.game_id
	result.started_at = "win-window-test"
	result.total_trials = 3
	game._record(result, 1, [])
	game._done = true
	game.finished.emit(result)
	await _wait(1.5)
	var window: WinWindow = map.get_node_or_null("WinWindow") as WinWindow
	check(window != null, "the winning window shows after the game")
	if window != null:
		check(not game._game_buddy().is_out(), "only the window's monster is out")
		window.continue_button.pressed.emit()
		check(not window.continue_button.disabled, "a tap still meant for the game doesn't close it")
		await _wait(2.0)
		check(map.current_game() == game and not map.map_layer.visible, "it waits for the child")
		window.continue_button.pressed.emit()
		check(window.continue_button.disabled, "it closes once")
		await _wait(6.0)
		check(map.get_node_or_null("WinWindow") == null and map.current_game() == null, "window and game are gone")
		check(map.map_layer.visible and map.path_view.current_step() == from + 1, "the child stands on the next stop")
		check(not map._busy, "Go! works again")
	map.queue_free()
	await _host.get_tree().process_frame
	GameState.restore(id, saved)


func test_fits_every_screen() -> void:
	for screen: Vector2 in [Vector2(720, 1280), Vector2(960, 1280), Vector2(1280, 720)]:
		var holder: Control = Control.new()
		_host.add_child(holder)
		holder.size = screen
		var window: WinWindow = WinWindow.new("picture-pairs", Color.ORANGE)
		holder.add_child(window)
		await _wait(0.8)
		var area: Rect2 = Rect2(holder.global_position, screen)
		check(area.encloses(window._panel.get_global_rect()), "%s: the panel fits (%s)" % [screen, window._panel.get_global_rect()])
		holder.queue_free()
