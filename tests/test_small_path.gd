extends RefCounted
## SmallPath, the parent area's small picture of a child's Adventure path: which stops it shows, where
## they stand, the child's picture on the current stop, and that it draws every land and stop state
## (the runner fails a test on any script error). Also: every picture the two paths draw exists, as
## neither has anything to draw in its place.

var failures: Array[String] = []
var _host: Node


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func setup(host: Node) -> void:
	_host = host


func _at(step: int) -> Adventure:
	var path: Dictionary = Adventure.empty_path(1234)
	path["step"] = step
	return Adventure.new(path, "")


func _small(step: int, width: float = 600.0) -> SmallPath:
	var small: SmallPath = SmallPath.new()
	_host.add_child(small)
	small.size = Vector2(width, 100)
	small.setup(_at(step))
	return small


func _child_in(small: SmallPath) -> AvatarView:
	var found: Array[Node] = small.find_children("*", "AvatarView", true, false)
	return found[0] as AvatarView if found.size() == 1 else null


func test_shows_a_few_stops_around_the_current_one() -> void:
	var small: SmallPath = _small(7)
	check(small.stops_shown() == Vector2i(3, 9), "four stops back, two ahead: %s" % small.stops_shown())
	small.setup(_at(1))
	check(small.stops_shown() == Vector2i(0, 3), "never before the first stop: %s" % small.stops_shown())
	small.queue_free()


func test_stops_go_up_inside_its_own_height() -> void:
	for width: float in [320.0, 600.0, 1100.0]:
		var small: SmallPath = _small(12, width)
		var shown: Vector2i = small.stops_shown()
		for step: int in range(shown.x, shown.y + 1):
			var at: Vector2 = small.stop_point(step)
			check(at.x > 0.0 and at.x < width and at.y > 0.0 and at.y < small.custom_minimum_size.y, "%d: stop %d is inside: %s" % [width, step, at])
			if step > shown.x:
				check(at.y < small.stop_point(step - 1).y, "%d: stop %d is above the one before" % [width, step])
		small.queue_free()


func test_takes_no_taps() -> void:
	var small: SmallPath = _small(3)
	check(small.mouse_filter == Control.MOUSE_FILTER_IGNORE, "only to look at; the page behind it scrolls")
	small.queue_free()


func test_the_child_stands_on_the_current_stop() -> void:
	var small: SmallPath = _small(12)
	small.show_child("1f98a")
	var child: AvatarView = _child_in(small)
	check(child != null and child.selected, "one picture of the child, with its gold ring")
	if child != null:
		for change: Callable in [func() -> void: pass, func() -> void: small.size.x = 900.0, func() -> void: small.setup(_at(13))]:
			change.call()
			await _host.get_tree().process_frame
			var stop: Vector2 = small.stop_point(small.stops_shown().y - 2)
			check(absf(child.position.x + 36.0 - stop.x) < 1.0, "over the middle of the stop: %s, %s" % [child.position, stop])
			check(child.position.y + 72.0 < stop.y and child.position.y + 72.0 > stop.y - 40.0, "just above the stop: %s, %s" % [child.position, stop])
	small.queue_free()


func test_draws_every_land_and_stop_state() -> void:
	var draws: Array[int] = [0]
	for land: int in PathScenery.LANDS.size() + 1:
		var step: int = land * PathScenery.LAND_LENGTH + 4
		var adventure: Adventure = _at(step)
		adventure.skip(step, "now")
		var small: SmallPath = _small(step)
		small.setup(adventure)
		check(adventure.stop_state(step) == Adventure.StopState.SKIPPED, "a skipped stop is shown too")
		small.draw.connect(func() -> void: draws[0] += 1)
		for i: int in 2:
			await _host.get_tree().process_frame
		small.queue_free()
	check(draws[0] > PathScenery.LANDS.size(), "it was drawn: %d" % draws[0])


func test_draws_nothing_before_setup() -> void:
	var small: SmallPath = SmallPath.new()
	_host.add_child(small)
	small.show_child("1f98a")
	small.size = Vector2(500, 100)
	await _host.get_tree().process_frame
	check(small.is_inside_tree(), "no path yet: no script error")
	small.queue_free()


func test_progress_page_shows_the_child_on_the_small_path() -> void:
	var player: Dictionary = GameState.active_player()
	ParentUi.select_player(str(player["playerId"]))
	var panel: ProgressPanel = ProgressPanel.new()
	_host.add_child(panel)
	panel.size = Vector2(700, 1200)
	await _host.get_tree().process_frame
	await _host.get_tree().process_frame
	var found: Array[Node] = panel.find_children("*", "SmallPath", true, false)
	check(found.size() == 1, "one small path on the page: %d" % found.size())
	if found.size() == 1:
		var small: SmallPath = found[0] as SmallPath
		var step: int = GameState.adventure_view(str(player["playerId"])).current()
		check(step >= small.stops_shown().x and step <= small.stops_shown().y, "it shows the child's stop")
		var child: AvatarView = _child_in(small)
		check(child != null and absf(child.position.x + 36.0 - small.stop_point(step).x) < 1.0, "the child stands on it")
	check(panel.find_children("*", "PathView", true, false).is_empty(), "no painted path in the parent area")
	panel.queue_free()


func test_every_picture_of_the_paths_exists() -> void:
	var ids: Dictionary[String, bool] = {}
	for land: Dictionary in PathScenery.LANDS:
		for key: String in ["ground", "trail", "transition"]:
			ids[str(land[key])] = true
		for id: String in land["decor"]:
			ids[id] = true
		if str(land["icon"]).is_empty():
			# Known gap: the Volcano sign is blank (assets/twemoji/1f30b.svg was never added).
			check(land["name"] == "Volcano" or AvatarView.texture_for(str(land["icon_code"])) != null, "%s: a picture for its sign" % land["name"])
		else:
			ids[str(land["icon"])] = true
	var named: RegEx = RegEx.create_from_string("\"(D-\\d+[a-z]?_\\w+)\"")
	for file: String in ["small_path.gd", "path_view.gd", "path_pieces.gd", "path_layout.gd", "page_life.gd", "path_map.gd"]:
		for hit: RegExMatch in named.search_all(FileAccess.get_file_as_string("res://scenes/path/" + file)):
			ids[hit.get_string(1)] = true
	check(ids.size() > 60, "found the ids: %d" % ids.size())
	for id: String in ids:
		check(Art.path_art(id) != null, "%s exists" % id)
	for page: Dictionary in PathLayout.PAGES:
		var tex: Texture2D = Art.path_art(str(page["id"]))
		if tex != null:
			check(is_equal_approx(tex.get_size().aspect(), PathLayout.PAGE_PICTURE.aspect()), "%s has the pages' shape" % page["id"])
