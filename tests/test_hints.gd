extends RefCounted
## Hints: the parent's "This week" card mentions a game that gave many hints, and Tower Stack's
## glow counts as one hint per puzzle however many moves it guides.

var failures: Array[String] = []
var _host: Node


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func setup(host: Node) -> void:
	_host = host


func _result(game_id: String, hints: int, now_unix: int) -> GameResult:
	return GameResult.from_dict({"gameId": game_id, "startedAt": Time.get_datetime_string_from_unix_time(now_unix - 3600),
		"durationSeconds": 60.0, "completed": true, "hintsShown": hints})


func test_week_counts_hints() -> void:
	var now: int = int(Time.get_unix_time_from_system())
	var results: Array[GameResult] = [
		_result("odd-one-out", 3, now), _result("odd-one-out", 3, now),
		_result("maze-mouse", 4, now),
		_result("quest", 2, now - 10 * 86400), _result("quest", 9, now - 10 * 86400),  # older than a week
	]
	var week: Dictionary = WeeklySummary.build(results, now, 0)
	var hints: Dictionary = week["hints"]
	check(int(hints.get("odd-one-out", 0)) == 6, "hints add up over the week (got %s)" % str(hints))
	check(not hints.has("maze-mouse"), "fewer than MIN_HINTS is not mentioned")
	check(not hints.has("quest"), "hints older than a week are not counted")


func test_week_old_results_without_hints() -> void:
	var now: int = int(Time.get_unix_time_from_system())
	var old: GameResult = GameResult.from_dict({"gameId": "odd-one-out",
		"startedAt": Time.get_datetime_string_from_unix_time(now - 3600), "durationSeconds": 60.0, "completed": true})
	var week: Dictionary = WeeklySummary.build([old], now, 0)
	check((week["hints"] as Dictionary).is_empty(), "results saved before hintsShown read as 0")


func test_hint_line_translated() -> void:
	var source: String = FileAccess.get_file_as_string("res://assets/i18n/strings.csv")
	check(source.contains("Needed %d hints. Playing it together can help.,"), "hint line has a translation row")


func _until(test: Callable, seconds: float = 15.0) -> bool:
	var end: int = Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < end:
		if test.call():
			return true
		await _host.get_tree().process_frame
	return bool(test.call())


## A finger tap in the middle of `target` (through the viewport, as a child's tap arrives).
func _tap(target: Control) -> void:
	var event: InputEventMouseButton = InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	event.position = target.get_global_rect().get_center()
	event.global_position = event.position
	_host.get_viewport().push_input(event, true)
	event = event.duplicate() as InputEventMouseButton
	event.pressed = false
	_host.get_viewport().push_input(event, true)


func test_tower_hint_counted_once_per_puzzle() -> void:
	GameState.set_flag("tower-stack.demo-seen")
	var game: MiniGame = (load("res://scenes/games/tower_stack/tower_stack.tscn") as PackedScene).instantiate()
	_host.add_child(game)
	game.set_anchors_preset(Control.PRESET_TOP_LEFT)
	game.size = Vector2(720, 1280)
	var ready: bool = await _until(func() -> bool:
		return game.call("is_playing") and game.get("_board") != null and int(game.get("_fewest")) > 0)
	check(ready, "tower-stack: puzzle starts")
	if not ready:
		game.queue_free()
		return
	var capacity: Array[int] = [3, 2, 1]
	var goal: String = str(game.get("_goal"))
	var glowed: int = 0
	for i: int in 16:
		var state: Array = (game.get("_board") as Object).get("state")
		var moved: bool = false
		for from: int in 3:
			for to: int in 3:
				if moved or from == to or (state[from] as Array).is_empty() or (state[to] as Array).size() >= capacity[to]:
					continue
				var next: Array = [(state[0] as Array).duplicate(), (state[1] as Array).duplicate(), (state[2] as Array).duplicate()]
				(next[to] as Array).append((next[from] as Array).pop_back())
				if str(next) == goal:
					continue
				game.call("_move", from)
				game.call("_move", to)
				moved = true
		if int((game.get("_board") as Object).get("glow_pole")) != -1:
			glowed += 1
	check(glowed >= 2, "tower-stack: the glow keeps guiding (glowed after %d moves)" % glowed)
	check(int(game.get("_hints_shown")) == 1, "tower-stack: one hint per puzzle (got %d)" % int(game.get("_hints_shown")))
	var guide: HintGuide = game.get("_guide")
	check(guide != null, "tower-stack: Googi came with the hint")
	game.queue_free()


