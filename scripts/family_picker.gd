extends Control
## A family's games (a GameCatalog family, one area of the Games island): a big picture button per game
## the child's age group plays, so children who can't read yet can choose by themselves. A game's
## Home button comes back here; Home here goes back to the Games island. The list always shows, even
## when the child's age group has only one game in the family, so every area works the same way.
## Calm storybook look, like the home screen's doors: cream cards with a big picture and a plain ink
## word, each on a lip in the area's colour, over a soft, still copy of the painted view.

const _ISLAND_SCENE: String = "res://scenes/games_island.tscn"
const _SCENE: String = "res://scenes/family_picker.tscn"
const _CARD_SIZE: Vector2 = Vector2(620, 200)
const _PICTURE: int = 164
const _LIP: int = 8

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
	title_label.add_theme_color_override("font_color", AppTheme.INK)
	title_label.add_theme_constant_override("outline_size", 0)
	for game: Dictionary in games:
		var button: Button = _make_card(game)
		button.pressed.connect(_choose.bind(game))
		games_box.add_child(button)
		Juice.pop_in(button, games_box.get_child_count())
		Juice.breathe(button, 0.6 + float(games_box.get_child_count()) * 0.3)
	var home: Button = BigButton.home()
	BigButton.dress_flat_round(home, "home", family["color"])
	home.pressed.connect(_go_home)
	top_bar.add_child(home)


## A game's card: its picture big (children who can't read choose by it), its name beside it.
func _make_card(game: Dictionary) -> Button:
	var button: Button = Button.new()
	button.text = Loc.t(str(game["full_title"]))
	button.tooltip_text = button.text
	button.icon = GameCatalog.icon_for(game)
	button.custom_minimum_size = _CARD_SIZE
	button.add_theme_constant_override("icon_max_width", _PICTURE)
	button.add_theme_constant_override("h_separation", 24)
	button.add_theme_font_size_override("font_size", 46)
	button.add_theme_constant_override("outline_size", 0)
	for state: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_disabled_color"]:
		button.add_theme_color_override(state, AppTheme.INK)
	var card: StyleBoxFlat = StyleBoxFlat.new()
	card.bg_color = AppTheme.CREAM
	card.border_color = game["color"]
	card.border_width_bottom = _LIP
	card.set_corner_radius_all(44)
	card.content_margin_left = 28
	card.content_margin_right = 28
	card.content_margin_top = 10
	card.content_margin_bottom = 10 + _LIP
	card.anti_aliasing = true
	card.shadow_color = Color(0, 0, 0, 0.12)
	card.shadow_size = 10
	card.shadow_offset = Vector2(0, 6)
	for state: String in ["normal", "hover", "disabled"]:
		button.add_theme_stylebox_override(state, card)
	var pressed: StyleBoxFlat = card.duplicate() as StyleBoxFlat
	pressed.bg_color = AppTheme.CREAM.darkened(0.05)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	Juice.press_bounce(button)
	return button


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
