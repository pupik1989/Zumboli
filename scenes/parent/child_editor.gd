class_name ChildEditor
extends VBoxContainer
## Parent area: add or edit one child (name or nickname, age, age group, picture).
## The name and the age (4–8) are a must: Save stays off until both are there, with a short line
## saying what is missing. `first_time` (the first-setup screen): a welcome heading, the made-up
## name left blank, and no Back or Cancel (the child can't play before this is done).

## `age_group` is "" for "from the age", or an AgeGroups id the parent picked.
signal saved(display_name: String, age: int, avatar: String, age_group: String)
signal cancelled

const _PICTURE: float = 92.0
## A picture another child already has.
const _TAKEN_FADE: float = 0.35

var _name_edit: LineEdit
var _age: int = 0
var _avatar: String = ""
var _age_buttons: Array[Button] = []
var _group: String = ""
var _group_buttons: Array[Button] = []
var _group_note: Label
var _avatar_buttons: Array[Button] = []
var _player_id: String = ""
var _age_needed: Label
var _save_button: Button


## `player` is empty for a new child.
func setup(player: Dictionary, first_time: bool = false) -> void:
	_player_id = str(player.get("playerId", ""))
	_age = int(player.get("age", 0))
	_group = str(player.get("ageGroup", ""))
	_avatar = str(player.get("avatar", GameState.free_avatar()))
	add_theme_constant_override("separation", 18)

	if first_time:
		var named: bool = not GameState.is_default_name(str(player.get("displayName", "")))
		add_child(ParentUi.heading(Loc.t("How old is %s?") % str(player["displayName"]) if named and not player.is_empty()
			else Loc.t("Welcome! Who's going to play?")))
		add_child(ParentUi.label("Add your child's name and age to start. You can add more children later in the parent area.", 24, 0.8))
	else:
		# Back to the list of children (same as Cancel, which sits at the bottom of this long form).
		var back: Button = ParentUi.button("Back")
		back.text = ("→  " if Loc.is_rtl() else "←  ") + back.text
		back.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		back.pressed.connect(cancelled.emit)
		add_child(back)
		add_child(ParentUi.heading(Loc.t("Add a child") if player.is_empty() else Loc.t("Edit %s") % str(player["displayName"])))

	add_child(ParentUi.label("Name or nickname"))
	_name_edit = LineEdit.new()
	var old_name: String = str(player.get("displayName", ""))
	_name_edit.text = "" if first_time and GameState.is_default_name(old_name) else old_name
	_name_edit.text_changed.connect(func(_text: String) -> void: _refresh())
	_name_edit.placeholder_text = Loc.t("e.g. Sam")
	_name_edit.max_length = 20
	_name_edit.custom_minimum_size = Vector2(0, 80)
	_name_edit.add_theme_font_size_override("font_size", 34)
	add_child(_name_edit)
	add_child(ParentUi.label("A first name or nickname is enough. It never leaves this device.", 22, 0.6))

	add_child(ParentUi.label("Age"))
	var ages: HBoxContainer = HBoxContainer.new()
	ages.add_theme_constant_override("separation", 10)
	for age: int in [4, 5, 6, 7, 8]:
		var button: Button = ParentUi.toggle(str(age))
		button.custom_minimum_size = Vector2(88, 76)
		button.pressed.connect(_set_age.bind(age))
		button.set_meta("age", age)
		ages.add_child(button)
		_age_buttons.append(button)
	add_child(ages)
	_age_needed = ParentUi.label("", 24)
	_age_needed.add_theme_color_override("font_color", AppTheme.color("danger").lightened(0.25))
	add_child(_age_needed)
	add_child(ParentUi.label("Sets the age group: Little (4–5), Middle (6–7) or Big (8).", 22, 0.6))

	add_child(ParentUi.label("Age group"))
	var groups: HBoxContainer = HBoxContainer.new()
	groups.add_theme_constant_override("separation", 10)
	for group: String in ["", AgeGroups.LITTLE, AgeGroups.MIDDLE, AgeGroups.BIG]:
		var button: Button = ParentUi.toggle("From age" if group.is_empty() else str(AgeGroups.GROUPS[group]["name"]))
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(_set_group.bind(group))
		button.set_meta("group", group)
		groups.add_child(button)
		_group_buttons.append(button)
	add_child(groups)
	_group_note = ParentUi.label("", 22, 0.6)
	add_child(_group_note)

	add_child(ParentUi.label("Picture"))
	var grid: GridContainer = GridContainer.new()
	grid.columns = 6
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	var taken: Array[String] = []
	for other: Dictionary in GameState.players():
		if other["playerId"] != _player_id:
			taken.append(str(other["avatar"]))
	for code: String in GameState.AVATARS:
		var button: Button = Button.new()
		button.flat = true
		button.custom_minimum_size = Vector2(_PICTURE, _PICTURE)
		button.set_meta("avatar", code)
		var view: AvatarView = AvatarView.new()
		view.setup(code, _PICTURE - 4.0)
		view.position = Vector2(2, 2)
		if taken.has(code):
			button.set_meta("taken", true)
			button.tooltip_text = Loc.t("Already used by another child")
		button.add_child(view)
		button.pressed.connect(_set_avatar.bind(code))
		grid.add_child(button)
		_avatar_buttons.append(button)
	add_child(grid)

	var actions: HBoxContainer = HBoxContainer.new()
	actions.add_theme_constant_override("separation", 16)
	_save_button = ParentUi.button("Start" if first_time else "Save")
	_save_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_save_button.pressed.connect(_on_save)
	actions.add_child(_save_button)
	if not first_time:
		var cancel_button: Button = ParentUi.button("Cancel")
		cancel_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cancel_button.pressed.connect(cancelled.emit)
		actions.add_child(cancel_button)
	add_child(actions)
	_refresh()


