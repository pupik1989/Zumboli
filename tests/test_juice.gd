extends RefCounted
## The micro animations (Juice): breathing starts after its delay, stops when pressed or hidden and
## leaves the control at its normal size; praise and sway end where they started; the "You did it!"
## panel springs in and ends fully shown, with Play again breathing.

var failures: Array[String] = []
var _host: Node


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func setup(host: Node) -> void:
	_host = host


func _seconds(seconds: float) -> void:
	await _host.get_tree().create_timer(seconds).timeout


func _button() -> Button:
	var button: Button = Button.new()
	button.custom_minimum_size = Vector2(200, 80)
	_host.add_child(button)
	return button


func test_breathe_waits_then_moves() -> void:
	var button: Button = _button()
	Juice.breathe(button, 0.3)
	await _seconds(0.15)
	check(button.scale == Vector2.ONE, "still before its delay")
	await _seconds(0.6)
	check(button.scale.x > 1.0 and button.scale.x <= 1.041, "breathes gently after the delay: %s" % button.scale)
	button.queue_free()


func test_breathe_stops_when_pressed() -> void:
	var button: Button = _button()
	Juice.breathe(button)
	await _seconds(0.5)
	button.button_down.emit()
	check(not button.has_meta("juice_breathe"), "pressing stops the breathing")
	await _seconds(0.5)
	check(button.scale == Vector2.ONE, "back to normal size after the press: %s" % button.scale)
	button.queue_free()


func test_breathe_stops_when_hidden() -> void:
	var button: Button = _button()
	Juice.breathe(button)
	await _seconds(0.4)
	button.hide()
	check(not button.has_meta("juice_breathe"), "hiding stops the breathing")
	check(button.scale == Vector2.ONE, "normal size once hidden")
	# Shown again (Play again on the next session): it can breathe again.
	button.show()
	Juice.breathe(button)
	check(button.has_meta("juice_breathe"), "breathes again when asked after being shown")
	button.queue_free()


func test_praise_and_sway_settle() -> void:
	var label: Label = Label.new()
	label.text = "Yes!"
	_host.add_child(label)
	Juice.praise(label)
	await _seconds(0.1)
	Juice.sway(label)  # the next feedback cuts the last one short
	await _seconds(0.8)
	check(label.scale == Vector2.ONE, "scale settles: %s" % label.scale)
	check(is_zero_approx(label.rotation), "rotation settles: %s" % label.rotation)
	label.queue_free()


func test_summary_springs_in() -> void:
	var summary: Control = Control.new()
	var shade: ColorRect = ColorRect.new()
	summary.add_child(shade)
	var center: CenterContainer = CenterContainer.new()
	summary.add_child(center)
	var panel: PanelContainer = PanelContainer.new()
	center.add_child(panel)
	var box: VBoxContainer = VBoxContainer.new()
	panel.add_child(box)
	var label: Label = Label.new()
	box.add_child(label)
	var again: Button = Button.new()
	box.add_child(again)
	var home: Button = Button.new()
	box.add_child(home)
	_host.add_child(summary)
	Juice.summary_in(summary, label, again, home)
	check(panel.modulate.a < 0.1, "the panel starts see-through")
	await _seconds(1.2)
	check(is_equal_approx(panel.modulate.a, 1.0) and panel.scale == Vector2.ONE, "the panel ends fully shown")
	check(is_equal_approx(shade.modulate.a, 1.0), "the shade ends fully shown")
	check(is_equal_approx(home.modulate.a, 1.0) and home.scale == Vector2.ONE, "the buttons end fully shown")
	check(again.has_meta("juice_breathe"), "Play again breathes")
	summary.queue_free()


func test_change_scene_ignores_node_outside_tree() -> void:
	var loose: Node = Node.new()
	Juice.change_scene(loose, "res://scenes/main_menu.tscn")
	check(_host.get_tree().root.get_child_count() > 0 and _host.is_inside_tree(), "nothing happens")
	loose.free()


func test_star_pop_shows_then_frees() -> void:
	var game: Control = Control.new()
	game.size = Vector2(1000, 800)
	_host.add_child(game)
	Juice.star_pop(game)
	check(game.get_child_count() == 1, "a star is added for a right answer")
	var star: TextureRect = game.get_child(0) as TextureRect
	check(star != null and star.texture != null, "the star has its picture")
	check(star != null and star.mouse_filter == Control.MOUSE_FILTER_IGNORE, "the star never blocks taps")
	await _host.get_tree().process_frame
	# Its layout box (unscaled: the pop itself scales and turns it around its centre).
	var off: float = (star.position + star.size / 2.0).distance_to(game.size / 2.0) if star != null else -1.0
	check(off >= 0.0 and off < 2.0, "the star pops in the middle (off by %s)" % off)
	await _seconds(1.4)
	check(not is_instance_valid(star), "the star is gone after its pop")
	game.queue_free()


## Lets a page change replace a stand-in, not the test runner. Give what it returns to _end_change().
func _start_change() -> Node:
	var tree: SceneTree = _host.get_tree()
	var runner: Node = tree.current_scene
	var stand_in: Control = Control.new()
	tree.root.add_child(stand_in)
	tree.current_scene = stand_in
	return runner


func _end_change(runner: Node) -> void:
	var tree: SceneTree = _host.get_tree()
	var opened: Node = tree.current_scene
	tree.current_scene = runner
	if opened != null and opened != runner:
		opened.queue_free()
	await tree.process_frame


func _covers() -> Array[CanvasLayer]:
	var found: Array[CanvasLayer] = []
	for child: Node in _host.get_tree().root.get_children():
		if child is CanvasLayer and (child as CanvasLayer).layer == 100 and not child.is_queued_for_deletion():
			found.append(child)
	return found


