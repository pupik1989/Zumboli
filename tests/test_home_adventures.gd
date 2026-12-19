extends RefCounted
## The Adventures area on the island: on both islands, apart from the painted trail sign, and a tap
## on it chooses it. The trail sign is scenery: not an area, and a tap on it chooses nothing.

var failures: Array[String] = []
var _host: Node


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func setup(host: Node) -> void:
	_host = host


func _map(screen: Vector2) -> HomeMap:
	var map: HomeMap = HomeMap.new()
	_host.add_child(map)
	map.set_anchors_preset(Control.PRESET_TOP_LEFT)
	map.position = Vector2.ZERO
	map.size = screen
	return map


func test_area_in_both_layouts() -> void:
	for screen: Vector2 in [Vector2(720, 1280), Vector2(1600, 900)]:
		var map: HomeMap = _map(screen)
		check(map.area_ids().has("adventures"), "%s: adventures area shown" % screen)
		map.queue_free()


func test_area_apart_from_trail() -> void:
	for screen: Vector2 in [Vector2(720, 1280), Vector2(1600, 900)]:
		var map: HomeMap = _map(screen)
		var apart: float = map.area_center("adventures").distance_to(map.sign_center())
		check(apart > screen.x * 0.12, "%s: %.0f px from the trail start" % [screen, apart])
		map.queue_free()


func test_tap_chooses_adventures() -> void:
	var map: HomeMap = _map(Vector2(720, 1280))
	var got: Array[String] = []
	map.area_chosen.connect(func(id: String) -> void: got.append(id))
	var tap: InputEventMouseButton = InputEventMouseButton.new()
	tap.button_index = MOUSE_BUTTON_LEFT
	tap.pressed = true
	tap.position = map.area_center("adventures")
	map._gui_input(tap)
	var end: int = Time.get_ticks_msec() + 6000
	while got.is_empty() and Time.get_ticks_msec() < end:
		await _host.get_tree().process_frame
	check(got.size() == 1 and got[0] == "adventures", "the tap chose %s" % [got])
	map.queue_free()


func test_no_trail_area() -> void:
	for screen: Vector2 in [Vector2(720, 1280), Vector2(1600, 900)]:
		var map: HomeMap = _map(screen)
		check(not map.area_ids().has(HomeMap.TRAIL_SIGN), "%s: the trail sign is not an area" % screen)
		check(map.sign_center().x >= 0.0, "%s: the sign is still placed" % screen)
		map.queue_free()


func test_tap_on_sign_chooses_nothing() -> void:
	var map: HomeMap = _map(Vector2(720, 1280))
	var got: Array[String] = []
	map.area_chosen.connect(func(id: String) -> void: got.append(id))
	var tap: InputEventMouseButton = InputEventMouseButton.new()
	tap.button_index = MOUSE_BUTTON_LEFT
	tap.pressed = true
	tap.position = map.sign_center()
	map._gui_input(tap)
	var end: int = Time.get_ticks_msec() + 3000
	while got.is_empty() and Time.get_ticks_msec() < end:
		await _host.get_tree().process_frame
	check(got.is_empty(), "a tap on the trail sign chose %s" % [got])
	map.queue_free()


func test_child_picture_on_sign_board() -> void:
	for screen: Vector2 in [Vector2(720, 1280), Vector2(1600, 900)]:
		var map: HomeMap = _map(screen)
		var board: Vector2 = map.sign_board_center()
		check(Rect2(Vector2.ZERO, screen).has_point(board), "%s: the board is on screen (%s)" % [screen, board])
		check(board.distance_to(map.sign_center()) < screen.x * 0.05, "%s: the picture sits on the sign" % screen)
		check(map.area_at(board) == -1, "%s: tapping the picture opens nothing" % screen)
		map.queue_free()