func test_googi_points_at_odd_one() -> void:
	GameState.set_flag("odd-one-out.demo-seen")
	var game: MiniGame = (load("res://scenes/games/odd_one_out/odd_one_out.tscn") as PackedScene).instantiate()
	_host.add_child(game)
	game.set_anchors_preset(Control.PRESET_TOP_LEFT)
	game.size = Vector2(720, 1280)
	var ready: bool = await _until(func() -> bool:
		return game.call("is_playing") and game.get("_odd") != null)
	check(ready, "odd-one-out: round starts")
	if not ready:
		game.queue_free()
		return
	var odd: PictureCard = game.get("_odd")
	var wrong: PictureCard = null
	for card: PictureCard in game.get("_cards"):
		if card != odd:
			wrong = card
			break
	_tap(wrong)
	check(game.get("_guide") == null, "no Googi after one wrong try")
	_tap(wrong)
	var guide: HintGuide = game.get("_guide")
	check(guide != null and guide.is_showing(), "Googi comes with the hint")
	if guide == null:
		game.queue_free()
		return
	check(guide.mouse_filter == Control.MOUSE_FILTER_IGNORE, "Googi never blocks taps")
	await _until(func() -> bool: return false, 1.6)  # let it hop in and settle
	var picture: TextureRect = guide.get_child(0)
	var target: Rect2 = odd.get_global_rect()
	var tip: Vector2 = picture.get_global_rect().position + Vector2(1.0 - 0.93 if picture.flip_h else 0.93, 0.41) * picture.size
	check(absf(tip.y - target.get_center().y) < 2.0, "fingertip level with the odd card")
	check(tip.x >= target.position.x - 20.0 and tip.x <= target.end.x + 20.0, "fingertip at the odd card's edge (tip %s, card %s)" % [tip, target])
	_tap(odd)
	await _until(func() -> bool: return not guide.is_showing(), 2.0)
	check(not guide.is_showing(), "Googi leaves when the odd one is found")
	game.queue_free()


func _open(path: String, id: String) -> MiniGame:
	GameState.set_flag(id + ".demo-seen")
	var game: MiniGame = (load(path) as PackedScene).instantiate()
	_host.add_child(game)
	game.set_anchors_preset(Control.PRESET_TOP_LEFT)
	game.size = Vector2(720, 1280)
	return game


## Wrong taps until the hint: Googi shows, points at the glowing choice, and leaves on the right tap.
func _choice_googi(path: String, id: String, is_right: Callable, wrongs: int) -> void:
	var game: MiniGame = _open(path, id)
	var ready: bool = await _until(func() -> bool:
		return game.call("is_playing") and (game.get("_choices") as Array).size() > 1)
	check(ready, "%s: choices appear" % id)
	if not ready:
		game.queue_free()
		return
	var wrong: PictureCard = null
	var right: PictureCard = null
	for card: PictureCard in game.get("_choices"):
		if is_right.call(game, card):
			right = card
		elif wrong == null:
			wrong = card
	for i: int in wrongs:
		_tap(wrong)
	var guide: HintGuide = game.get("_guide")
	check(guide != null and guide.is_showing(), "%s: Googi comes with the hint" % id)
	if guide != null:
		await _until(func() -> bool: return false, 1.6)  # let it hop in and settle
		var picture: TextureRect = guide.get_child(0)
		var own: String = HintGuide.buddy_of(id)
		check((picture.texture as AtlasTexture).atlas.resource_path == MonsterClips.sheet_path(own, MonsterClips.WAITING), "%s: the hint comes from its own %s" % [id, own])
		check(is_equal_approx(picture.size.x, game._screen.buddy.side()), "%s: as big as under the bars (%s, %s)" % [id, picture.size, game._screen.buddy.side()])
		check(is_zero_approx((game._screen.buddy.get_child(0) as Control).self_modulate.a), "%s: which it left, so there is only one" % id)
		var tip: Vector2 = picture.get_global_rect().position + Vector2(0.5, HintGuide.FEET_Y) * picture.size
		check(not picture.get_global_rect().intersects(wrong.get_global_rect()), "%s: it hides no other choice" % id)
		check(right.get_global_rect().grow(20.0).has_point(tip), "%s: it stands on the right choice" % id)
		_tap(right)
		await _until(func() -> bool: return not guide.is_showing(), 2.0)
		check(not guide.is_showing(), "%s: Googi leaves on the right answer" % id)
	game.queue_free()


