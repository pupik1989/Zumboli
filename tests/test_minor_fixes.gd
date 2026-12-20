extends RefCounted
## The smaller review findings: the Lost Friends' rocket and party moments are star puzzles (nobody
## is left to find); the fox's last line is a statement; Quest mistakes are named per puzzle kind
## (each with a parent tip); the colour words are listed once; a tap goes to the nearest star; the
## story picker comes back every session; a session's result lists every story played.

var failures: Array[String] = []
var _host: Node


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func setup(host: Node) -> void:
	_host = host
	var player: String = str(GameState.active_player().get("playerId", ""))
	for id: String in StoryProgress.IDS:
		GameState.restart_story(player, id)
	GameState.set_flag("quest.demo-seen")


func teardown() -> void:
	var player: String = str(GameState.active_player().get("playerId", ""))
	for id: String in StoryProgress.IDS:
		GameState.restart_story(player, id)


func _until(test: Callable, seconds: float = 8.0) -> bool:
	var end: int = Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < end:
		if test.call():
			return true
		await _host.get_tree().process_frame
	return bool(test.call())


func test_last_friend_moments_are_stars() -> void:
	for moment: int in range(1, 9):
		check(QuestPuzzles.kind_for("friends", moment) == "hide", "friends moment %d hides a friend" % moment)
	check(QuestPuzzles.kind_for("friends", 9) == "stars", "the rocket moment is a star puzzle")
	check(QuestPuzzles.kind_for("friends", 10) == "stars", "the party moment is a star puzzle")
	check(QuestPuzzles.kind_for("stars", 10) == "stars" and QuestPuzzles.kind_for("village", 9) == "build", "other stories unchanged")


func test_garden_end_line_is_a_statement() -> void:
	check(not FileAccess.get_file_as_string("res://scenes/games/garden_row/garden_row.gd").contains("Again?"), "no unanswerable question")
	var before: String = TranslationServer.get_locale()
	TranslationServer.set_locale("he")
	check(Loc.t("Good game! Googi made a row.") != "Good game! Googi made a row.", "the new line is in Hebrew")
	TranslationServer.set_locale(before)


func test_quest_error_kinds() -> void:
	var kinds: Dictionary = {"hide": "wrongTry", "stars": "wrongStar", "build": "wrongPart"}
	for kind: String in kinds:
		check(QuestPuzzles.error_kind(kind) == kinds[kind], "%s mistakes are %s" % [kind, kinds[kind]])
		check(not WeeklySummary.mistake_text("quest", kinds[kind]).is_empty(), "a parent tip for %s" % kinds[kind])


func test_colour_words_once() -> void:
	var file: FileAccess = FileAccess.open("res://assets/i18n/strings.csv", FileAccess.READ)
	var counts: Dictionary = {}
	while not file.eof_reached():
		var row: PackedStringArray = file.get_csv_line()
		if row.size() > 0:
			counts[row[0]] = int(counts.get(row[0], 0)) + 1
	for word: String in ["red", "blue", "yellow", "green"]:
		check(int(counts.get(word, 0)) == 1, "%s listed %d times" % [word, int(counts.get(word, 0))])


func test_tap_goes_to_nearest_star() -> void:
	var view: PuzzleView = PuzzleView.new()
	view.size = Vector2(720, 900)
	_host.add_child(view)
	view.setup("stars", 1, {"kind": "stars", "points": [Vector2(0.45, 0.5), Vector2(0.55, 0.5)], "order": [1, 0],
		"labels": "numbers", "preview": false})
	var wrong: Array[int] = [0]
	view.wrong_try.connect(func() -> void: wrong[0] += 1)
	var sky: Rect2 = view.sky_rect()
	view.press(sky.position + Vector2(0.53, 0.5) * sky.size)
	check(wrong[0] == 0, "a tap nearer star 2 counts for star 2")
	view.queue_free()


func _quest() -> Control:
	var game: Control = (load("res://scenes/games/quest/quest.tscn") as PackedScene).instantiate()
	_host.add_child(game)
	game.set_anchors_preset(Control.PRESET_TOP_LEFT)
	game.size = Vector2(720, 1280)
	return game


func _start(game: Control, story_id: String) -> bool:
	if not await _until(func() -> bool: return game.call("is_picking")):
		return false
	game.call("choose_story", story_id)
	return await _until(func() -> bool:
		game.call("skip_scene")
		return game.call("has_puzzle"))


func test_picker_every_session() -> void:
	var game: Control = _quest()
	check(await _start(game, "village"), "a village puzzle shows")
	game.call("_start_session")
	check(await _until(func() -> bool: return game.call("is_picking")), "a new session asks for a story again")
	game.queue_free()


func test_result_lists_every_story() -> void:
	var game: Control = _quest()
	check(await _start(game, "village"), "a village puzzle shows")
	var result: GameResult = game.call("_make_result")
	check(result.extra.get("stories", []) == ["village"], "the stories played: %s" % [result.extra])
	game.queue_free()
