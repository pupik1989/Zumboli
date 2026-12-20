extends Control
## Home screen: two big picture doors side by side (stacked on a tall screen), in the calm storybook
## look: cream cards with soft shadows and plain ink words, on a soft, still copy of the painted view.
## - Adventure (the scroll map) opens the Adventure path, the games the child walks along over time (PathMap).
## - Games (the toy blocks) opens the Games island (GamesIsland: one area per game family).
## Top left: the current child's picture (tap it for "Who's playing?": switch child, or a parent adds one).
## Before any of this, a child without a name and age is sent to the first-setup screen (FirstSetup).
## Top right: the parent gate (hold "Parents" for 3 seconds) into the parent area.
## When the child has used up today's play time (Parents › Settings), a calm "Time for a break!"
## covers the map; the picture (to switch child) and the parent gate stay usable above it.

const _PLAYER_SELECT_SCENE: String = "res://scenes/player_select.tscn"
const _PARENT_SCENE: String = "res://scenes/parent/parent_area.tscn"
const _PATH_SCENE: String = "res://scenes/path/path_map.tscn"
const _MENU_SCENE: String = "res://scenes/main_menu.tscn"
const _GAMES_SCENE: String = "res://scenes/games_island.tscn"
const _DOOR_ART: String = "res://assets/art/menu/"
const _FIRST_SETUP_SCENE: String = "res://scenes/first_setup.tscn"

@export var doors_holder: Control
@export var top_bar: HBoxContainer

var _avatar_button: Button
var _doors: BoxContainer


func _ready() -> void:
	GameState.return_scene = _MENU_SCENE
	# First launch (or a child without an age): a parent sets the child up before anything is played.
	if not GameState.child_needing_setup().is_empty():
		_open.call_deferred(_FIRST_SETUP_SCENE)
		return
	# With several children, ask "Who's playing?" once per app launch.
	if GameState.players().size() > 1 and not GameState.player_chosen:
		_open.call_deferred(_PLAYER_SELECT_SCENE)
		return
	_build_doors()
	_build_top_bar()
	if GameState.play_time_is_up():
		_show_break()


func _build_top_bar() -> void:
	_avatar_button = Button.new()
	_avatar_button.flat = true
	_avatar_button.custom_minimum_size = Vector2(120, 120)
	_avatar_button.tooltip_text = Loc.t("Who's playing?")
	var avatar: AvatarView = AvatarView.new()
	avatar.setup(str(GameState.active_player().get("avatar", "")), 110)
	avatar.position = Vector2(5, 5)
	_avatar_button.add_child(avatar)
	_avatar_button.pressed.connect(_on_avatar_pressed)
	top_bar.add_child(_avatar_button)
	var spacer: Control = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_bar.add_child(spacer)
	var gate: HoldButton = HoldButton.new()
	gate.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	gate.held.connect(_open.bind(_PARENT_SCENE))
	top_bar.add_child(gate)


func _show_break() -> void:
	var cover: ColorRect = ColorRect.new()
	cover.color = Color(0.08, 0.1, 0.2, 0.82)
	cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cover.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(cover)
	# Over the doors, under the top bar.
	move_child(cover, doors_holder.get_index() + 1)
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cover.add_child(center)
	var box: VBoxContainer = VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 28)
	center.add_child(box)
	# A sleepy moon above the child's picture (B-05), when the picture is there.
	var moon_tex: Texture2D = Art.texture("res://assets/art/backgrounds/B-05_break_moon.png")
	if moon_tex != null:
		var moon: TextureRect = TextureRect.new()
		moon.texture = moon_tex
		moon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		moon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		moon.custom_minimum_size = Vector2(320, 320)
		moon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		moon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(moon)
	# The child's picture with Googi asleep beside it: everyone is resting.
	var row: HBoxContainer = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 24)
	row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(row)
	var avatar: AvatarView = AvatarView.new()
	avatar.setup(str(GameState.active_player().get("avatar", "")), 240)
	avatar.size_flags_vertical = Control.SIZE_SHRINK_END
	row.add_child(avatar)
	var googi: TextureRect = HintGuide.picture("sleepy", 240.0)
	if googi != null:
		googi.size_flags_vertical = Control.SIZE_SHRINK_END
		row.add_child(googi)
		Juice.breathe(googi)


