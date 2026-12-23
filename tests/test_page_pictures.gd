extends RefCounted
## The pictures loaded before a page opens (PagePictures): the page's own list, plus what depends on the
## child (how far their Adventure path goes) or on the family of games shown.

const _MAP: String = "res://scenes/path/path_map.tscn"
const _FAMILY: String = "res://scenes/family_picker.tscn"

var failures: Array[String] = []


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


static func _at(step: int) -> Adventure:
	var path: Dictionary = Adventure.empty_path(1234)
	path["step"] = step
	return Adventure.new(path, "")


## Every page and join the map draws (as PathView._draw_pages asks for them), wherever the child is.
func test_path_pictures_follow_the_child() -> void:
	for step: int in [0, 30, 60, 90]:
		var pictures: Array[String] = PagePictures.of_path(_at(step))
		var layout: PathLayout = PathLayout.new(step, 720.0)
		for page: int in layout.pages:
			var art: String = Art.PATH_DIR + layout.page_art(page) + ".png"
			check(pictures.has(art), "stop %d: page %d's picture" % [step, page])
			if page < layout.pages - 1:
				check(pictures.has(Art.PATH_DIR + layout.seam_art(page) + ".png"), "stop %d: join %d's picture" % [step, page])
		for path: String in pictures:
			check(ResourceLoader.exists(path), "%s exists" % path)


func test_path_pictures_have_the_games() -> void:
	var path: Adventure = _at(60)
	var pictures: Array[String] = PagePictures.of_path(path)
	for step: int in 60:
		var icon: String = AvatarView.art_path(str(GameCatalog.find(path.game_at(step))["icon"]))
		check(icon.is_empty() or pictures.has(icon), "stop %d's game picture" % step)


func test_map_adds_the_childs_path() -> void:
	var pictures: Array[String] = PagePictures.for_page(_MAP)
	for path: String in ScreenPictures.for_screen(_MAP) + PagePictures.of_path(GameState.adventure_view()):
		check(pictures.has(path), "the map loads %s" % path)


func test_family_loads_only_its_games() -> void:
	var before: String = GameState.picker_family
	GameState.picker_family = "memory"
	var pictures: Array[String] = PagePictures.for_page(_FAMILY)
	GameState.picker_family = before
	for game: Dictionary in GameCatalog.GAMES:
		var icon: String = AvatarView.art_path(str(game["icon"]))
		if icon.is_empty():
			continue
		var shown: bool = GameCatalog.family_games("memory", GameState.age_group()).has(game)
		check(pictures.has(icon) == shown, "%s: %s" % [game["id"], "listed" if shown else "left out"])


func test_other_pages_use_their_list() -> void:
	var page: String = "res://scenes/games/tower_stack/tower_stack.tscn"
	check(PagePictures.for_page(page) == ScreenPictures.for_screen(page), "a page that never varies")
