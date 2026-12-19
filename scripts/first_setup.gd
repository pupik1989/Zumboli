class_name FirstSetup
extends Control
## First launch (and any child still without an age): before anything can be played, a parent gives
## the child a name and an age. It edits the child the app already made (so an older save keeps
## its progress), one child at a time; when every child is set up it goes to the home screen.
## There is no way past it but Start (Android Back closes the app, as on the first screen).

const _MENU_SCENE: String = "res://scenes/main_menu.tscn"
const _SCENE: String = "res://scenes/first_setup.tscn"
const _MAX_WIDTH: float = 1000.0

@export var background: ColorRect
@export var margin: MarginContainer
@export var content: VBoxContainer

var _player_id: String = ""


func _ready() -> void:
	AppTheme.dress_parent_backdrop(background)
	resized.connect(_fit_width)
	_fit_width()
	var player: Dictionary = GameState.child_needing_setup()
	if player.is_empty():
		Juice.change_scene.call_deferred(self, _MENU_SCENE)
		return
	_player_id = str(player["playerId"])
	var editor: ChildEditor = ChildEditor.new()
	editor.setup(player, true)
	editor.saved.connect(_on_saved)
	content.add_child(editor)


func _on_saved(display_name: String, age: int, avatar: String, age_group: String) -> void:
	GameState.update_player(_player_id, display_name, age, avatar, age_group)
	# Another child without an age (an older save): set them up next; otherwise, play.
	Juice.change_scene(self, _MENU_SCENE if GameState.child_needing_setup().is_empty() else _SCENE)


## On a wide screen the form stays a centred column.
func _fit_width() -> void:
	var extra: int = maxi(0, int((size.x - _MAX_WIDTH) / 2.0))
	margin.add_theme_constant_override("margin_left", 24 + extra)
	margin.add_theme_constant_override("margin_right", 24 + extra)
