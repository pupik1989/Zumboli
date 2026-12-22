extends RefCounted
## The sticker book: a set sticker for every treasure, placed anywhere and kept there; what is saved and
## how a damaged save is cleaned; the book's screen, and the sticker a treasure gives on the path.

var failures: Array[String] = []
var _host: Node
var _id: String = ""
var _saved: Dictionary = {}


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func setup(host: Node) -> void:
	_host = host
	_id = str(GameState.active_player()["playerId"])
	_saved = GameState.snapshot(_id)


func teardown() -> void:
	GameState.restore(_id, _saved)


## The active child with `step` stops finished and nothing in the book yet.
func _child_at(step: int) -> void:
	GameState.reset_player(_id)
	var data: Dictionary = GameState.snapshot(_id)
	data["path"]["step"] = step
	GameState.restore(_id, data)


func _open(path: String, screen: Vector2 = Vector2(720, 1280)) -> Control:
	var scene: Control = (load(path) as PackedScene).instantiate()
	_host.add_child(scene)
	scene.set_anchors_preset(Control.PRESET_TOP_LEFT)
	scene.size = screen
	for i: int in 4:
		await _host.get_tree().process_frame
	return scene


func _press(at: Vector2, down: bool) -> void:
	var event: InputEventMouseButton = InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
	event.pressed = down
	event.position = at
	_host.get_viewport().push_input(event, true)


func test_every_treasure_has_its_own_painted_sticker() -> void:
	check(StickerBook.ART.size() == PathScenery.LANDS.size() * 4, "two stickers a land, twice round")
	var seen: Dictionary = {}
	for n: int in StickerBook.ART.size():
		check(Art.texture(StickerBook.art_path(n)) != null, "sticker %d is painted" % n)
		seen[StickerBook.art_path(n)] = true
	check(seen.size() == StickerBook.ART.size(), "all different")
	check(StickerBook.art_path(3) == StickerBook.art_path(3 + StickerBook.ART.size()), "then they come again")
	for page: int in StickerBook.PICTURES.size():
		check(Art.texture(StickerBook.picture_path(page)) != null, "picture %d is painted" % page)


func test_first_places_dont_cover_each_other() -> void:
	for a: int in StickerBook.PER_PAGE:
		var at: Vector2 = StickerBook.first_place(a)
		check(at == at.clamp(StickerBook.MIN_AT, StickerBook.MAX_AT), "%d inside (%s)" % [a, at])
		for b: int in a:
			var apart: Vector2 = (at - StickerBook.first_place(b)) * Vector2(9, 16)
			check(apart.length() > 1.9, "%d and %d apart (%.2f)" % [a, b, apart.length()])


func test_placing_keeps_the_place_and_the_order() -> void:
	var book: Dictionary = StickerBook.empty()
	StickerBook.place(book, 0, Vector2(0.3, 0.4))
	StickerBook.place(book, 2, Vector2(0.5, 0.5))
	StickerBook.place(book, 0, Vector2(0.6, 0.7))
	check(StickerBook.place_of(book, 0).is_equal_approx(Vector2(0.6, 0.7)), "the last place counts")
	check(StickerBook.on_page(book, 4, 0) == ([1, 3, 2, 0] as Array[int]), "untouched ones behind, the last moved on top: %s" % [StickerBook.on_page(book, 4, 0)])
	StickerBook.place(book, 1, Vector2(-3, 9))
	check(StickerBook.place_of(book, 1).is_equal_approx(Vector2(StickerBook.MIN_AT.x, StickerBook.MAX_AT.y)), "never off the picture")


func test_a_new_picture_after_a_full_one() -> void:
	check(StickerBook.pages(0) == 1 and StickerBook.pages(18) == 1 and StickerBook.pages(19) == 2, "18 to a picture")
	check(StickerBook.on_page(StickerBook.empty(), 20, 1) == ([18, 19] as Array[int]), "the new ones on the second")


func test_a_damaged_book_is_cleaned() -> void:
	check(StickerBook.clean(null) == StickerBook.empty() and StickerBook.clean("x") == StickerBook.empty(), "older saves get an empty book")
	var book: Dictionary = StickerBook.clean({"seen": -4, "placed": [7, {"n": -1}, {"n": 1, "x": 5.0, "y": 0.5}, {"n": 1, "x": 0.4, "y": 0.5}, {"n": 2, "x": NAN, "y": 0.5}]})
	check(int(book["seen"]) == 0 and (book["placed"] as Array).size() == 2, "junk dropped, each sticker once: %s" % book)
	check(StickerBook.place_of(book, 1).is_equal_approx(Vector2(0.4, 0.5)) and StickerBook.place_of(book, 2).is_finite(), "good places kept")


