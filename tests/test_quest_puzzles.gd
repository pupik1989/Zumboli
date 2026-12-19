extends RefCounted
## The Quest's puzzles (QuestPuzzles): hiding-place clues point to exactly one place, stars are joined
## in one order, and every build can be made from its choices.

var failures: Array[String] = []


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func _levels() -> Array[Dictionary]:
	var config: RoundGameConfig = load("res://scenes/games/quest/quest_config.tres")
	return config.levels


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


func test_kind_for() -> void:
	check(QuestPuzzles.kind_for("friends") == "hide", "friends hide")
	check(QuestPuzzles.kind_for("stars") == "stars", "stars stars")
	check(QuestPuzzles.kind_for("village") == "build", "village build")


func test_hide_clues_unique() -> void:
	var levels: Array[Dictionary] = _levels()
	for index: int in levels.size():
		for i: int in 50:
			var p: Dictionary = QuestPuzzles.make("hide", levels[index], _rng(i))
			var fitting: Array[int] = QuestPuzzles.fitting_places(p)
			check(fitting == [int(p["answer"])], "level %d seed %d: clues fit only the answer (%s)" % [index + 1, i, str(fitting)])
			check(QuestPuzzles.solves("hide", p, p["answer"]), "level %d: answer solves" % (index + 1))
			check(not (p["clues"] as Array).is_empty(), "level %d: has clues" % (index + 1))


func test_hide_counts() -> void:
	var levels: Array[Dictionary] = _levels()
	check((QuestPuzzles.make("hide", levels[0], _rng(1))["places"] as Array).size() == 2, "level 1: 2 places")
	check((QuestPuzzles.make("hide", levels[7], _rng(1))["places"] as Array).size() == 5, "level 8: 5 places")


func test_stars_order() -> void:
	var levels: Array[Dictionary] = _levels()
	for index: int in levels.size():
		var p: Dictionary = QuestPuzzles.make("stars", levels[index], _rng(index))
		var order: Array[int] = []
		order.assign(p["order"])
		check(order.size() == int(levels[index]["stars"]), "level %d: star count" % (index + 1))
		check(QuestPuzzles.solves("stars", p, order), "level %d: the order solves" % (index + 1))
		var backwards: Array[int] = order.duplicate()
		backwards.reverse()
		check(not QuestPuzzles.solves("stars", p, backwards), "level %d: reversed does not" % (index + 1))
		var points: Array = p["points"]
		for a: int in points.size():
			var pa: Vector2 = points[a]
			check(pa.x >= 0.08 and pa.x <= 0.92 and pa.y >= 0.08 and pa.y <= 0.92, "level %d: star inside" % (index + 1))
			for b: int in range(a + 1, points.size()):
				check(pa.distance_to(points[b]) >= 0.12, "level %d: stars apart" % (index + 1))


func test_build_solvable() -> void:
	var levels: Array[Dictionary] = _levels()
	for index: int in levels.size():
		var p: Dictionary = QuestPuzzles.make("build", levels[index], _rng(index))
		var slots: Array = p["slots"]
		var choices: Array = p["choices"]
		check(slots.size() == int(levels[index]["build_slots"]), "level %d: slot count" % (index + 1))
		var answer: Array[int] = QuestPuzzles.build_answer(p)
		check(answer.size() == slots.size() and QuestPuzzles.solves("build", p, answer), "level %d: an answer exists" % (index + 1))
		var alike: int = -1
		for c: int in choices.size():
			if not answer.has(c):
				alike = c
		check(alike >= 0, "level %d: has a look-alike" % (index + 1))
		if alike >= 0:
			var wrong: Array[int] = answer.duplicate()
			wrong[0] = alike
			check(not QuestPuzzles.solves("build", p, wrong), "level %d: a look-alike fails" % (index + 1))
