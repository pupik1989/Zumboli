class_name QuestPuzzles
extends RefCounted
## The Quest's three puzzle kinds, as data (QuestGame draws them over the story's scene):
## - "hide" (The Lost Friends): hiding places, each a kind (bush, rock...) and a colour, and spoken
##   clues that together fit exactly one place: "behind something red", "behind the rock", and on
##   higher levels two clues to combine, or "not behind a bush".
## - "stars" (The Star Seeds): star dots in the sky, tapped in order to draw a star picture. Labels:
##   numbers, then dots to count, then none (the picture is shown first, then hidden).
## - "build" (The Treehouse Village): an outline of slots (plank, post, roof, wheel) to fill from a few
##   parts; look-alikes are the right shape at the wrong size. On higher levels the right parts come
##   turned the wrong way and a tap turns them.

const KINDS: Array[String] = ["bush", "rock", "shell", "log", "basket"]
const COLORS: Array[String] = ["red", "blue", "yellow", "green"]
const SHAPES: Array[String] = ["plank", "post", "roof", "wheel"]
## The clue lines (English keys for Loc.t; "{word}" is the translated colour or place word).
const CLUE_COLOR: String = "It is hiding behind something {word}."
const CLUE_KIND: String = "It is hiding behind the {word}."
const CLUE_NOT_KIND: String = "It is not behind a {word}."
const LOOK_ALIKE_SIZE: float = 0.65


## The puzzle for a story's moment. The Lost Friends hides one friend per moment (1-8); its last two
## moments (the rocket, the moon party) have nobody left to find, so they are star puzzles.
static func kind_for(story_id: String, moment: int = 1) -> String:
	match story_id:
		"stars": return "stars"
		"village": return "build"
	return "stars" if moment > 8 else "hide"


## The mistake a wrong try counts as, per puzzle kind (each has its own parent tip).
static func error_kind(kind: String) -> String:
	match kind:
		"stars": return "wrongStar"
		"build": return "wrongPart"
	return "wrongTry"


