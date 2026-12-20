extends RefCounted
## Googi and friends outside the games: each skill area's buddy stands by its name on the Games
## island, and the buddy of the current stop's game waves beside the child on the Adventure path.

var failures: Array[String] = []
var _host: Node


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func setup(host: Node) -> void:
	_host = host


func test_island_buddies_stand_by_their_areas() -> void:
	for screen: Vector2 in [Vector2(720, 1280), Vector2(1280, 720)]:
		var island: Control = (load("res://scenes/games_island.tscn") as PackedScene).instantiate()
		_host.add_child(island)
		island.set_anchors_preset(Control.PRESET_TOP_LEFT)
		island.size = screen
		for i: int in 4:
			await _host.get_tree().process_frame
		var map: HomeMap = island.find_child("Map", true, false) as HomeMap
		var spots: Array[Vector2] = []
		for id: String in map.area_ids():
			var at: Vector2 = map.buddy_center(id)
			if not HintGuide.BUDDIES.has(id):
				check(at.x < 0.0, "%s: %s has no buddy" % [screen, id])
				continue
			check(Rect2(Vector2.ZERO, map.size).has_point(at), "%s: %s buddy on screen (%s)" % [screen, id, at])
			for other: Vector2 in spots:
				check(at.distance_to(other) > 60.0, "%s: %s buddy apart from the others" % [screen, id])
			spots.append(at)
		check(spots.size() == HintGuide.BUDDIES.size(), "%s: every skill area has its buddy (%d)" % [screen, spots.size()])
		island.queue_free()
		await _host.get_tree().process_frame


func test_path_buddy_waves_by_the_current_stop() -> void:
	var id: String = str(GameState.active_player()["playerId"])
	var saved: Dictionary = GameState.snapshot(id)
	var map: PathMap = (load("res://scenes/path/path_map.tscn") as PackedScene).instantiate() as PathMap
	map.sound_enabled = false
	_host.add_child(map)
	map.size = Vector2(720, 1280)
	for i: int in 4:
		await _host.get_tree().process_frame
	var buddy: TextureRect = map.buddy()
	check(buddy != null, "a buddy waits by the current stop")
	if buddy != null:
		var expected: String = HintGuide.BUDDIES.get(GameCatalog.family_of(map._game_id()), "googi")
		check(buddy.texture.resource_path.ends_with("%s_cheering.png" % expected), "it is the stop's game's buddy (%s)" % expected)
		check(buddy.mouse_filter == Control.MOUSE_FILTER_IGNORE, "the buddy never blocks the stop")
		var stop: Vector2 = map.path_view.layout().trail_point(map.path_view.current_step(), 0.0)
		check(buddy.get_rect().get_center().distance_to(stop) < 260.0, "the buddy stands beside the stop")
	var skip: Button = map.go_holder.find_child("Skip", true, false) as Button
	if skip != null:
		skip.pressed.emit()
		await _host.get_tree().create_timer(0.8).timeout
		check(map.buddy() == null, "the buddy hides while the child walks on")
		await _host.get_tree().create_timer(3.0).timeout
		check(map.buddy() != null, "the next stop's buddy is there after the walk")
	map.queue_free()
	GameState.restore(id, saved)
	GameState.save_data()
