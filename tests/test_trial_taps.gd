extends RefCounted
## A trial is settled by its finishing tap: a stray tap while the right answer still animates never
## changes the saved result. Each game is played with real taps (pushed through the viewport), then
## saved as "stopped early" and read back. Every test puts the active child's data back as it was.

const _SCREEN: Vector2 = Vector2(720, 1280)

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


## The game in the tree, silent, past its demo, once `ready` says the child may answer.
func _open(game_id: String, ready: Callable) -> MiniGame:
	GameState.set_flag(game_id + ".demo-seen")
	var game: MiniGame = (load(str(GameCatalog.find(game_id)["scene"])) as PackedScene).instantiate()
	var quiet: GameConfig = game._game_config().duplicate() as GameConfig
	quiet.sound_enabled = false
	quiet.speak_prompts = false
	game.set("config", quiet)
	_host.add_child(game)
	game.set_anchors_preset(Control.PRESET_TOP_LEFT)
	game.size = _SCREEN
	check(await _until(func() -> bool: return ready.call(game)), "%s: a trial starts" % game_id)
	await _seconds(0.5)  # let the pictures pop in to their full size
	return game


func _until(test: Callable, seconds: float = 15.0) -> bool:
	var end: int = Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < end:
		if test.call():
			return true
		await _host.get_tree().process_frame
	return bool(test.call())


func _seconds(seconds: float) -> void:
	await _host.get_tree().create_timer(seconds).timeout


## A finger down and up in the middle of `target`.
func _tap(target: Control) -> void:
	var at: Vector2 = target.get_global_rect().get_center()
	for down: bool in [true, false]:
		var event: InputEventMouseButton = InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		event.position = at
		event.global_position = at
		_host.get_viewport().push_input(event, true)


## The newest saved result of the game, saved now as stopped early (null if nothing counted yet).
func _saved_result(game: MiniGame) -> GameResult:
	game.save_unfinished()
	var all: Array[GameResult] = GameResult.list_from(GameState.results_for(_id, game.game_id))
	return all[-1] if not all.is_empty() else null


## Waits until the trial is counted, then checks it was saved as right (or wrong), with `errors`.
func _check_saved(game: MiniGame, right: bool, errors: Dictionary = {}) -> void:
	check(await _until(func() -> bool: return int(game.call("_counted_trials")) > 0, 6.0), "%s: the trial is counted" % game.game_id)
	var result: GameResult = _saved_result(game)
	check(result != null, "%s: a result is saved" % game.game_id)
	if result == null:
		return
	check(result.correct_answers == (1 if right else 0) and result.incorrect_answers == (0 if right else 1),
		"%s: saved as %s (right %d, wrong %d)" % [game.game_id, "right" if right else "wrong", result.correct_answers, result.incorrect_answers])
	check(Dictionary(result.error_types) == errors, "%s: wrong tries saved: %s" % [game.game_id, result.error_types])


func _choices_ready(list: String) -> Callable:
	return func(game: MiniGame) -> bool: return game.call("is_playing") and (game.get(list) as Array).size() > 1


## The first card in `list` that is (or is not) the answer.
func _card(game: MiniGame, list: String, is_answer: Callable, wanted: bool) -> PictureCard:
	for card: PictureCard in game.get(list):
		if bool(is_answer.call(game, card)) == wanted:
			return card
	return null


func _choice_game(game_id: String, list: String, is_answer: Callable) -> void:
	var game: MiniGame = await _open(game_id, _choices_ready(list))
	var wrong: PictureCard = _card(game, list, is_answer, false)
	_tap(_card(game, list, is_answer, true))
	var tapped_ms: int = Time.get_ticks_msec()
	var help: Button = game.get("_help_button")
	check(help.disabled, "%s: \"?\" is dimmed once settled" % game_id)
	await _seconds(0.1)
	_tap(wrong)
	await _until(func() -> bool: return int(game.call("_counted_trials")) > 0, 6.0)
	var animation_ms: float = float(Time.get_ticks_msec() - tapped_ms)
	await _check_saved(game, true)
	var result: GameResult = _saved_result(game)
	if result != null:
		var since_start_ms: float = result.duration_seconds * 1000.0
		check(result.average_reaction_time_ms <= since_start_ms - animation_ms + 60.0,
			"%s: the response time stops at the tap (%.0f ms of %.0f, animation %.0f)" % [game_id, result.average_reaction_time_ms, since_start_ms, animation_ms])
	game.queue_free()


func test_odd_one_out() -> void:
	await _choice_game("odd-one-out", "_cards", func(_g: MiniGame, c: PictureCard) -> bool: return bool(c.value))


func test_whats_missing() -> void:
	await _choice_game("whats-missing", "_choices", func(g: MiniGame, c: PictureCard) -> bool: return str(c.value) == str(g.get("_missing")))


