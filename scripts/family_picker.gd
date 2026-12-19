extends Control
## A family's games (a GameCatalog family, one area of the Games island): a big picture button per game
## the child's age group plays, so children who can't read yet can choose by themselves. A game's
## Home button comes back here; Home here goes back to the Games island. The list always shows, even
## when the child's age group has only one game in the family, so every area works the same way.

const _ISLAND_SCENE: String = "res://scenes/games_island.tscn"
const _SCENE: String = "res://scenes/family_picker.tscn"

@export var games_box: VBoxContainer
@export var title_label: Label
@export var top_bar: HBoxContainer


func _ready() -> void:
	var family: Dictionary = GameCatalog.find_family(GameState.picker_family)
	var games: Array[Dictionary] = GameCatalog.family_games(GameState.picker_family, GameState.age_group())
	if family.is_empty() or games.is_empty():
		_open.call_deferred(_ISLAND_SCENE)
		return
	GameState.return_scene = _SCENE
	title_label.text = Loc.t(str(family["skill"]))
	AppTheme.sky_label(title_label)
	for game: Dictionary in games:
		var button: Button = BigButton.make(Loc.t(str(game["full_title"])), game["color"], str(game["icon"]), Vector2(620, 150), 48)
		button.pressed.connect(_choose.bind(game))
		games_box.add_child(button)
		Juice.pop_in(button, games_box.get_child_count())
		Juice.breathe(button, 0.6 + float(games_box.get_child_count()) * 0.3)
	var home: Button = BigButton.home()
	home.pressed.connect(_go_home)
	top_bar.add_child(home)


## Opens the chosen game.
func _choose(game: Dictionary) -> void:
	for child: Node in games_box.get_children():
		(child as Button).disabled = true
	_open(str(game["scene"]))


## Android Back: same as Home.
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_go_home.call_deferred()


func _go_home() -> void:
	_open(_ISLAND_SCENE, false)


func _open(scene_path: String, zoom_in: bool = true) -> void:
	Juice.change_scene(self, scene_path, zoom_in)