func test_the_child_keeps_their_stickers() -> void:
	_child_at(12)
	check(GameState.stickers_found() == 2, "earlier treasures give theirs too")
	GameState.place_sticker(1, Vector2(0.3, 0.6))
	GameState.place_sticker(5, Vector2(0.3, 0.6))
	GameState.see_stickers()
	var again: Dictionary = PlayerProgress.from_dict(JSON.parse_string(JSON.stringify(GameState.snapshot(_id)))).stickers()
	check((again["placed"] as Array).size() == 1 and StickerBook.place_of(again, 1).is_equal_approx(Vector2(0.3, 0.6)), "saved; one not found yet can't be placed: %s" % again)
	check(int(again["seen"]) == 2, "seen saved")
	GameState.reset_player(_id)
	check(GameState.stickers_found() == 0 and GameState.sticker_book() == StickerBook.empty(), "starting over clears the book")


func test_the_book_shows_only_what_was_found_and_a_drag_stays() -> void:
	_child_at(15)
	for screen: Vector2 in [Vector2(720, 1280), Vector2(1920, 1280), Vector2(960, 1280)]:
		var book: Control = await _open("res://scenes/path/sticker_book.tscn", screen)
		var board: Control = book.get_node("Board")
		check(Rect2(Vector2(-1, -1), screen + Vector2(2, 2)).encloses(board.get_rect()), "%s: the whole picture on screen: %s" % [screen, board.get_rect()])
		var views: Array[StickerView] = book.call("views")
		check(views.size() == 3, "%s: three stickers and no empty places (%d)" % [screen, views.size()])
		for view: StickerView in views:
			check(view.has_picture() and view.movable and view.size.x >= 170.0, "%s: a big sticker to drag" % screen)
		check(book.find_child("Turn", true, false) == null, "no page to turn yet")
		book.queue_free()
	var first: Control = await _open("res://scenes/path/sticker_book.tscn")
	var board: Control = first.get_node("Board")
	var moved: StickerView = (first.call("views") as Array[StickerView])[0]
	var number: int = moved.n
	# A real drag through the window's input, held off the sticker's middle.
	var from: Vector2 = board.global_position + moved.middle() + Vector2(20, -15)
	var to: Vector2 = board.global_position + Vector2(0.7, 0.5) * board.size + Vector2(20, -15)
	_press(from, true)
	check(moved.is_held(), "a touch picks it up")
	for i: int in 8:
		var motion: InputEventMouseMotion = InputEventMouseMotion.new()
		motion.position = from.lerp(to, (i + 1) / 8.0)
		motion.button_mask = MOUSE_BUTTON_MASK_LEFT
		_host.get_viewport().push_input(motion, true)
		await _host.get_tree().process_frame
	_press(to, false)
	check(not moved.is_held(), "letting go puts it down")
	first.queue_free()
	var second: Control = await _open("res://scenes/path/sticker_book.tscn")
	var same: StickerView = second.find_child("Sticker%d" % number, true, false) as StickerView
	check((same.middle() / (second.get_node("Board") as Control).size).distance_to(Vector2(0.7, 0.5)) < 0.01, "still there next time (%s)" % same.middle())
	check((second.call("views") as Array[StickerView])[-1] == same, "and on top")
	second.queue_free()


func test_a_second_picture_can_be_turned_to() -> void:
	_child_at(5 * 20)
	var book: Control = await _open("res://scenes/path/sticker_book.tscn")
	check(int(book.call("page")) == 1 and (book.call("views") as Array).size() == 2, "opens on the newest picture")
	(book.find_child("Turn", true, false) as Button).pressed.emit()
	check(int(book.call("page")) == 0 and (book.call("views") as Array).size() == 18, "back to the full one")
	book.queue_free()


func test_path_has_the_book_only_once_there_is_a_sticker() -> void:
	_child_at(3)
	var map: Control = await _open("res://scenes/path/path_map.tscn")
	check(map.find_child("StickerBook", true, false) == null, "no book before the first treasure")
	map.queue_free()
	_child_at(5)
	map = await _open("res://scenes/path/path_map.tscn")
	var button: Button = map.find_child("StickerBook", true, false) as Button
	check(button != null and not button.get_global_rect().intersects((map.get("top_bar") as Control).get_child(0).get_global_rect()), "a book button, apart from Home")
	map.queue_free()


func test_a_treasure_gives_its_sticker() -> void:
	_child_at(4)
	GameState.set_path_skip_on(_id, true)
	var map: Control = await _open("res://scenes/path/path_map.tscn")
	map.call("_skip_stop")
	await _host.get_tree().create_timer(0.8).timeout
	var sticker: StickerView = map.find_child("Sticker0", true, false) as StickerView
	check(sticker != null and sticker.mouse_filter == Control.MOUSE_FILTER_IGNORE, "the first treasure's sticker shows")
	var waited: float = 0.0
	while bool(map.get("_busy")) and waited < 9.0:
		await _host.get_tree().create_timer(0.2).timeout
		waited += 0.2
	check(not bool(map.get("_busy")), "then the child walks on and can play")
	check(map.find_child("Sticker0", true, false) == null and map.find_child("StickerBook", true, false) != null, "the sticker is in the book")
	map.queue_free()
