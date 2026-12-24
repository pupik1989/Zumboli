extends RefCounted
## The hold-to-open parent gate: while it is held, a big ring shows where the finger doesn't cover it.

var failures: Array[String] = []
var _host: Node


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func setup(host: Node) -> void:
	_host = host


func _press(button: HoldButton, down: bool) -> void:
	var event: InputEventMouseButton = InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = down
	button._gui_input(event)


func test_bubble_shows_only_while_held() -> void:
	var button: HoldButton = HoldButton.new()
	button.hold_seconds = 1.0
	_host.add_child(button)
	button.set_process(false)
	var opened: Array[bool] = []
	button.held.connect(func() -> void: opened.append(true))
	var bubble: HoldBubble = button._bubble
	check(not bubble.visible, "hidden at first")
	_press(button, true)
	button._process(0.5)
	check(bubble.visible and is_equal_approx(bubble.progress, 0.5), "held: half full")
	_press(button, false)
	check(not bubble.visible and button.progress() == 0.0, "let go early: gone and reset")
	_press(button, true)
	check(bubble.progress == 0.0, "starts empty again")
	button._process(0.5)
	button._process(0.6)
	check(opened.size() == 1 and not bubble.visible, "opens once, and the bubble goes")
	button.queue_free()


func test_bubble_is_clear_of_the_button_and_on_screen() -> void:
	var screens: Array[Vector2] = [Vector2(720, 1280), Vector2(960, 1280), Vector2(1700, 1280)]
	for screen: Vector2 in screens:
		var buttons: Array[Rect2] = [
			Rect2(screen.x - 210, 44, 190, 72), Rect2(20, 44, 190, 72),
			Rect2(screen.x / 2.0 - 170, screen.y - 120, 340, 88)]
		for rect: Rect2 in buttons:
			var bubble: Rect2 = Rect2(HoldBubble.place(rect, screen), Vector2.ONE * HoldBubble.SIZE)
			check(not bubble.intersects(rect), "clear of the button: %s on %s" % [rect, screen])
			check(Rect2(Vector2.ZERO, screen).encloses(bubble), "on the screen: %s on %s" % [rect, screen])
			check(bubble.get_center().y <= rect.get_center().y + HoldBubble.SIZE / 2.0, "not under the hand")
