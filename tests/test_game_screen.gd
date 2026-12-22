extends RefCounted
## Every game shows the same screen (GameScreen): Home, the progress bars and "?" in the same places and
## in the game's area colour, a play field below them, and a hidden "You did it!" panel. Puts the
## active child's data back as it was.

const _SIZES: Array[Vector2] = [Vector2(720, 1280), Vector2(1280, 720), Vector2(1280, 420)]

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


func _open(game: Dictionary, size: Vector2) -> MiniGame:
	var view: MiniGame = (load(str(game["scene"])) as PackedScene).instantiate()
	var quiet: GameConfig = view._game_config().duplicate() as GameConfig
	quiet.sound_enabled = false
	quiet.speak_prompts = false
	view.set("config", quiet)
	_host.add_child(view)
	view.set_anchors_preset(Control.PRESET_TOP_LEFT)
	view.size = size
	return view


func test_a_game_scene_is_only_its_root() -> void:
	for game: Dictionary in GameCatalog.GAMES:
		var nodes: int = (load(str(game["scene"])) as PackedScene).get_state().get_node_count()
		check(nodes == 1, "%s: the scene describes no screen of its own (%d nodes)" % [game["id"], nodes])


func test_every_game_has_the_same_screen() -> void:
	for size: Vector2 in _SIZES:
		var first: Array[Rect2] = []
		for game: Dictionary in GameCatalog.GAMES:
			var id: String = str(game["id"])
			var view: MiniGame = _open(game, size)
			for i: int in 4:
				await _host.get_tree().process_frame
			var screens: Array[Node] = view.find_children("*", "GameScreen", true, false)
			check(screens.size() == 1, "%s: one GameScreen" % id)
			if screens.size() == 1:
				var screen: GameScreen = screens[0] as GameScreen
				var bar: Array[Rect2] = [screen.home_button.get_global_rect(), screen.progress_dots.get_global_rect(), screen.help_button.get_global_rect()]
				if first.is_empty():
					first = bar
				check(bar == first, "%s at %s: the bar is where every game has it (%s)" % [id, size, bar])
				var whole: Rect2 = Rect2(Vector2.ZERO, size)
				for part: Rect2 in bar:
					check(whole.encloses(part), "%s at %s: the bar is on the screen (%s)" % [id, size, part])
				var field: Rect2 = screen.field.get_global_rect()
				check(whole.encloses(field) and field.size.y > 100.0 and field.position.y >= bar[0].end.y,
					"%s at %s: the field is under the bar (%s)" % [id, size, field])
				check(screen.progress_dots.area_color == view.area_color(), "%s: the bars are in the area colour" % id)
				check(not screen.prompt_label.visible and not view.summary_panel.visible, "%s: no prompt line, no summary yet" % id)
			view.queue_free()
			await _host.get_tree().process_frame


## The buttons do their job in every game: "?" follows the game, Play again starts a new session.
func test_every_game_is_wired() -> void:
	for game: Dictionary in GameCatalog.GAMES:
		var view: MiniGame = _open(game, _SIZES[0])
		await _host.get_tree().process_frame
		var found: Array[Node] = view.find_children("*", "GameScreen", true, false)
		if found.is_empty():
			check(false, "%s: has a GameScreen" % game["id"])
		else:
			var screen: GameScreen = found[0] as GameScreen
			for button: Button in [screen.home_button, screen.help_button, screen.play_again_button, screen.summary_home_button]:
				var own: int = 0
				for link: Dictionary in button.pressed.get_connections():
					if (link["callable"] as Callable).get_object() == view:
						own += 1
				check(own == 1, "%s: every button is connected once (%d)" % [game["id"], own])
		view.queue_free()
		await _host.get_tree().process_frame
