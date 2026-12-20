extends Control
## "Who's playing?": one big picture per child, so children who can't read yet find themselves.
## Names are shown small underneath for parents. Tapping a picture makes that child active.
## Under the pictures, "Add a child" (held for 3 seconds, like the Parents gate) opens the parent
## area's add-a-child form; saving or leaving it comes back here.

const _MENU_SCENE: String = "res://scenes/main_menu.tscn"
const _PARENT_SCENE: String = "res://scenes/parent/parent_area.tscn"
const _SCENE: String = "res://scenes/player_select.tscn"
const _PICTURE_SIZE: float = 220.0

@export var grid: GridContainer
@export var top_bar: HBoxContainer


func _ready() -> void:
	var players: Array[Dictionary] = GameState.players()
	grid.columns = 1 if players.size() == 1 else 2
	var title: Label = grid.get_parent().get_node_or_null("Title") as Label
	if title != null:
		AppTheme.sky_label(title)
	for player: Dictionary in players:
		var choice: Control = _make_choice(player)
		grid.add_child(choice)
		Juice.pop_in(choice, grid.get_child_count())
	var add: HoldButton = HoldButton.new()
	add.text = "Add a child"
	add.custom_minimum_size = Vector2(340, 88)
	add.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	add.held.connect(_add_child_by_parent)
	grid.get_parent().add_child(add)
	# Opened from the home screen (a child is already playing): the house goes back without changing.
	if GameState.player_chosen:
		var home: Button = BigButton.home()
		home.pressed.connect(_go_home)
		top_bar.add_child(home)
	Speech.say(Loc.t("Who's playing?"))


func _make_choice(player: Dictionary) -> Control:
	var box: VBoxContainer = VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	var button: Button = Button.new()
	button.flat = true
	button.custom_minimum_size = Vector2(_PICTURE_SIZE, _PICTURE_SIZE)
	# No tooltip: the name is shown underneath, and a hover box would sit on the child's picture.
	var avatar: AvatarView = AvatarView.new()
	avatar.setup(str(player["avatar"]), _PICTURE_SIZE)
	avatar.selected = player["playerId"] == GameState.active_player().get("playerId", "")
	button.add_child(avatar)
	button.pressed.connect(_choose.bind(str(player["playerId"])))
	Juice.press_bounce(button)
	box.add_child(button)
	Juice.breathe.call_deferred(button, 0.6 + randf() * 0.8)
	var label: Label = Label.new()
	label.text = str(player["displayName"])
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 30)
	AppTheme.sky_label(label)
	box.add_child(label)
	return box


func _choose(player_id: String) -> void:
	GameState.set_active_player(player_id)
	Juice.change_scene(self, _MENU_SCENE)


## Android Back: back to the menu if a child was already chosen this launch, otherwise close the app
## (this screen is then the first one).
func _notification(what: int) -> void:
	if what != NOTIFICATION_WM_GO_BACK_REQUEST:
		return
	if GameState.player_chosen:
		_go_home.call_deferred()
	else:
		Sounds.silence_all()
		get_tree().quit()


func _add_child_by_parent() -> void:
	ParentArea.start_add_child(_SCENE)
	Juice.change_scene(self, _PARENT_SCENE)


func _go_home() -> void:
	Juice.change_scene(self, _MENU_SCENE, false)