## The two doors, in a row that follows the app's language (Adventure first: on the right in Hebrew).
func _build_doors() -> void:
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	doors_holder.add_child(center)
	_doors = BoxContainer.new()
	_doors.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_child(_doors)
	_doors.add_child(_make_door("AdventureDoor", "C-01_adventure_map.png", "Adventure", _PATH_SCENE, 0))
	_doors.add_child(_make_door("GamesDoor", "C-02_free_play_blocks.png", "Games", _GAMES_SCENE, 1))
	doors_holder.resized.connect(_fit_doors)
	_fit_doors()


## A door: a big rounded card with its picture, and its word under it. The scene it opens is kept
## as the button's "scene" meta (for tests).
func _make_door(door_name: String, art: String, word: String, scene_path: String, order: int) -> Control:
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	var door: Button = Button.new()
	door.name = door_name
	door.set_meta("scene", scene_path)
	door.tooltip_text = Loc.t(word)
	door.icon = Art.texture(_DOOR_ART + art)
	door.expand_icon = true
	door.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var card: StyleBoxFlat = StyleBoxFlat.new()
	card.bg_color = AppTheme.CREAM
	card.set_corner_radius_all(48)
	card.set_content_margin_all(28)
	card.anti_aliasing = true
	card.shadow_color = Color(0, 0, 0, 0.12)
	card.shadow_size = 10
	card.shadow_offset = Vector2(0, 6)
	door.add_theme_stylebox_override("normal", card)
	door.add_theme_stylebox_override("hover", card)
	var pressed: StyleBoxFlat = card.duplicate() as StyleBoxFlat
	pressed.bg_color = AppTheme.CREAM.darkened(0.05)
	door.add_theme_stylebox_override("pressed", pressed)
	door.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	door.pressed.connect(_open.bind(scene_path))
	Juice.press_bounce(door)
	box.add_child(door)
	var label: Label = Label.new()
	label.text = Loc.t(word)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 52)
	label.add_theme_color_override("font_color", AppTheme.INK)
	label.add_theme_constant_override("outline_size", 0)
	box.add_child(label)
	Juice.pop_in(box, order)
	Juice.breathe.call_deferred(door, 0.6 + float(order) * 0.5)
	return box


## Side by side when the screen is wider than tall, else stacked; the doors grow to fill the room.
func _fit_doors() -> void:
	var room: Vector2 = doors_holder.size
	if room.x <= 0.0 or room.y <= 0.0:
		return
	var stacked: bool = room.x <= room.y
	_doors.vertical = stacked
	_doors.add_theme_constant_override("separation", 40 if stacked else 80)
	# The holder starts under the top bar; the words (about 80 px each), gaps and a margin stay clear.
	var side: float
	if stacked:
		side = minf(room.x * 0.62, (room.y - 2.0 * 80.0 - 40.0 - 80.0) / 2.0)
	else:
		side = minf((room.x - 80.0) * 0.4, room.y - 80.0 - 80.0)
	side = maxf(160.0, side)
	for box: Node in _doors.get_children():
		((box as Control).get_child(0) as Button).custom_minimum_size = Vector2(side, side)


func _on_avatar_pressed() -> void:
	_open(_PLAYER_SELECT_SCENE, false)


## Android Back on the menu closes the app (the menu is the first screen).
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		Sounds.silence_all()
		get_tree().quit()


func _open(scene_path: String, zoom_in: bool = true) -> void:
	Juice.change_scene(self, scene_path, zoom_in)
