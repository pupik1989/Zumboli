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
