extends RefCounted
## The child form: the name and age are a must. There is no "not set" age, Save stays off (with a
## line saying what is missing) until both are there, and a child saved before without an age must
## get one. First launch: a child without an age is set up on the first-setup screen first.

var failures: Array[String] = []
var _host: Node


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func setup(host: Node) -> void:
	_host = host


func _editor(player: Dictionary) -> ChildEditor:
	var editor: ChildEditor = ChildEditor.new()
	_host.add_child(editor)
	editor.setup(player)
	return editor


func test_new_child_needs_an_age() -> void:
	var editor: ChildEditor = _editor({})
	var saves: Array[int] = []
	editor.saved.connect(func(_name: String, age: int, _avatar: String, _group: String) -> void: saves.append(age))
	check(not editor.has_age(), "a new child starts without an age")
	check(editor._save_button.disabled, "Save is off without an age")
	check(editor._age_needed.visible, "the form says the age is needed")
	for button: Button in editor._age_buttons:
		check(int(button.get_meta("age")) >= 4, "no 'not set' age choice")
	editor._on_save()
	check(saves.is_empty(), "nothing is saved without an age")
	editor._set_age(6)
	check(editor._save_button.disabled, "still off without a name")
	editor._name_edit.text = "  "
	editor._refresh()
	check(editor._save_button.disabled, "a blank name doesn't count")
	editor._name_edit.text = "Noa"
	editor._refresh()
	check(not editor._save_button.disabled and not editor._age_needed.visible, "Save comes on once an age is picked")
	editor._on_save()
	check(saves == [6], "saved with the picked age: %s" % [saves])
	editor.queue_free()


func test_old_child_without_age_must_pick_one() -> void:
	var editor: ChildEditor = _editor({"playerId": "p-old", "displayName": "Old", "age": 0, "avatar": "", "ageGroup": ""})
	check(editor._save_button.disabled, "a child saved without an age can't be saved again until one is picked")
	editor.queue_free()


func test_child_with_age_saves_straight_away() -> void:
	var editor: ChildEditor = _editor({"playerId": "p-7", "displayName": "Seven", "age": 7, "avatar": "", "ageGroup": ""})
	check(not editor._save_button.disabled, "a child with an age can be saved")
	editor.queue_free()


func test_first_time_form() -> void:
	var editor: ChildEditor = ChildEditor.new()
	_host.add_child(editor)
	editor.setup({"playerId": "p-new", "displayName": Loc.t("Child %d") % 1, "age": 0, "avatar": "", "ageGroup": ""}, true)
	check(editor._name_edit.text.is_empty(), "the made-up name is left blank for the parent")
	check(editor._save_button.text == Loc.t("Start"), "the button says Start")
	var buttons: Array[String] = []
	for node: Node in editor.find_children("*", "Button", true, false):
		buttons.append((node as Button).text)
	check(not buttons.has(Loc.t("Cancel")) and not buttons.any(func(t: String) -> bool: return t.ends_with(Loc.t("Back"))),
		"no way to skip it: %s" % [buttons])
	editor.queue_free()


func test_child_needing_setup() -> void:
	var id: String = GameState.add_player("Ageless", 0, GameState.free_avatar(), "")
	check(not GameState.child_needing_setup().is_empty(), "a child without an age needs setting up")
	check(GameState.is_default_name(Loc.t("Child %d") % 3) and not GameState.is_default_name("Noa"), "made-up names are told apart")
	check(GameState.is_default_name("Child 2") and GameState.is_default_name("ילד 2"), "in either language")
	var scene: Node = (load("res://scenes/first_setup.tscn") as PackedScene).instantiate()
	_host.add_child(scene)
	check(scene.find_children("*", "ChildEditor", true, false).size() == 1, "the first-setup screen shows the child form")
	scene.queue_free()
	GameState.update_player(id, "Ageless", 5, "", "")
	var still: Dictionary = GameState.child_needing_setup()
	check(still.is_empty() or str(still["playerId"]) != id, "once the age is saved, that child is set up")
	GameState.delete_player(id)


func _picture(editor: ChildEditor, code: String) -> AvatarView:
	for button: Button in editor._avatar_buttons:
		if str(button.get_meta("avatar")) == code:
			return button.get_child(0) as AvatarView
	return null


func test_the_picked_picture_is_clearly_marked() -> void:
	var taken: String = GameState.free_avatar()
	var id: String = GameState.add_player("Taker", 6, taken, "")
	var editor: ChildEditor = _editor({})
	var free: String = editor._avatar
	check(_picture(editor, taken).modulate.a < 0.5, "a picture another child has is faded")
	for code: String in [free, taken]:
		editor._set_avatar(code)
		var marked: Array[String] = []
		for button: Button in editor._avatar_buttons:
			if (button.get_child(0) as AvatarView).get("ticked") == true:
				marked.append(str(button.get_meta("avatar")))
		check(marked == [code], "only the picked picture has the tick: %s" % [marked])
		check(_picture(editor, code).modulate.a == 1.0, "the picked picture is never faded")
	editor._set_avatar(free)
	check(_picture(editor, taken).modulate.a < 0.5, "it fades again when another is picked")
	editor.queue_free()
	GameState.delete_player(id)