func test_growing_pattern() -> void:
	await _choice_game("growing-pattern", "_choices", func(g: MiniGame, c: PictureCard) -> bool: return int(c.value) == int(g.get("_answer_count")))


## A wrong try first still counts as wrong (the taps really reach the cards).
func test_wrong_try_is_still_wrong() -> void:
	var is_odd: Callable = func(_g: MiniGame, c: PictureCard) -> bool: return bool(c.value)
	var game: MiniGame = await _open("odd-one-out", _choices_ready("_cards"))
	_tap(_card(game, "_cards", is_odd, false))
	_tap(_card(game, "_cards", is_odd, true))
	await _check_saved(game, false, {"sameAsOthers": 1})
	game.queue_free()


func test_mirror_picture() -> void:
	var game: MiniGame = await _open("mirror-picture", _choices_ready("_cells"))
	var targets: Array = (game.get("_targets") as Array).duplicate()
	var other: PictureCard = null
	for cell: PictureCard in game.get("_cells"):
		if cell.tappable and not targets.has(int(cell.value)):
			other = cell
	for target: int in targets:
		_tap((game.get("_cells") as Array)[target])
	await _seconds(0.1)
	check(other != null, "mirror-picture: a square to leave empty")
	if other != null:
		_tap(other)
	await _check_saved(game, true)
	game.queue_free()


func test_spot_difference() -> void:
	var game: MiniGame = await _open("spot-difference", _choices_ready("_things"))
	var same: PictureCard = null
	var different: Array[PictureCard] = []
	for thing: Dictionary in game.get("_things"):
		if str(thing["diff"]).is_empty():
			same = thing["top"]
		else:
			different.append(thing["top"])
	for card: PictureCard in different:
		_tap(card)
	await _seconds(0.1)
	_tap(same)
	_tap(same)
	await _check_saved(game, true)
	game.queue_free()


func test_picture_pairs() -> void:
	var game: MiniGame = await _open("picture-pairs", _choices_ready("_cards"))
	var by_value: Dictionary[int, Array] = {}
	for card: PictureCard in game.get("_cards"):
		by_value.get_or_add(int(card.value), []).append(card)
	for pair: Array in by_value.values():
		_tap(pair[0])
		_tap(pair[1])
	check((game.get("_help_button") as Button).disabled, "picture-pairs: \"?\" is dimmed once settled")
	_tap((game.get("_cards") as Array)[0])
	await _check_saved(game, true)
	game.queue_free()


func test_animal_sorting() -> void:
	var game: MiniGame = await _open("animal-sorting", func(g: MiniGame) -> bool: return g.get("_current") != null)
	var spots: Array = game.get("_baskets")
	var right: int = (game.get("_current") as SortItemView).category_index
	_tap(spots[right])
	await _seconds(0.1)
	_tap(spots[(right + 1) % spots.size()])
	await _check_saved(game, true)
	game.queue_free()


func test_pattern_train() -> void:
	var game: MiniGame = await _open("pattern-train", func(g: MiniGame) -> bool: return (g.get("_cards") as Array).size() > 1)
	var right: SortItemView = null
	var wrong: SortItemView = null
	for card: SortItemView in game.get("_cards"):
		if card.item == (game.get("_puzzle") as Dictionary)["answer"]:
			right = card
		else:
			wrong = card
	_tap(right)
	await _seconds(0.1)
	_tap(wrong)
	await _check_saved(game, true)
	game.queue_free()


## The hint shows again at every further wrong try, but a trial's hints are saved as one.
func test_animal_sorting_saves_one_hint_per_card() -> void:
	var game: MiniGame = await _open("animal-sorting", func(g: MiniGame) -> bool: return g.get("_current") != null)
	var spots: Array = game.get("_baskets")
	var right: int = (game.get("_current") as SortItemView).category_index
	for i: int in 4:
		_tap(spots[(right + 1) % spots.size()])
		await _seconds(0.1)
	_check_one_hint(game, 4)
	game.queue_free()


func test_pattern_train_saves_one_hint_per_train() -> void:
	var game: MiniGame = await _open("pattern-train", func(g: MiniGame) -> bool: return (g.get("_cards") as Array).size() > 1)
	for i: int in 4:
		for card: SortItemView in game.get("_cards"):
			if card.item != (game.get("_puzzle") as Dictionary)["answer"]:
				_tap(card)
				break
		await _seconds(0.6)  # the card settles back in its place
	_check_one_hint(game, 4)
	game.queue_free()