## A new puzzle of `kind` for a level's fields (quest_config.tres).
static func make(kind: String, level: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	match kind:
		"stars": return _make_stars(int(level.get("stars", 3)), str(level.get("stars_labels", "numbers")), rng)
		"build": return _make_build(int(level.get("build_slots", 2)), int(level.get("build_alike", 1)),
			bool(level.get("build_turn", false)), rng)
	return _make_hide(int(level.get("hide_places", 2)), str(level.get("hide_clue", "simple")), rng)


## Whether `answer` solves the puzzle: hide, the place's index; stars, the tap order (star indexes);
## build, one choice index per slot.
static func solves(kind: String, puzzle: Dictionary, answer: Variant) -> bool:
	match kind:
		"hide":
			return (answer is int) and int(answer) == int(puzzle.get("answer", -1))
		"stars":
			if not answer is Array:
				return false
			var order: Array = puzzle.get("order", [])
			return (answer as Array).size() == order.size() and (answer as Array) == order
		"build":
			if not answer is Array:
				return false
			var slots: Array = puzzle.get("slots", [])
			var choices: Array = puzzle.get("choices", [])
			var used: Array = answer
			if used.size() != slots.size():
				return false
			for i: int in slots.size():
				var c: int = int(used[i])
				if c < 0 or c >= choices.size() or used.count(c) > 1 or not fits(slots[i], choices[c]):
					return false
			return true
	return false


## Whether a part fits a slot (the right shape at the full size; turning is done on screen).
static func fits(slot: Dictionary, part: Dictionary) -> bool:
	return str(part.get("shape", "")) == str(slot.get("shape", "")) and is_equal_approx(float(part.get("size", 1.0)), 1.0)


## The places that fit every clue (for checks: always exactly the answer).
static func fitting_places(puzzle: Dictionary) -> Array[int]:
	var out: Array[int] = []
	var places: Array = puzzle.get("places", [])
	for i: int in places.size():
		var ok: bool = true
		for rule: Dictionary in puzzle.get("rules", []):
			var place: Dictionary = places[i]
			match str(rule["type"]):
				"color": ok = ok and place["color"] == rule["value"]
				"kind": ok = ok and place["kind"] == rule["value"]
				"not_kind": ok = ok and place["kind"] != rule["value"]
		if ok:
			out.append(i)
	return out


## One right way to fill the slots (choice indexes, slot order).
static func build_answer(puzzle: Dictionary) -> Array[int]:
	var out: Array[int] = []
	var choices: Array = puzzle.get("choices", [])
	for slot: Dictionary in puzzle.get("slots", []):
		for c: int in choices.size():
			if not out.has(c) and fits(slot, choices[c]):
				out.append(c)
				break
	return out


# --- Hide -----------------------------------------------------------------------------------------

static func _make_hide(count: int, clue: String, rng: RandomNumberGenerator) -> Dictionary:
	count = maxi(2, count)
	var kinds: Array[String] = _shuffled(KINDS, rng)
	var colors: Array[String] = _shuffled(COLORS, rng)
	var answer_kind: String = kinds[0]
	var answer_color: String = colors[0]
	var places: Array[Dictionary] = [{"kind": answer_kind, "color": answer_color}]
	var rules: Array[Dictionary] = []
	match clue:
		"combine":
			# Same colour but another place, and the same place but another colour: both clues needed.
			rules = [{"type": "color", "value": answer_color}, {"type": "kind", "value": answer_kind}]
			places.append({"kind": kinds[1], "color": answer_color})
			if count >= 3:
				places.append({"kind": answer_kind, "color": colors[1]})
			while places.size() < count:
				places.append({"kind": kinds[2 + rng.randi() % (kinds.size() - 2)], "color": colors[1 + rng.randi() % (colors.size() - 1)]})
		"not":
			# Every other place is the same kind: "not behind a bush" leaves one.
			rules = [{"type": "not_kind", "value": kinds[1]}]
			while places.size() < count:
				places.append({"kind": kinds[1], "color": colors[rng.randi() % colors.size()]})
		"combine_not":
			# "Something red" (two are red) and "not behind a log" (the other red one is a log).
			rules = [{"type": "color", "value": answer_color}, {"type": "not_kind", "value": kinds[1]}]
			places.append({"kind": kinds[1], "color": answer_color})
			while places.size() < count:
				places.append({"kind": kinds[rng.randi() % kinds.size()], "color": colors[1 + rng.randi() % (colors.size() - 1)]})
		_:
			# One clue: the answer's colour, or its kind, belongs to it alone.
			if rng.randf() < 0.5:
				rules = [{"type": "color", "value": answer_color}]
				while places.size() < count:
					places.append({"kind": kinds[rng.randi() % kinds.size()], "color": colors[1 + rng.randi() % (colors.size() - 1)]})
			else:
				rules = [{"type": "kind", "value": answer_kind}]
				while places.size() < count:
					places.append({"kind": kinds[1 + rng.randi() % (kinds.size() - 1)], "color": colors[rng.randi() % colors.size()]})
	# Shuffle the places, keeping track of the answer.
	var order: Array[int] = []
	for i: int in places.size():
		order.append(i)
	_shuffle_ints(order, rng)
	var shuffled: Array[Dictionary] = []
	var answer: int = 0
	for i: int in order.size():
		shuffled.append(places[order[i]])
		if order[i] == 0:
			answer = i
	var clues: Array[Dictionary] = []
	for rule: Dictionary in rules:
		var text: String = CLUE_COLOR if rule["type"] == "color" else (CLUE_KIND if rule["type"] == "kind" else CLUE_NOT_KIND)
		clues.append({"text": text, "word": rule["value"]})
	return {"kind": "hide", "places": shuffled, "answer": answer, "rules": rules, "clues": clues}


# --- Stars ----------------------------------------------------------------------------------------

## Stars around a loose ring (the picture's outline), tapped going round.
static func _make_stars(count: int, labels: String, rng: RandomNumberGenerator) -> Dictionary:
	count = maxi(2, count)
	var start: float = rng.randf() * TAU
	var turn: float = 1.0 if rng.randf() < 0.5 else -1.0
	var points: Array[Vector2] = []
	for i: int in count:
		var angle: float = start + turn * TAU * float(i) / float(count) + rng.randf_range(-0.12, 0.12)
		var radius: float = rng.randf_range(0.3, 0.38)
		points.append(Vector2(0.5, 0.5) + Vector2(cos(angle), sin(angle)) * radius)
	# Shown in a shuffled list, so the labels (not the list) give the order.
	var index: Array[int] = []
	for i: int in count:
		index.append(i)
	_shuffle_ints(index, rng)
	var shown: Array[Vector2] = []
	var order: Array[int] = []
	order.resize(count)
	for i: int in count:
		shown.append(points[index[i]])
		order[index[i]] = i
	return {"kind": "stars", "points": shown, "order": order, "labels": "none" if labels == "preview" else labels,
		"preview": labels == "preview"}


# --- Build ----------------------------------------------------------------------------------------

static func _make_build(count: int, alike: int, turn: bool, rng: RandomNumberGenerator) -> Dictionary:
	var shapes: Array[String] = _shuffled(SHAPES, rng)
	var slots: Array[Dictionary] = []
	for i: int in clampi(count, 1, SHAPES.size()):
		slots.append({"shape": shapes[i], "turn": 90 if turn and rng.randf() < 0.5 else 0})
	var choices: Array[Dictionary] = []
	for slot: Dictionary in slots:
		# On turning levels the right part comes turned the other way.
		choices.append({"shape": slot["shape"], "size": 1.0, "turn": (int(slot["turn"]) + 90) % 180 if turn else int(slot["turn"])})
	for i: int in maxi(1, alike):
		var like: Dictionary = slots[i % slots.size()]
		choices.append({"shape": like["shape"], "size": LOOK_ALIKE_SIZE, "turn": int(like["turn"])})
	var shuffled: Array[Dictionary] = []
	var index: Array[int] = []
	for i: int in choices.size():
		index.append(i)
	_shuffle_ints(index, rng)
	for i: int in index:
		shuffled.append(choices[i])
	return {"kind": "build", "slots": slots, "choices": shuffled, "turning": turn}


# --- Helpers --------------------------------------------------------------------------------------

static func _shuffled(items: Array[String], rng: RandomNumberGenerator) -> Array[String]:
	var out: Array[String] = items.duplicate()
	for i: int in range(out.size() - 1, 0, -1):
		var j: int = rng.randi() % (i + 1)
		var keep: String = out[i]
		out[i] = out[j]
		out[j] = keep
	return out


static func _shuffle_ints(items: Array[int], rng: RandomNumberGenerator) -> void:
	for i: int in range(items.size() - 1, 0, -1):
		var j: int = rng.randi() % (i + 1)
		var keep: int = items[i]
		items[i] = items[j]
		items[j] = keep
