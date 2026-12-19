extends RefCounted
## Every game in the catalog starts a GameSession when it opens, with the catalog's game id, and the
## level to resume at and the result come from that session. Each game is closed again before any
## trial counts, so nothing is saved.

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
		check(game._session != null, "%s starts a session" % id)
		if game._session != null:
			check(game._level_now() == game._session.level(), "%s resumes at the session's level" % id)
			var result: GameResult = game._make_result()
			check(result != null and result.game_id == id, "%s builds its result with the catalog's id" % id)
			check(result != null and result.start_level == game._session.level(), "%s result starts at the session's level" % id)
		game.queue_free()
		await _host.get_tree().process_frame
	check(GameState.results_for(child).size() == results_before, "opening and closing games saves nothing")


## Home in every game goes back to where the game was opened from, in one place (MiniGame).
func test_home_is_shared() -> void:
	var game: MiniGame = MiniGame.new()
	check(game.has_method("_go_home"), "MiniGame knows the way home")
	game.free()
	for path: String in ["res://scripts/core/round_game.gd", "res://scenes/games/space_focus/space_focus.gd",
			"res://scenes/games/stop_and_go/stop_and_go.gd", "res://scenes/games/animal_sorting/animal_sorting.gd",
			"res://scenes/games/pattern_train/pattern_train.gd", "res://scenes/games/memory/memory_challenge.gd"]:
		check(not FileAccess.get_file_as_string(path).contains("func _go_home"), "%s has no copy of its own" % path.get_file())
