extends RefCounted
## Looking ahead on the Adventure path: dragging with the mouse moves the map (and glides on a
## little), a drag never starts a game, a tap on the current stop still does, and the road is
## drawn well past the current stop.

var failures: Array[String] = []
var _host: Node


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func setup(host: Node) -> void:
	_host = host


func _frames(count: int) -> void:
	for i: int in count:
		await _host.get_tree().process_frame


func _map() -> ScrollContainer:
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size = Vector2(720, 1280)
	var view: PathView = PathView.new()
	view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(view)
	_host.add_child(scroll)
	var path: Dictionary = AdventurePath.empty(1234)
	path["step"] = 2
	view.setup(AdventurePath.view(path, ""))
	return scroll


func _press(view: PathView, at: Vector2, down: bool) -> void:
	var button: InputEventMouseButton = InputEventMouseButton.new()
	button.button_index = MOUSE_BUTTON_LEFT
	button.pressed = down
	button.position = at
	view._gui_input(button)


func _move(view: PathView, at: Vector2, by: Vector2) -> void:
	var motion: InputEventMouseMotion = InputEventMouseMotion.new()
	motion.button_mask = MOUSE_BUTTON_MASK_LEFT
	motion.position = at
	motion.relative = by
	motion.velocity = by * 30.0
	view._gui_input(motion)


func test_mouse_drag_moves_the_map() -> void:
	if DisplayServer.is_touchscreen_available():
		return
	var scroll: ScrollContainer = _map()
	var view: PathView = scroll.get_child(0) as PathView
	await _frames(3)
	scroll.scroll_vertical = 2000
	await _frames(1)
	var started: int = scroll.scroll_vertical
	var taps: Array[int] = [0]
	view.current_stop_pressed.connect(func() -> void: taps[0] += 1)
	var at: Vector2 = view.layout().stop_point(2)
	_press(view, at, true)
	_move(view, at + Vector2(0, 40), Vector2(0, 40))
	_move(view, at + Vector2(0, 240), Vector2(0, 200))
	check(scroll.scroll_vertical < started - 200, "dragging down shows the road above (got %d from %d)" % [scroll.scroll_vertical, started])
	_press(view, at + Vector2(0, 240), false)
	check(taps[0] == 0, "a drag that starts on the stop does not start its game")
	var after_drag: int = scroll.scroll_vertical
	await _frames(5)
	check(scroll.scroll_vertical < after_drag, "the map glides on a little after letting go")
	scroll.queue_free()


func test_tap_on_stop_still_starts_game() -> void:
	var scroll: ScrollContainer = _map()
	var view: PathView = scroll.get_child(0) as PathView
	await _frames(3)
	var taps: Array[int] = [0]
	view.current_stop_pressed.connect(func() -> void: taps[0] += 1)
	_press(view, view.layout().stop_point(2), true)
	_move(view, view.layout().stop_point(2) + Vector2(3, 2), Vector2(3, 2))
	_press(view, view.layout().stop_point(2) + Vector2(3, 2), false)
	check(taps[0] == 1, "a tap (a tiny wobble is fine) starts the game")
	scroll.queue_free()


func test_road_ahead_is_drawn() -> void:
	var scroll: ScrollContainer = _map()
	var view: PathView = scroll.get_child(0) as PathView
	check(view.layout().stop_point(17).y > 0.0, "15 stops past the current one are on the map")
	scroll.queue_free()
