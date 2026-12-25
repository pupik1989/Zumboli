extends RefCounted
## Phone memory: Art lets go of the pictures a new screen doesn't use (but never one still on
## screen, one the new screen asked for, or a warmed one), and used_region finds the painted part
## on a small copy without ever cutting into it.

const _PICTURE: String = "res://assets/art/stopgo/F-10_green_happy.png"
const _OTHER: String = "res://assets/art/stopgo/F-13_red_octagon.png"
const _THIRD: String = "res://assets/art/stopgo/F-15_sleepy.png"

var failures: Array[String] = []
var _host: Node


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func setup(host: Node) -> void:
	_host = host


func test_unused_picture_is_released() -> void:
	Art.texture(_PICTURE)
	Art.begin_screen()
	Art.release_unused()
	check(not Art._cache.has(_PICTURE), "a picture the new screen didn't ask for is let go")
	check(Art.texture(_PICTURE) != null, "and loads again when asked")


func test_picture_on_screen_is_kept() -> void:
	var rect: TextureRect = TextureRect.new()
	rect.texture = Art.texture(_OTHER)
	_host.add_child(rect)
	Art.begin_screen()
	Art.release_unused()
	check(Art._cache.has(_OTHER), "a picture a node still shows is kept")
	rect.queue_free()


func test_picture_asked_for_by_new_screen_is_kept() -> void:
	Art.texture(_THIRD)
	Art.begin_screen()
	Art.texture(_THIRD)  # e.g. drawn every frame by the new screen
	Art.release_unused()
	check(Art._cache.has(_THIRD), "a picture the new screen asked for is kept")


func test_warmed_pictures_are_kept() -> void:
	Art.warm()
	Art.begin_screen()
	Art.release_unused()
	check(Art._cache.has("res://assets/art/ui/L-10_card_back.png"), "a warmed picture is kept")


func _wait_for_ahead() -> void:
	var from: int = Time.get_ticks_msec()
	while not Art.load_ahead_ready() and Time.get_ticks_msec() - from < 3000:
		await _host.get_tree().process_frame


func _forget(path: String) -> void:
	Art._cache.erase(path)
	Art._asked_on.erase(path)


func test_load_ahead_gives_the_picture() -> void:
	_forget(_PICTURE)
	Art.load_ahead([_PICTURE])
	await _wait_for_ahead()
	var ahead: Texture2D = Art._ahead.get(_PICTURE)
	check(ahead != null, "the picture is loaded in the background")
	check(Art.texture(_PICTURE) == ahead, "and is the one the page gets")


## In a browser there are no threads: the pictures load a few in each frame, never all at once (a page
## change stood still for over a second), and the page still gets every one.
func test_load_ahead_without_threads() -> void:
	var before: bool = Art.threads
	check(before, "this computer loads in the background")
	Art.threads = false
	var paths: Array[String] = PagePictures.of_path(Adventure.new(Adventure.empty_path(1234), ""))
	for path: String in paths:
		_forget(path)
		Art._ahead.erase(path)
	Art.load_ahead(paths)
	check(Art._ahead.is_empty() or not Art._ahead.has(paths[0]), "asking loads nothing yet")
	var frames: int = 0
	while not Art.load_ahead_ready() and frames < 500:
		frames += 1
		await _host.get_tree().process_frame
	Art.threads = before
	check(frames > 2, "spread over frames: %d" % frames)
	for path: String in paths:
		check(Art.texture(path) != null, "%s is there" % path)


func test_load_ahead_skips_missing() -> void:
	Art.load_ahead(["res://assets/art/none.png"])
	check(Art.load_ahead_ready(), "nothing to wait for when a picture is missing")
	check(Art.texture("res://assets/art/none.png") == null, "it is just missing, as before")


func test_unused_ahead_is_let_go() -> void:
	_forget(_OTHER)
	Art.load_ahead([_OTHER])
	await _wait_for_ahead()
	check(Art._ahead.has(_OTHER), "loaded in the background")
	Art.begin_screen()
	Art.release_unused()
	check(Art._ahead.is_empty() and not Art._cache.has(_OTHER), "a picture the page never asked for is let go")


func test_asked_for_lists_this_screen() -> void:
	Art.begin_screen()
	Art.texture(_THIRD)
	Art.texture("res://assets/art/none.png")
	Art.texture("res://assets/art/ui/L-10_card_back.png")
	check(Art.asked_for() == ([_THIRD] as Array[String]), "this screen's own pictures: %s" % [Art.asked_for()])


func test_used_region_on_small_copy() -> void:
	# 1000 x 500, transparent, with a solid block at x 200..699, y 100..349.
	var image: Image = Image.create(1000, 500, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	image.fill_rect(Rect2i(200, 100, 500, 250), Color.WHITE)
	var tex: ImageTexture = ImageTexture.create_from_image(image)
	var region: Rect2 = Art.used_region(tex)
	var painted: Rect2 = Rect2(200, 100, 500, 250)
	check(region.encloses(painted), "never cuts the painted part: %s" % region)
	check(region.grow(-16.0).size.x < painted.size.x and region.grow(-16.0).size.y < painted.size.y,
		"tight to within a few pixels: %s" % region)
	check(Rect2(Vector2.ZERO, tex.get_size()).encloses(region), "inside the picture: %s" % region)


func test_used_region_all_clear() -> void:
	var image: Image = Image.create(64, 64, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	var tex: ImageTexture = ImageTexture.create_from_image(image)
	check(Art.used_region(tex) == Rect2(0, 0, 64, 64), "a clear picture gives the whole picture")
