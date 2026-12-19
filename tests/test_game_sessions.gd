extends RefCounted
## Every game in the catalog opens with its catalog id and, closed again before any trial counts, saves
## nothing; and none of the games keeps its own copy of the session lifecycle.

var failures: Array[String] = []
var _host: Node


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func setup(host: Node) -> void:
	_host = host


func test_every_game_runs_a_session() -> void:
	var child: String = str(GameState.active_player()["playerId"])
	var results_before: int = GameState.results_for(child).size()
	for entry: Dictionary in GameCatalog.GAMES:
		var scene: PackedScene = load(str(entry["scene"])) as PackedScene
		var game: MiniGame = scene.instantiate() as MiniGame
		if game is MiniGame and "sound_enabled" in game:
			game.set("sound_enabled", false)
		_host.add_child(game)
		game.size = Vector2(720, 1280)
		var id: String = str(entry["id"])
		# Opening a game starts its session (the base's job); no counted trial has been played, so
		# leaving it saves nothing, however the game was written.
		check(game.game_id == id, "%s opens with the catalog's id" % id)
		game.save_unfinished()
		check(GameState.results_for(child).size() == results_before,
			"%s: opening and leaving saves nothing" % id)
		game.queue_free()
		await _host.get_tree().process_frame
	check(GameState.results_for(child).size() == results_before, "opening and closing games saves nothing")


## No game keeps a copy of the session lifecycle: MiniGame owns _start_session and _finish_session (and
## the way home), and the games only fill in hooks.
func test_no_game_copies_the_lifecycle() -> void:
	var game: MiniGame = MiniGame.new()
	check(game.has_method("_go_home"), "MiniGame knows the way home")
	game.free()
	for path: String in ["res://scripts/core/round_game.gd", "res://scenes/games/space_focus/space_focus.gd",
			"res://scenes/games/stop_and_go/stop_and_go.gd", "res://scenes/games/animal_sorting/animal_sorting.gd",
			"res://scenes/games/pattern_train/pattern_train.gd", "res://scenes/games/memory/memory_challenge.gd"]:
		var source: String = FileAccess.get_file_as_string(path)
		for copy: String in ["func _start_session", "func _finish_session", "func _go_home"]:
			check(not source.contains(copy), "%s has no copy of `%s`" % [path.get_file(), copy])
