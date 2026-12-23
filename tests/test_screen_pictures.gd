extends RefCounted
## The list of pictures each page uses (ScreenPictures, made by tools/list_screen_pictures.sh): every page
## has one, and it only names pictures that exist. Fails after art was renamed: run the tool again.

const _PAGES: Array[String] = [
	"res://scenes/main_menu.tscn", "res://scenes/games_island.tscn", "res://scenes/player_select.tscn",
	"res://scenes/family_picker.tscn", "res://scenes/path/path_map.tscn", "res://scenes/path/sticker_book.tscn",
	"res://scenes/parent/parent_area.tscn"]

var failures: Array[String] = []


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func test_every_page_is_listed() -> void:
	var pages: Array[String] = _PAGES.duplicate()
	for game: Dictionary in GameCatalog.GAMES:
		pages.append(str(game["scene"]))
	for page: String in pages:
		check(not ScreenPictures.for_screen(page).is_empty(), "%s has its pictures listed" % page)


func test_listed_pictures_exist() -> void:
	for page: String in ScreenPictures.LISTS:
		for path: String in ScreenPictures.for_screen(page):
			check(ResourceLoader.exists(path), "%s: %s exists" % [page.get_file(), path])


func test_unknown_page_is_empty() -> void:
	check(ScreenPictures.for_screen("res://none.tscn").is_empty(), "an unlisted page has no list")
