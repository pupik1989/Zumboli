extends Node
## Opens every page and writes down the pictures it asks for, into scripts/ui/screen_pictures.gd; with
## env MEASURE=1 it only times the pages (AHEAD=1: with their pictures loaded in the background first).
## Run by tools/list_screen_pictures.sh, on a copy of the project.

const _OUT: String = "res://scripts/ui/screen_pictures.gd"
const _PAGES: Array[String] = [
	"res://scenes/main_menu.tscn", "res://scenes/games_island.tscn", "res://scenes/player_select.tscn",
	"res://scenes/family_picker.tscn", "res://scenes/path/path_map.tscn", "res://scenes/path/sticker_book.tscn",
	"res://scenes/parent/parent_area.tscn"]
## Long enough for a page to draw everything it opens with.
const _LOOK_SECONDS: float = 0.5

var _measure: bool = OS.get_environment("MEASURE") == "1"
var _ahead: bool = OS.get_environment("AHEAD") == "1"


func _ready() -> void:
	if not OS.get_user_data_dir().contains("ctg_art_test"):
		print("REFUSED: not the test user dir")
		get_tree().quit(2)
		return
	GameState.use_store(MemoryStore.new(FileStore.new()))
	GameState.player_chosen = true  # or the menu goes straight to "Who's playing?"
	_run.call_deferred()


func _run() -> void:
	var tree: SceneTree = get_tree()
	reparent(tree.root)
	tree.current_scene = null
	var pages: Array[String] = _PAGES.duplicate()
	for game: Dictionary in GameCatalog.GAMES:
		pages.append(str(game["scene"]))
	var only: String = OS.get_environment("ONLY")
	if _measure and not only.is_empty():
		pages = pages.filter(func(page: String) -> bool: return page.contains(only))
	var lists: Dictionary[String, Array] = {}
	for page: String in pages:
		var found: Array[String] = []
		# The family page shows another family's games each time: only what they all show is listed
		# (PagePictures adds the family's own).
		var families: Array[Dictionary] = [{}]
		if page.ends_with("family_picker.tscn"):
			families = GameCatalog.FAMILIES
		for family: Dictionary in families:
			if not family.is_empty():
				GameState.picker_family = str(family["id"])
			var asked: Array[String] = await _open(tree, page)
			if family.is_empty() or family == families[0]:
				found = asked
			else:
				found = found.filter(func(path: String) -> bool: return asked.has(path))
			if _measure:
				break
		lists[page] = found
	if _measure:
		# The Adventure path grows as the child moves on.
		for step: int in [30, 60, 90]:
			(GameState._progress[GameState._ensure_active()] as PlayerProgress).to_dict()["path"]["step"] = step
			print("PAGE the Adventure path at stop %d:" % step)
			await _open(tree, "res://scenes/path/path_map.tscn")
	if not _measure:
		_write(lists)
	print("DONE")
	tree.quit()


## Opens a page with none of its pictures loaded yet, and returns those it asked for.
func _open(tree: SceneTree, page: String) -> Array[String]:
	if tree.current_scene != null:
		tree.unload_current_scene()
		await tree.process_frame
		await tree.process_frame
	Art.begin_screen()
	Art.release_unused()
	var from: int = Time.get_ticks_usec()
	ResourceLoader.load_threaded_request(page)
	if _measure and _ahead:
		Art.load_ahead(PagePictures.for_page(page))
	while ResourceLoader.load_threaded_get_status(page) == ResourceLoader.THREAD_LOAD_IN_PROGRESS or not Art.load_ahead_ready():
		await tree.process_frame
	var scene: PackedScene = ResourceLoader.load_threaded_get(page)
	var loaded: int = Time.get_ticks_usec()
	Art.begin_screen()
	tree.change_scene_to_packed(scene)
	var last: int = Time.get_ticks_usec()
	var longest: int = 0
	for i: int in 5:
		await tree.process_frame
		var now: int = Time.get_ticks_usec()
		longest = maxi(longest, now - last)
		last = now
	if _measure:
		print("PAGE %-28s background %4d ms, longest freeze %4d ms" % [page.get_file(), (loaded - from) / 1000, longest / 1000])
	await tree.create_timer(_LOOK_SECONDS).timeout
	var shown: String = tree.current_scene.scene_file_path if tree.current_scene != null else "nothing"
	if shown != page:
		print("PAGE %s sent itself on to %s" % [page.get_file(), shown.get_file()])
	var asked: Array[String] = Art.asked_for()
	if _measure and _ahead:
		var listed: Array[String] = PagePictures.for_page(page)
		var missed: Array[String] = asked.filter(func(path: String) -> bool: return not listed.has(path))
		if not missed.is_empty():
			print("PAGE   not loaded ahead: ", missed)
	return asked


func _write(lists: Dictionary[String, Array]) -> void:
	var text: String = "class_name ScreenPictures\nextends RefCounted\n" \
		+ "## The pictures each page opens with, so a page change can load them in the background\n" \
		+ "## (Juice.change_scene). Made by tools/list_screen_pictures.sh: run it again after adding or renaming art,\n" \
		+ "## don't edit this by hand. A picture missing here still shows; the page just opens less smoothly.\n\n" \
		+ "const LISTS: Dictionary = {\n"
	for page: String in lists:
		text += "\t\"%s\": [\n" % page
		for path: String in lists[page]:
			text += "\t\t\"%s\",\n" % path
		text += "\t],\n"
		print("PAGE %-28s %d pictures" % [page.get_file(), lists[page].size()])
	text += "}\n\n\n## A page's pictures; none for a page that isn't listed.\n" \
		+ "static func for_screen(path: String) -> Array[String]:\n" \
		+ "\tvar pictures: Array[String] = []\n\tpictures.assign(LISTS.get(path, []))\n\treturn pictures\n"
	var file: FileAccess = FileAccess.open(_OUT, FileAccess.WRITE)
	file.store_string(text)
	file.close()