func _check_one_hint(game: MiniGame, wrong_tries: int) -> void:
	var result: GameResult = _saved_result(game)
	check(result != null, "%s: a result is saved" % game.game_id)
	if result == null:
		return
	var errors: int = 0
	for kind: Variant in result.error_types:
		errors += int(result.error_types[kind])
	check(errors == wrong_tries, "%s: every wrong try is saved (%d)" % [game.game_id, errors])
	check(result.incorrect_answers == 1 and result.correct_answers == 0, "%s: the first try is scored once" % game.game_id)
	check(result.hints_shown == 1, "%s: one hint for the trial (%d)" % [game.game_id, result.hints_shown])


# --- Switch Sort: dragging the card ---------------------------------------------------------------

func _mouse_button(at: Vector2, down: bool) -> void:
	var event: InputEventMouseButton = InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = down
	event.position = at
	event.global_position = at
	_host.get_viewport().push_input(event, true)


## A finger drag from the middle of `card` to `to` (global), in small steps, let go at the end.
func _drag(card: Control, to: Vector2) -> void:
	var from: Vector2 = card.get_global_rect().get_center()
	_mouse_button(from, true)
	for i: int in 10:
		var motion: InputEventMouseMotion = InputEventMouseMotion.new()
		motion.button_mask = MOUSE_BUTTON_MASK_LEFT
		motion.position = from.lerp(to, float(i + 1) / 10.0)
		motion.global_position = motion.position
		_host.get_viewport().push_input(motion, true)
		await _host.get_tree().process_frame
	_mouse_button(to, false)


func _open_switch_sort() -> MiniGame:
	return await _open("switch-sort", func(g: MiniGame) -> bool: return g.get("_card") != null and g.call("is_playing"))


func _spot_center(game: MiniGame, index: int) -> Vector2:
	var spot: PictureCard = (game.get("_baskets") as Array)[index]
	return spot.global_position + spot.spot_rect().get_center()


func test_switch_sort_card_dragged_to_the_right_spot() -> void:
	var game: MiniGame = await _open_switch_sort()
	var card: PictureCard = game.get("_card")
	var target: Vector2 = _spot_center(game, int(game.get("_right_basket")))
	await _drag(card, target)
	await _seconds(0.32)
	check(is_instance_valid(card) and card.get_global_rect().get_center().distance_to(target) < 12.0, "the card lands in the middle of the spot")
	await _check_saved(game, true)
	game.queue_free()


func test_switch_sort_card_dragged_to_the_wrong_spot() -> void:
	var game: MiniGame = await _open_switch_sort()
	await _drag(game.get("_card") as Control, _spot_center(game, 1 - int(game.get("_right_basket"))))
	await _check_saved(game, false, {"sortedByShape": 1} if game.get("_rule") == "color" else {"sortedByColor": 1})
	game.queue_free()


func test_switch_sort_card_dropped_in_the_open_goes_home() -> void:
	var game: MiniGame = await _open_switch_sort()
	var card: PictureCard = game.get("_card")
	var home: Vector2 = card.position
	var from: Vector2 = card.get_global_rect().get_center()
	_mouse_button(from, true)
	var motion: InputEventMouseMotion = InputEventMouseMotion.new()
	motion.button_mask = MOUSE_BUTTON_MASK_LEFT
	motion.position = from + Vector2(150, 40)
	motion.global_position = motion.position
	_host.get_viewport().push_input(motion, true)
	check(card.position.distance_to(home + Vector2(150, 40)) < 3.0, "the card follows the finger (moved %s)" % (card.position - home))
	_mouse_button(motion.position, false)
	await _seconds(0.5)
	check(game.get("_card") == card and game.call("is_playing"), "the same card still waits for an answer")
	check(card.position.distance_to(home) < 1.0, "the card is back home")
	check(int(game.call("_counted_trials")) == 0, "nothing was counted")
	# Tapping a spot still works.
	_tap((game.get("_baskets") as Array)[int(game.get("_right_basket"))] as Control)
	await _check_saved(game, true)
	game.queue_free()


func test_switch_sort_demo_drags_the_card() -> void:
	var game: MiniGame = await _open_switch_sort()
	var played: PictureCard = game.get("_card")
	game.call("_on_help_pressed")
	check(await _until(func() -> bool: return game.get("_card") != null and game.get("_card") != played), "the demo deals a card")
	var card: PictureCard = game.get("_card")
	var target: Vector2 = _spot_center(game, int(game.get("_right_basket")))
	var closest: float = INF
	var end: int = Time.get_ticks_msec() + 8000
	while is_instance_valid(card) and game.get("_card") == card and Time.get_ticks_msec() < end:
		closest = minf(closest, card.get_global_rect().get_center().distance_to(target))
		await _host.get_tree().process_frame
	check(closest < 30.0, "the finger carries the card to its spot (closest %.0f px)" % closest)
	check(await _until(func() -> bool: return game.call("is_playing"), 20.0), "play goes on after the demo")
	game.queue_free()
