extends RefCounted
## The two-door home screen: an Adventure door (the path) and a Games door (the island), both fully on
## screen on a phone and a PC, the break cover over them; the Games island has the family areas, no
## trail area, and a Home button; a family's games come back to the island.

var failures: Array[String] = []
var _host: Node


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func setup(host: Node) -> void:
	_host = host


## The home page without a scene change: a chosen child who has an age.
func _menu(screen: Vector2) -> Control:
	GameState.player_chosen = true
	while not GameState.child_needing_setup().is_empty():
		var ageless: Dictionary = GameState.child_needing_setup()
		GameState.update_player(str(ageless["playerId"]), str(ageless["displayName"]), 6, str(ageless["avatar"]), "")
	var menu: Control = (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	_host.add_child(menu)
	menu.set_anchors_preset(Control.PRESET_TOP_LEFT)
	menu.position = Vector2.ZERO
	menu.size = screen
	return menu


func _frames(count: int) -> void:
	for i: int in count:
		await _host.get_tree().process_frame


func test_doors_open_path_and_games() -> void:
	var chosen: bool = GameState.player_chosen
	var menu: Control = _menu(Vector2(720, 1280))
	await _frames(2)
	var adventure: Button = menu.find_child("AdventureDoor", true, false) as Button
	var games: Button = menu.find_child("GamesDoor", true, false) as Button
	check(adventure != null and str(adventure.get_meta("scene", "")) == "res://scenes/path/path_map.tscn", "Adventure opens the path")
	check(games != null and str(games.get_meta("scene", "")) == "res://scenes/games_island.tscn", "Games opens the island")
	check(menu.find_child("Map", true, false) == null, "no island on the home page")
	menu.queue_free()
	GameState.player_chosen = chosen


func test_doors_fit_phone_and_pc() -> void:
	var chosen: bool = GameState.player_chosen
	for screen: Vector2 in [Vector2(720, 1280), Vector2(1600, 900)]:
		var menu: Control = _menu(screen)
		await _frames(4)
		var area: Rect2 = Rect2(Vector2.ZERO, screen)
		for door_name: String in ["AdventureDoor", "GamesDoor"]:
			var door: Control = menu.find_child(door_name, true, false) as Control
			var rect: Rect2 = Rect2(door.global_position, door.size)
			check(area.encloses(rect), "%s: %s on screen (%s)" % [screen, door_name, rect])
			check(door.size.x >= 200.0, "%s: %s is big (%s)" % [screen, door_name, door.size])
		var a: Control = menu.find_child("AdventureDoor", true, false) as Control
		var g: Control = menu.find_child("GamesDoor", true, false) as Control
		var side_by_side: bool = absf(a.global_position.y - g.global_position.y) < 1.0
		check(side_by_side == (screen.x > screen.y), "%s: side by side only on a wide screen" % screen)
		menu.queue_free()
	GameState.player_chosen = chosen


func test_break_covers_doors() -> void:
	var chosen: bool = GameState.player_chosen
	var menu: Control = _menu(Vector2(720, 1280))
	await _frames(1)
	menu.call("_show_break")
	var doors: Control = menu.get("doors_holder")
	var cover: Node = menu.get_child(doors.get_index() + 1)
	check(cover is ColorRect and (cover as ColorRect).mouse_filter == Control.MOUSE_FILTER_STOP, "the break cover lies over the doors")
	var googi: TextureRect = cover.find_child("Googi", true, false) as TextureRect
	check(googi != null and googi.texture != null and googi.texture.resource_path.ends_with("googi_sleepy.png"), "Googi sleeps on the break cover")
	menu.queue_free()
	GameState.player_chosen = chosen


func test_games_island() -> void:
	var island: Control = (load("res://scenes/games_island.tscn") as PackedScene).instantiate()
	_host.add_child(island)
	await _frames(1)
	var map: HomeMap = island.find_child("Map", true, false) as HomeMap
	check(map != null and map.area_ids().has("memory"), "the island shows the game families")
	check(map != null and not map.area_ids().has(HomeMap.TRAIL_SIGN), "no trail area on the island")
	check(island.find_child("HomeButton", true, false) is Button, "the island has a Home button")
	check(GameState.return_scene == "res://scenes/games_island.tscn", "games opened from here come back here")
	island.queue_free()
	var picker: String = FileAccess.get_file_as_string("res://scripts/family_picker.gd")
	check(picker.contains("res://scenes/games_island.tscn") and not picker.contains("main_menu.tscn"), "a family's Home goes back to the island")


func test_family_with_one_game_still_shows_list() -> void:
	var before: String = str(GameState.active_player().get("playerId", ""))
	var little: String = GameState.add_player("Little one", 4, "")
	GameState.set_active_player(little)
	var games: Array[Dictionary] = GameCatalog.family_games("sorting", GameState.age_group())
	check(games.size() == 1, "a 4-year-old has one Sorting game (got %d)" % games.size())
	GameState.picker_family = "sorting"
	var picker: Control = (load("res://scenes/family_picker.tscn") as PackedScene).instantiate() as Control
	_host.add_child(picker)
	await _frames(1)
	var box: VBoxContainer = picker.get("games_box")
	check(box != null and box.get_child_count() == 1, "the list shows its one game as a button")
	check(GameState.return_scene == "res://scenes/family_picker.tscn", "the picker stays open instead of starting the game")
	picker.queue_free()
	GameState.delete_player(little)
	if not before.is_empty():
		GameState.set_active_player(before)
