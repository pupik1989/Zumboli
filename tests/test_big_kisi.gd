extends RefCounted
## BigKisi, the big Kisi playing along in Animal Sorting: where it stands and holds the card, what it
## does for a right answer, a wrong try, a hint and a tap, and when the small one stands in.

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


func _kisi() -> BigKisi:
	var kisi: BigKisi = BigKisi.new()
	_host.add_child(kisi)
	kisi.stand_at(Rect2(60, 40, 590, 590))
	return kisi


func _seconds(seconds: float) -> void:
	await _host.get_tree().create_timer(seconds).timeout


## Animal Sorting on a screen of `screen`, with a card out.
func _game(screen: Vector2) -> MiniGame:
	GameState.set_flag("animal-sorting.demo-seen")
	var game: MiniGame = (load("res://scenes/games/animal_sorting/animal_sorting.tscn") as PackedScene).instantiate()
	_host.add_child(game)
	game.set_anchors_preset(Control.PRESET_TOP_LEFT)
	game.size = screen
	var waited: float = 0.0
	while (game.get("_current") == null or not game.call("is_playing")) and waited < 12.0:
		await _seconds(0.1)
		waited += 0.1
	await _seconds(0.3)
	return game


func test_fits_above_the_spots_or_not_at_all() -> void:
	for area: Vector2 in [Vector2(672, 1100), Vector2(672, 900), Vector2(912, 1000), Vector2(2200, 1100)]:
		var floor_y: float = area.y - 269.0
		var rect: Rect2 = BigKisi.fit(area, floor_y)
		check(rect.size.x >= BigKisi.MIN_SIDE, "%s: there is room" % area)
		check(rect.position.x >= 0.0 and rect.end.x <= area.x and rect.position.y + rect.size.y * 0.1 >= -1.0, "%s: inside the field (%s)" % [area, rect])
		check(rect.position.y + rect.size.y * 0.872 <= floor_y - 19.0, "%s: feet above the spots" % area)
		var card: Rect2 = BigKisi.card_rect(rect)
		check(is_equal_approx(card.get_center().x, rect.get_center().x) and card.end.y <= floor_y, "%s: the card is in front of it, above the spots" % area)
	check(BigKisi.fit(Vector2(1200, 300), 40.0) == Rect2(), "no room: it stays away")


func test_right_answer_jumps_then_settles() -> void:
	var kisi: BigKisi = _kisi()
	kisi.cheer()
	check(kisi.mood == BigKisi.Mood.HAPPY, "happy at once")
	await _seconds(0.15)
	check((kisi.get("_bounce") as Bounce).height > 0.0, "off the ground")
	await _seconds(1.6)
	check(kisi.mood == BigKisi.Mood.CALM and (kisi.get("_bounce") as Bounce).is_resting(), "standing still again")
	kisi.queue_free()


func test_wrong_try_is_puzzled_for_a_moment() -> void:
	var kisi: BigKisi = _kisi()
	kisi.wonder(Vector2(600, 900))
	check(kisi.mood == BigKisi.Mood.PUZZLED, "puzzled")
	await _seconds(0.4)
	check(kisi.gaze.x > 0.0 and kisi.gaze.y > 0.0, "looks at the place that was chosen (%s)" % kisi.gaze)
	await _seconds(1.1)
	check(kisi.mood == BigKisi.Mood.CALM and is_zero_approx(float(kisi.get("_tilt"))), "then stands as before")
	kisi.queue_free()


func test_eyes_follow_the_card() -> void:
	var kisi: BigKisi = _kisi()
	var card: Control = Control.new()
	card.size = Vector2(100, 100)
	_host.add_child(card)
	kisi.watching = card
	card.global_position = Vector2(0, 900)
	await _seconds(0.4)
	check(kisi.gaze.x < 0.0, "left (%s)" % kisi.gaze)
	card.global_position = Vector2(700, 900)
	await _seconds(0.4)
	check(kisi.gaze.x > 0.0, "right (%s)" % kisi.gaze)
	card.free()
	await _seconds(0.3)
	check(kisi.gaze == Vector2.ZERO, "ahead once the card is gone")
	kisi.queue_free()


func test_the_card_rests_in_front_of_big_kisi() -> void:
	var game: MiniGame = await _game(Vector2(720, 1280))
	var kisi: BigKisi = game.find_child("BigKisi", true, false) as BigKisi
	var card: SortItemView = game.get("_current")
	check(kisi != null and kisi.visible and card != null, "Kisi and a card are out")
	if kisi != null and card != null:
		check(kisi.size.x > 500.0, "big: %s" % kisi.size)
		check(kisi.get_index() < card.get_index(), "the card is in front")
		check(card.size.x >= 190.0, "still a big card to drag: %s" % card.size)
		check(kisi.watching == card, "Kisi watches it")
		for spot: SortBasket in game.get("_baskets"):
			check(not card.get_global_rect().intersects(spot.get_global_rect()), "the card is clear of the spots")
	check(game.find_children("*", "AreaBuddy", true, false).is_empty(), "no second, small Kisi")
	game.queue_free()


func test_kisi_answers_the_child_in_the_game() -> void:
	var game: MiniGame = await _game(Vector2(720, 1280))
	var kisi: BigKisi = game.find_child("BigKisi", true, false) as BigKisi
	var card: SortItemView = game.get("_current")
	var spots: Array = game.get("_baskets")
	var right: SortBasket = spots[card.category_index]
	var wrong: SortBasket = spots[(card.category_index + 1) % spots.size()]
	wrong.pressed.emit(wrong)
	check(kisi.mood == BigKisi.Mood.PUZZLED, "puzzled at a wrong try")
	await _seconds(0.5)
	wrong.pressed.emit(wrong)
	check(kisi.mood == BigKisi.Mood.CALM and game.get("_guide") == null, "the hint is Kisi's own look, not a second monster")
	await _seconds(0.4)
	check(signf(kisi.gaze.x) == signf(right.get_global_rect().get_center().x - kisi.get_global_rect().get_center().x), "it looks at the right spot")
	check(right.glow > 0.0, "which glows")
	right.pressed.emit(right)
	check(kisi.mood == BigKisi.Mood.HAPPY, "happy at the right one")
	game.call("_finish_session")
	check(not kisi.visible, "gone when \"You did it!\" shows its own")
	game.queue_free()


func test_tap_tickles_and_scores_nothing() -> void:
	var game: MiniGame = await _game(Vector2(720, 1280))
	var kisi: BigKisi = game.find_child("BigKisi", true, false) as BigKisi
	var card: SortItemView = game.get("_current")
	kisi.tickle()
	await _seconds(0.15)
	check(not is_zero_approx(float(kisi.get("_tilt"))), "it wobbles")
	check(game.get("_current") == card and int(game.get("_correct")) == 0 and int(game.get("_incorrect")) == 0, "nothing else happens")
	check(not kisi._has_point(Vector2(5, 5)), "an empty corner of the picture isn't Kisi")
	game.queue_free()


func test_small_kisi_stands_in_on_a_short_screen() -> void:
	var game: MiniGame = await _game(Vector2(1280, 560))
	var big: Control = game.find_child("BigKisi", true, false) as Control
	check(big == null or not big.visible, "no big Kisi without room")
	check(game.get("_current") != null, "the card is still dealt")
	game.queue_free()
