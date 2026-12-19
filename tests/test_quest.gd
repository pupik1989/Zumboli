extends RefCounted
## The Quest game: a story moves on one moment per solved puzzle (saved before its scene plays), a
## finished story replays without changing progress, and the puzzles stay inside the play field.
## Runs only in the test user folder; each test starts the test child's stories from the beginning.

var failures: Array[String] = []
var _host: Node


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func setup(host: Node) -> void:
	_host = host
	var player: String = str(GameState.active_player().get("playerId", ""))
	for id: String in StoryProgress.IDS:
		GameState.restart_story(player, id)
	GameState.set_flag("quest.demo-seen")


func teardown() -> void:
	var player: String = str(GameState.active_player().get("playerId", ""))
	for id: String in StoryProgress.IDS:
		GameState.restart_story(player, id)


func _game(screen: Vector2) -> Control:
	var game: Control = (load("res://scenes/games/quest/quest.tscn") as PackedScene).instantiate()
	_host.add_child(game)
	game.set_anchors_preset(Control.PRESET_TOP_LEFT)
	game.position = Vector2.ZERO
	game.size = screen
	return game


func _until(test: Callable, seconds: float = 8.0) -> bool:
	var end: int = Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < end:
		if test.call():
			return true
		await _host.get_tree().process_frame
	return bool(test.call())


## Picks a story and waits for its puzzle (skipping the intro scene if one plays).
func _start(game: Control, story_id: String) -> bool:
	if not await _until(func() -> bool: return game.call("is_picking")):
		return false
	game.call("choose_story", story_id)
	return await _until(func() -> bool:
		game.call("skip_scene")
		return game.call("has_puzzle"))


func test_advance_story() -> void:
	var story: Dictionary = StoryProgress.empty()
	check(StoryProgress.advance(story, "stars") == 1, "first advance gives 1")
	check(StoryProgress.advance(story, "stars") == 2, "then 2")
	check(StoryProgress.is_started(story, "stars"), "intro counted as seen")
	for i: int in StoryProgress.MOMENTS:
		StoryProgress.advance(story, "stars")
	check(StoryProgress.advance(story, "stars") == -1, "-1 when done")
	check(StoryProgress.reached(story, "friends") == 0, "other stories unchanged")


func test_picker_shows_three() -> void:
	var picker: QuestPicker = QuestPicker.new()
	picker.size = Vector2(720, 1000)
	_host.add_child(picker)
	picker.setup(GameState.story())
	check(picker.card_count() == 3, "three story cards")
	picker.queue_free()


func test_solve_moves_story() -> void:
	var game: Control = _game(Vector2(720, 1280))
	check(await _start(game, "friends"), "a friends puzzle shows")
	var before: int = StoryProgress.reached(GameState.story(), "friends")
	game.call("solve_current")
	check(StoryProgress.reached(GameState.story(), "friends") == before + 1, "the story moved on one moment")
	game.queue_free()


func test_moment_saved_before_scene() -> void:
	var game: Control = _game(Vector2(720, 1280))
	check(await _start(game, "village"), "a village puzzle shows")
	game.call("solve_current")
	check(game.call("is_scene_playing"), "the scene is playing")
	check(StoryProgress.reached(GameState.story(), "village") == 1, "saved before the scene ends")
	game.queue_free()


func test_finished_story_replays() -> void:
	for i: int in StoryProgress.MOMENTS:
		GameState.advance_story("friends")
	var game: Control = _game(Vector2(720, 1280))
	check(await _start(game, "friends"), "a finished story still opens")
	check(game.call("is_replay"), "it is a replay")
	game.call("solve_current")
	check(StoryProgress.reached(GameState.story(), "friends") == StoryProgress.MOMENTS, "progress unchanged")
	game.queue_free()


func test_puzzle_inside_field() -> void:
	var locale: String = TranslationServer.get_locale()
	TranslationServer.set_locale("he")
	for screen: Vector2 in [Vector2(720, 1280), Vector2(1600, 900)]:
		for id: String in StoryProgress.IDS:
			var game: Control = _game(screen)
			check(await _start(game, id), "%s %s: puzzle shows" % [screen, id])
			var field: Control = game.get("field")
			var area: Rect2 = game.call("puzzle_rect")
			check(area.size.x > 100.0 and field.get_global_rect().grow(1.0).encloses(area),
				"%s %s: puzzle %s inside field %s" % [screen, id, area, field.get_global_rect()])
			var view: Control = game.get("_view")
			check(view.clip_contents and field.get_global_rect().grow(1.0).encloses(view.get_global_rect()),
				"%s %s: the painting stays inside the field" % [screen, id])
			game.queue_free()
			await _host.get_tree().process_frame
	TranslationServer.set_locale(locale)
