extends RefCounted
## The parent area's Settings tab builds (every row's setter is a real AppSettings function), and
## a choice there is kept in GameState.settings.

var failures: Array[String] = []
var _host: Node


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func setup(host: Node) -> void:
	_host = host


func test_settings_tab_builds_and_keeps_a_choice() -> void:
	var limit_before: int = GameState.settings.play_limit_minutes()
	var area: Node = (load("res://scenes/parent/parent_area.tscn") as PackedScene).instantiate()
	_host.add_child(area)
	await _host.get_tree().process_frame
	area.call("show_tab", 3)
	await _host.get_tree().process_frame
	var limit_button: Button = null
	var want: String = Loc.t("%d min") % 20
	for node: Node in area.find_children("*", "Button", true, false):
		if (node as Button).text == want:
			limit_button = node as Button
	check(limit_button != null, "the play-time row shows a 20 minutes choice")
	if limit_button != null:
		limit_button.pressed.emit()
		check(GameState.settings.play_limit_minutes() == 20, "choosing it keeps 20 minutes")
	GameState.settings.set_play_limit_minutes(limit_before)
	area.queue_free()
	await _host.get_tree().process_frame
