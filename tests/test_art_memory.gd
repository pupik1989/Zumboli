extends RefCounted
## Phone memory: Art lets go of the pictures a new screen doesn't use (but never one still on
## screen, one the new screen asked for, or a warmed one), and used_region finds the painted part
## on a small copy without ever cutting into it.

const _PICTURE: String = "res://assets/art/stopgo/F-30_puppy.png"
const _OTHER: String = "res://assets/art/stopgo/F-31_kitten.png"
const _THIRD: String = "res://assets/art/stopgo/F-32_bunny.png"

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
