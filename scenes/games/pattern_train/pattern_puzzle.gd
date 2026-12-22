class_name PatternPuzzle
extends RefCounted
## Builds one Pattern Train puzzle from a level. Pure (only the given random generator), so it can be
## tested on its own.
##
## The train shows the level's unit repeated ("AB" → A B A B A), starting at a random place in the
## unit so the answer isn't always the same letter, with one wagon left empty. Each letter gets a
## picture from a different category of the level's set. The cards to choose from are the pattern's
## own pictures (the right one among them), then pictures that aren't in the pattern.

## Builds a puzzle from a level's fields (see PatternConfig): {"sequence": Array[SortItem] (the gap's picture included), "gap": int,
## "answer": SortItem, "choices": Array[SortItem], "pattern_items": Array[SortItem]}.
static func make(level: Dictionary, rng: RandomNumberGenerator, max_wagons: int) -> Dictionary:
	var unit: String = level["unit"]
	var item_set: CategorySet = level["item_set"]
	var choice_count: int = int(level["choices"])
	var letters: Array[String] = []
	for letter: String in unit:
		if not letters.has(letter):
			letters.append(letter)
	# One picture per letter, from different categories; extra (not-in-pattern) pictures from the rest.
	var categories: Array = item_set.categories.duplicate()
	_shuffle(categories, rng)
	var picks: Array[SortItem] = []
	var needed: int = maxi(letters.size(), choice_count)
	for i: int in needed:
		var category: SortCategory = categories[i % categories.size()]
		var pool: Array = category.items.duplicate()
		_shuffle(pool, rng)
		for item: Variant in pool:
			if not picks.has(item):
				picks.append(item as SortItem)
				break
	var by_letter: Dictionary[String, SortItem] = {}
	for i: int in letters.size():
		by_letter[letters[i]] = picks[i]

	var length: int = unit.length()
	var wagons: int = mini(max_wagons, 2 * length + 1)
	wagons = maxi(length + 2, wagons - rng.randi_range(0, 1))
	var offset: int = rng.randi_range(0, length - 1)
	var sequence: Array[SortItem] = []
	for i: int in wagons:
		sequence.append(by_letter[unit[(offset + i) % length]])
	# A gap in the middle always has at least one whole unit before it.
	var gap: int = wagons - 1 if bool(level["gap_at_end"]) else rng.randi_range(length, wagons - 2)

	var pattern_items: Array[SortItem] = []
	for letter: String in letters:
		pattern_items.append(by_letter[letter])
	var answer: SortItem = sequence[gap]
	var choices: Array[SortItem] = [answer]
	for item: SortItem in pattern_items + picks.slice(letters.size()):
		if choices.size() >= choice_count:
			break
		if not choices.has(item):
			choices.append(item)
	_shuffle(choices, rng)
	return {"sequence": sequence, "gap": gap, "answer": answer, "choices": choices, "pattern_items": pattern_items}


## The kind of a wrong choice, saved in the result's errorTypes: "repeatedLast" (the picture just
## before the empty wagon again), "wrongFromPattern" (another picture of the pattern) or "notInPattern".
static func mistake_kind(puzzle: Dictionary, chosen: SortItem) -> String:
	var pattern_items: Array[SortItem] = puzzle["pattern_items"]
	if not pattern_items.has(chosen):
		return "notInPattern"
	var gap: int = int(puzzle["gap"])
	var sequence: Array[SortItem] = puzzle["sequence"]
	if gap > 0 and sequence[gap - 1] == chosen:
		return "repeatedLast"
	return "wrongFromPattern"


## Index of a picture's letter in the pattern (0 = A), for its note; -1 if it isn't in the pattern.
static func letter_index(puzzle: Dictionary, item: SortItem) -> int:
	var pattern_items: Array[SortItem] = puzzle["pattern_items"]
	return pattern_items.find(item)


static func _shuffle(values: Array, rng: RandomNumberGenerator) -> void:
	for i: int in range(values.size() - 1, 0, -1):
		var j: int = rng.randi_range(0, i)
		var swap: Variant = values[i]
		values[i] = values[j]
		values[j] = swap