func test_googi_whats_missing() -> void:
	await _choice_googi("res://scenes/games/whats_missing/whats_missing.tscn", "whats-missing",
		func(g: MiniGame, c: PictureCard) -> bool: return str(c.value) == str(g.get("_missing")), 1)


func test_googi_growing_pattern() -> void:
	await _choice_googi("res://scenes/games/growing_pattern/growing_pattern.tscn", "growing-pattern",
		func(g: MiniGame, c: PictureCard) -> bool: return int(c.value) == int(g.get("_answer_count")), 2)


func test_googi_garden_block() -> void:
	var game: MiniGame = _open("res://scenes/games/garden_row/garden_row.tscn", "garden-row")
	check(await _until(func() -> bool: return game.call("is_child_turn")), "garden-row: child's turn comes")
	var board: GardenBoard = GardenBoard.new(3, 3)
	game.set("_board", board)
	(game.get("_view") as GardenView).board = board
	board.place(Vector2i(0, 2), GardenBoard.FOX)
	board.place(Vector2i(1, 2), GardenBoard.FOX)
	board.place(Vector2i(0, 0), GardenBoard.CHILD)
	game.call("_offer_hint", game.get("_token"), game.get("_moves"))
	var guide: HintGuide = game.get("_guide")
	check(guide != null and guide.is_showing(), "garden-row: Googi points at the block")
	game.call("tap", Vector2i(2, 2))
	if guide != null:
		await _until(func() -> bool: return not guide.is_showing(), 2.0)
		check(not guide.is_showing(), "garden-row: Googi leaves when the child plants")
	game.queue_free()


func test_googi_cheers_on_summary() -> void:
	var game: MiniGame = _open("res://scenes/games/odd_one_out/odd_one_out.tscn", "odd-one-out")
	await _until(func() -> bool: return game.call("is_playing"))
	var play_again: Button = game.get("play_again_button")
	var googi: TextureRect = play_again.get_parent().get_node_or_null("Googi") as TextureRect
	check(googi != null and googi.texture != null and googi.texture.resource_path.ends_with("googi_cheering.png"), "Googi cheers on the summary panel")
	check(googi != null and googi.get_index() == 0, "Googi is above the buttons")
	game.queue_free()


func test_googi_thinks_with_quest_clue() -> void:
	var game: MiniGame = _open("res://scenes/games/quest/quest.tscn", "quest")
	var guide: HintGuide = HintGuide.new()
	game.add_child(guide)
	guide.think()
	var picture: TextureRect = guide.get_child(0)
	check(guide.is_showing() and picture.texture.resource_path.ends_with("googi_thinking.png"), "think() shows the thinking Googi")
	await _until(func() -> bool: return false, 0.6)
	check(picture.get_global_rect().end.y > guide.get_global_rect().end.y, "thinking Googi peeks up from the bottom edge")
	guide.leave()
	await _until(func() -> bool: return not guide.is_showing(), 2.0)
	check(not guide.is_showing(), "thinking Googi leaves")
	game.queue_free()


func test_each_area_has_its_cheering_buddy() -> void:
	var expected: Dictionary[String, String] = {
		"odd-one-out": "googi", "memory-challenge": "trilli", "stop-and-go": "zori", "animal-sorting": "kisi",
		"pattern-train": "nuki", "tower-stack": "boni", "quest": "googi",
	}
	for game_id: String in expected:
		var buddy: TextureRect = HintGuide.cheering_buddy(game_id, 220.0)
		var file: String = "%s_cheering.png" % expected[game_id]
		check(buddy != null and buddy.texture != null and buddy.texture.resource_path.ends_with(file), "%s cheers with %s" % [game_id, file])
		if buddy != null:
			buddy.free()
	for family: Dictionary in GameCatalog.FAMILIES:
		var id: String = str(family["id"])
		if HintGuide.BUDDIES.has(id):
			check(ResourceLoader.exists("res://assets/art/guide/%s_cheering.png" % HintGuide.BUDDIES[id]), "%s buddy picture exists" % id)