## Every frame until the cover is gone: the most stars on it at once, and whether one showed.
func _watch_change(limit: float) -> Dictionary:
	var most: int = 0
	var shown: bool = false
	var from: int = Time.get_ticks_msec()
	while (not _covers().is_empty() or Juice._changing) and Time.get_ticks_msec() - from < limit * 1000.0:
		var stars: int = 0
		for cover: CanvasLayer in _covers():
			for star: Node in cover.find_children("*", "Control", true, false):
				if star is LoadingStar:
					stars += 1
					shown = shown or (star as LoadingStar).is_shown()
		most = maxi(most, stars)
		await _host.get_tree().process_frame
	return {"most": most, "shown": shown, "gone": _covers().is_empty() and not Juice._changing}


func _opened() -> String:
	var scene: Node = _host.get_tree().current_scene
	return scene.scene_file_path if scene != null else ""


func test_change_scene_opens_and_uncovers() -> void:
	var runner: Node = _start_change()
	Juice.change_scene(_host.get_tree().current_scene, "res://scenes/path/sticker_book.tscn")
	var seen: Dictionary = await _watch_change(3.0)
	check(_opened() == "res://scenes/path/sticker_book.tscn", "the page opens: %s" % _opened())
	check(seen["gone"], "the cover goes away")
	await _end_change(runner)


func test_slow_change_shows_the_star() -> void:
	var usual: float = LoadingStar.show_after
	LoadingStar.show_after = 0.0
	_forget_pictures("res://scenes/path/path_map.tscn")
	var runner: Node = _start_change()
	Juice.change_scene(_host.get_tree().current_scene, "res://scenes/path/path_map.tscn")
	var seen: Dictionary = await _watch_change(4.0)
	LoadingStar.show_after = usual
	check(seen["shown"], "the star shows while the page loads")
	check(seen["gone"], "and goes away with the cover")
	await _end_change(runner)


## The same in a browser, which has no threads: the star moves while the pictures load bit by bit.
func test_slow_change_without_threads() -> void:
	var usual: float = LoadingStar.show_after
	LoadingStar.show_after = 0.0
	Art.threads = false
	_forget_pictures("res://scenes/path/path_map.tscn")
	var runner: Node = _start_change()
	Juice.change_scene(_host.get_tree().current_scene, "res://scenes/path/path_map.tscn")
	var seen: Dictionary = await _watch_change(5.0)
	LoadingStar.show_after = usual
	Art.threads = OS.has_feature("threads")
	check(_opened() == "res://scenes/path/path_map.tscn", "the page opens: %s" % _opened())
	check(seen["shown"], "the star shows while the page loads")
	check(seen["gone"], "and goes away with the cover")
	await _end_change(runner)


func test_change_during_change() -> void:
	var usual: float = LoadingStar.show_after
	LoadingStar.show_after = 0.0
	var runner: Node = _start_change()
	Juice.change_scene(_host.get_tree().current_scene, "res://scenes/path/sticker_book.tscn")
	Juice.change_scene(_host.get_tree().current_scene, "res://scenes/games_island.tscn")
	var seen: Dictionary = await _watch_change(5.0)
	LoadingStar.show_after = usual
	check(_opened() == "res://scenes/games_island.tscn", "the last page asked for opens: %s" % _opened())
	check(seen["most"] == 1, "one star for the whole change: %d" % seen["most"])
	check(seen["gone"], "the cover goes away")
	await _end_change(runner)


func test_missing_page_uncovers() -> void:
	var runner: Node = _start_change()
	Juice.change_scene(_host.get_tree().current_scene, "res://none.tscn")
	var seen: Dictionary = await _watch_change(3.0)
	check(seen["gone"], "the cover goes away when a page is missing")
	Juice.change_scene(_host.get_tree().current_scene, "res://scenes/path/sticker_book.tscn")
	seen = await _watch_change(3.0)
	check(_opened() == "res://scenes/path/sticker_book.tscn" and seen["gone"], "and the next change works: %s" % _opened())
	await _end_change(runner)


func test_quick_second_change_keeps_ahead() -> void:
	Art._ahead["res://assets/art/none.png"] = PlaceholderTexture2D.new()
	Juice._changing = true
	Juice._tidy_pictures()
	check(not Art._ahead.is_empty(), "an earlier change's clean-up leaves the next page's pictures alone")
	Juice._changing = false
	Juice._tidy_pictures()
	check(Art._ahead.is_empty(), "the last one cleans up")


func _forget_pictures(page: String) -> void:
	for path: String in ScreenPictures.for_screen(page):
		Art._cache.erase(path)


## A game must not start playing behind the star: its minimum time runs before the page opens.
func test_page_is_not_held_behind_the_star() -> void:
	var usual: float = LoadingStar.show_after
	LoadingStar.show_after = 0.0
	_forget_pictures("res://scenes/path/path_map.tscn")
	var runner: Node = _start_change()
	Juice.change_scene(_host.get_tree().current_scene, "res://scenes/path/path_map.tscn")
	var from: int = Time.get_ticks_msec()
	var shown: bool = false
	while _opened().is_empty() and Time.get_ticks_msec() - from < 3000:
		for star: Node in _covers()[0].find_children("*", "Control", true, false):
			shown = shown or (star is LoadingStar and (star as LoadingStar).is_shown())
		await _host.get_tree().process_frame
	check(shown, "the star shows first")
	from = Time.get_ticks_msec()
	while Juice._changing and Time.get_ticks_msec() - from < 3000:
		await _host.get_tree().process_frame
	LoadingStar.show_after = usual
	check(Time.get_ticks_msec() - from < 300, "uncovered as soon as it is open: %d ms" % (Time.get_ticks_msec() - from))
	await _watch_change(3.0)
	await _end_change(runner)
