extends Control
## The Games screen (the "Games" door of the home screen): the painted island (HomeMap) with one area
## per game family. Tapping an area opens its games (FamilyPicker); a family game's Home comes back
## here. The round Home button and Android Back go back to the home screen (the two doors).

const SCENE: String = "res://scenes/games_island.tscn"
const _MENU_SCENE: String = "res://scenes/main_menu.tscn"
const _FAMILY_SCENE: String = "res://scenes/family_picker.tscn"

@export var home_map: HomeMap
@export var top_bar: HBoxContainer


func _ready() -> void:
	GameState.return_scene = SCENE
	home_map.area_chosen.connect(_on_area_chosen)
	var home: Button = BigButton.home()
	home.name = "HomeButton"
	BigButton.dress_flat_round(home, "home", AppTheme.INK)
	home.pressed.connect(_go_home)
	top_bar.add_child(home)


func _on_area_chosen(area_id: String) -> void:
	GameState.picker_family = area_id
	_open(_FAMILY_SCENE)


## Android Back: same as Home.
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_go_home.call_deferred()


func _go_home() -> void:
	_open(_MENU_SCENE, false)


func _open(scene_path: String, zoom_in: bool = true) -> void:
	Juice.change_scene(self, scene_path, zoom_in)
