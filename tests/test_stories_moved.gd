extends RefCounted
## The picture stories live only in the Quest now: no story button on the home page, nothing on the
## path, and progress from older saves is kept.

var failures: Array[String] = []
var _host: Node


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func setup(host: Node) -> void:
	_host = host


func test_old_save_progress_kept() -> void:
	var story: Dictionary = StoryProgress.clean({"active": "stars", "stories": {"stars": {"reached": 4, "introSeen": true}}})
	check(StoryProgress.reached(story, "stars") == 4, "old progress kept")
	var picker: QuestPicker = QuestPicker.new()
	picker.size = Vector2(720, 1000)
	_host.add_child(picker)
	picker.setup(story)
	check(picker.card_count() == 3, "picker shows three cards for an old save")
	picker.queue_free()


func test_no_story_button() -> void:
	var player: String = str(GameState.active_player().get("playerId", ""))
	GameState.restart_story(player, "friends")
	GameState.advance_story("friends")
	# With several children the home page would open "Who's playing?" (a scene change): skip it.
	var chosen: bool = GameState.player_chosen
	GameState.player_chosen = true
	# A child without an age would send the home page to the first-setup screen (a scene change).
	while not GameState.child_needing_setup().is_empty():
		var ageless: Dictionary = GameState.child_needing_setup()
		GameState.update_player(str(ageless["playerId"]), str(ageless["displayName"]), 6, str(ageless["avatar"]), "")
	var menu: Node = (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	_host.add_child(menu)
	await _host.get_tree().process_frame
	check(menu.find_child("StoryButton", true, false) == null, "no story button on the home page")
	menu.queue_free()
	GameState.player_chosen = chosen
	GameState.restart_story(player, "friends")


func test_path_has_no_followers() -> void:
	check(not ResourceLoader.exists("res://scenes/path/path_followers.gd"), "path followers removed")
	var source: String = FileAccess.get_file_as_string("res://scenes/path/path_map.gd")
	check(not source.contains("StoryScenePlayer"), "the path plays no story scenes")