func _set_age(age: int) -> void:
	_age = age
	_refresh()


func _set_group(group: String) -> void:
	_group = group
	_refresh()


func _set_avatar(code: String) -> void:
	_avatar = code
	_refresh()


func _refresh() -> void:
	for button: Button in _age_buttons:
		button.set_pressed_no_signal(int(button.get_meta("age")) == _age)
	for button: Button in _group_buttons:
		button.set_pressed_no_signal(str(button.get_meta("group")) == _group)
	_age_needed.text = _missing_text()
	_age_needed.visible = not _age_needed.text.is_empty()
	_save_button.disabled = not can_save()
	var group: String = _group if not _group.is_empty() else AgeGroups.for_age(_age)
	_group_note.text = Loc.t("Plays as %s. The group sets the pace, how long a game is, and the comfortable range of levels; the games then fit themselves to the child. Pick a group yourself if the one for the age feels too easy or too hard.") % AgeGroups.label(group)
	for button: Button in _avatar_buttons:
		var view: AvatarView = button.get_child(0) as AvatarView
		view.ticked = str(button.get_meta("avatar")) == _avatar
		view.modulate.a = _TAKEN_FADE if button.has_meta("taken") and not view.ticked else 1.0


## True once an age (4–8) is picked: needed to save.
func has_age() -> bool:
	return _age >= 4 and _age <= 8


func has_name() -> bool:
	return not _name_edit.text.strip_edges().is_empty()


## Both the name and the age are there.
func can_save() -> bool:
	return has_age() and has_name()


## The line under the ages: what is still missing ("" when nothing is).
func _missing_text() -> String:
	if not has_name() and not has_age():
		return Loc.t("Add the child's name and age to save.")
	if not has_name():
		return Loc.t("Add the child's name to save.")
	if not has_age():
		return Loc.t("Pick the child's age to save.")
	return ""


func _on_save() -> void:
	if not can_save():
		return
	saved.emit(_name_edit.text, _age, _avatar, _group)
