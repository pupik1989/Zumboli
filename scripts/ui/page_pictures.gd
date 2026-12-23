class_name PagePictures
extends RefCounted
## The pictures to load in the background before a page opens (Juice.change_scene): the page's own list
## (ScreenPictures), plus those that depend on the child or on what was chosen, which no fixed list can know.

const _MAP: String = "res://scenes/path/path_map.tscn"
const _FAMILY: String = "res://scenes/family_picker.tscn"


static func for_page(page: String) -> Array[String]:
	var pictures: Array[String] = ScreenPictures.for_screen(page)
	match page:
		_MAP:
			_add(pictures, of_path(GameState.adventure_view()))
		_FAMILY:
			_add(pictures, _icons(GameCatalog.family_games(GameState.picker_family, GameState.age_group())))
	return pictures


## What the Adventure map draws for this path: its painted pages from the first stop to past the child,
## the joins between them, and the games at its stops. It grows as the child moves on.
static func of_path(path: Adventure) -> Array[String]:
	var layout: PathLayout = PathLayout.new(path.current(), 720.0)
	var pictures: Array[String] = []
	for page: int in layout.pages:
		_add(pictures, [Art.PATH_DIR + layout.page_art(page) + ".png"])
		if page < layout.pages - 1:
			_add(pictures, [Art.PATH_DIR + layout.seam_art(page) + ".png"])
	var games: Array[Dictionary] = []
	for step: int in layout.last + 1:
		games.append(GameCatalog.find(path.game_at(step)))
	_add(pictures, _icons(games))
	return pictures


static func _icons(games: Array[Dictionary]) -> Array[String]:
	var icons: Array[String] = []
	for game: Dictionary in games:
		var icon: String = AvatarView.art_path(str(game.get("icon", "")))
		if not icon.is_empty():
			_add(icons, [icon])
	return icons


## Adds those not there yet.
static func _add(pictures: Array[String], more: Array[String]) -> void:
	for path: String in more:
		if not pictures.has(path):
			pictures.append(path)
