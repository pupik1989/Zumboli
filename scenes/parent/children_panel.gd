class_name ChildrenPanel
extends VBoxContainer
## Parent area, "Children": add, edit, start over (reset) and delete children; start everyone over;
## delete everything. Resetting and deleting always ask for confirmation first, in place (no pop-up
## windows).

## The add / edit form was saved or left (the panel shows the list again).
signal editor_closed

const _RESET: String = "reset:"

## What is being confirmed ("" = nothing): a child's id (delete), "*" (delete all data),
## "reset:" + a child's id (start that child over) or "reset:*" (start everyone over).
var _confirm: String = ""


func _ready() -> void:
	add_theme_constant_override("separation", 20)
	_build()


func _build() -> void:
	ParentUi.clear(self)
	for player: Dictionary in GameState.players():
		_add_row(player)
	var add_button: Button = ParentUi.button("+ Add a child")
	add_button.pressed.connect(_open_editor.bind({}))
	add_child(add_button)

	var spacer: Control = Control.new()
	spacer.custom_minimum_size = Vector2(0, 40)
	add_child(spacer)
	if not GameState.players().is_empty():
		var reset: VBoxContainer = ParentUi.card(self)
		reset.add_child(ParentUi.heading("Reset all progress"))
		if _confirm == _RESET + "*":
			reset.add_child(ParentUi.label("Every child starts over: levels, results and the Adventure path are cleared. The children stay. This can't be undone."))
			reset.add_child(_confirm_row(_reset_everyone, "Reset"))
		else:
			reset.add_child(ParentUi.label("Every child starts over. The children stay.", ParentUi.TEXT_SIZE, 0.7))
			var reset_all: Button = ParentUi.button("Reset all progress", true)
			reset_all.pressed.connect(_ask.bind(_RESET + "*"))
			reset.add_child(reset_all)
	var danger: VBoxContainer = ParentUi.card(self)
	danger.add_child(ParentUi.heading("Delete all data"))
	if _confirm == "*":
		danger.add_child(ParentUi.label("This removes every child and all of their results from this device. It can't be undone."))
		danger.add_child(_confirm_row(_delete_everything))
	else:
		danger.add_child(ParentUi.label("Removes every child and all results from this device.", ParentUi.TEXT_SIZE, 0.7))
		var button: Button = ParentUi.button("Delete all data", true)
		button.pressed.connect(_ask.bind("*"))
		danger.add_child(button)


func _add_row(player: Dictionary) -> void:
	var card: VBoxContainer = ParentUi.card(self)
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	var avatar: AvatarView = AvatarView.new()
	avatar.setup(str(player["avatar"]), 90)
	row.add_child(avatar)
	var text: VBoxContainer = VBoxContainer.new()
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.add_child(ParentUi.heading(str(player["displayName"])))
	var results: int = GameState.results_for(str(player["playerId"])).size()
	text.add_child(ParentUi.label("%s · %s · %s" % [ParentUi.age_text(int(player.get("age", 0))),
		Loc.t("%s group") % AgeGroups.label(AgeGroups.for_player(player)),
		Loc.plural(results, "1 session", "%d sessions")], ParentUi.TEXT_SIZE, 0.7))
	row.add_child(text)
	card.add_child(row)

	var id: String = str(player["playerId"])
	if _confirm == id:
		var child_name: String = str(player["displayName"])
		card.add_child(ParentUi.label(Loc.t("Delete %s and all of %s's results? This can't be undone.") % [child_name, child_name]))
		card.add_child(_confirm_row(_delete_player.bind(id)))
		return
	if _confirm == _RESET + id:
		card.add_child(ParentUi.label(Loc.t("Start %s over? Levels, results, the Adventure path and the picture stories are cleared; the name and picture stay. This can't be undone.") % str(player["displayName"])))
		card.add_child(_confirm_row(_reset_player.bind(id), "Reset"))
		return
	var actions: HBoxContainer = HBoxContainer.new()
	actions.add_theme_constant_override("separation", 16)
	var edit: Button = ParentUi.button("Edit")
	edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	edit.pressed.connect(_open_editor.bind(player))
	var reset: Button = ParentUi.button("Reset")
	reset.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	reset.pressed.connect(_ask.bind(_RESET + id))
	var delete: Button = ParentUi.button("Delete")
	delete.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	delete.pressed.connect(_ask.bind(id))
	actions.add_child(edit)
	actions.add_child(reset)
	actions.add_child(delete)
	card.add_child(actions)


## "<confirm_text>" (red) and "Keep" side by side.
func _confirm_row(on_confirm: Callable, confirm_text: String = "Delete") -> HBoxContainer:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	var yes: Button = ParentUi.button(confirm_text, true)
	yes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	yes.pressed.connect(on_confirm)
	var no: Button = ParentUi.button("Keep")
	no.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	no.pressed.connect(_ask.bind(""))
	row.add_child(yes)
	row.add_child(no)
	return row


func _ask(what: String) -> void:
	_confirm = what
	_build()


func _delete_player(player_id: String) -> void:
	_confirm = ""
	GameState.delete_player(player_id)
	_build()


func _reset_player(player_id: String) -> void:
	_confirm = ""
	GameState.reset_player(player_id)
	_build()


func _reset_everyone() -> void:
	_confirm = ""
	GameState.reset_all_players()
	_build()


func _delete_everything() -> void:
	_confirm = ""
	GameState.delete_all_data()
	_build()


## Phone Back: closes the open add / edit form (back to the list). False when none is open.
func close_editor() -> bool:
	for child: Node in get_children():
		if child is ChildEditor:
			_close_editor()
			return true
	return false


## Opens the add-a-child form (from "Who's playing?").
func open_new_child() -> void:
	_open_editor({})


func _open_editor(player: Dictionary) -> void:
	ParentUi.clear(self)
	var editor: ChildEditor = ChildEditor.new()
	editor.setup(player)
	editor.saved.connect(_on_editor_saved.bind(str(player.get("playerId", ""))))
	editor.cancelled.connect(_close_editor)
	add_child(editor)


func _on_editor_saved(display_name: String, age: int, avatar: String, age_group: String, player_id: String) -> void:
	if player_id.is_empty():
		GameState.add_player(display_name, age, avatar, age_group)
	else:
		GameState.update_player(player_id, display_name, age, avatar, age_group)
	_close_editor()


func _close_editor() -> void:
	_build()
	editor_closed.emit()
