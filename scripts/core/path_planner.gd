class_name PathPlanner
extends RefCounted
## The Adventure path: an endless, winding trail of stops, one mini-game per stop. Pure, so it is
## easy to test. The games come in blocks (each game family once per block, shuffled with the child's
## own path seed; each family stop takes the family's next game in turn), so the path is always the
## same for that child and future stops can be drawn ahead.
##
## Parent "focus" (docs/matific-review.md, suggestion 4): a parent can ask for more of one game. The
## path keeps a list of changes, `focus` = [{"from": step, "game": id}] ("" = no focus), oldest first.
## From each change on, new blocks start: every block still has every game once, and the focus game
## a second time (never twice in a row). Stops before a change keep their games. With no changes the
## order is exactly the original one.

## The five games of the first app version, in their original order. Paths saved before game families
## keep these games for their stops before "familiesFrom" (see games()), so nothing a child already
## saw on the path changes. Picture Pairs stands in for Memory Challenge, which the app no longer has;
## it takes the same place in the list, so the other games keep their stops.
const LEGACY_GAMES: Array[String] = ["space-focus", "stop-and-go", "animal-sorting", "picture-pairs", "pattern-train"]


## The game at a stop (step 0 is the first stop). See games().
static func game_at(step: int, path_seed: int, focus: Array = [], group: String = "", families_from: int = 0) -> String:
	return games(step + 1, path_seed, focus, group, families_from)[step]


## The games of the first `count` stops.
## From `families_from` on, each block of stops is a shuffle of the game *families* the age group
## plays (plus the focus game once more while a focus is on), and each family stop gets the family's
## next game in turn (the order starts at a different game for each child). Before `families_from`
## (paths saved before families existed) blocks are shuffles of the LEGACY_GAMES, as they always were.
## A block never starts with the game that ended the one before (no game twice in a row).
static func games(count: int, path_seed: int, focus: Array = [], group: String = "", families_from: int = 0) -> Array[String]:
	var out: Array[String] = []
	if families_from > 0:
		out = _games_of(LEGACY_GAMES, mini(count, families_from), path_seed, focus)
	if count <= families_from:
		return out
	var families: Array[String] = []
	for family: Dictionary in GameCatalog.families_for(group):
		families.append(str(family["id"]))
	# A focus game the age group doesn't play (the group changed after it was chosen) counts
	# as none.
	var group_focus: Array = []
	for change: Variant in focus:
		if change is Dictionary:
			var copy: Dictionary = (change as Dictionary).duplicate()
			var focus_game: Dictionary = GameCatalog.find(str(copy.get("game", "")))
			if not focus_game.is_empty() and not GameCatalog.allowed_for(focus_game, group):
				copy["game"] = ""
			group_focus.append(copy)
	# One slot past the end, so a stop's game never depends on how many stops were asked for.
	var slots: Array[String] = _games_of(families, count + 1, path_seed, group_focus)
	var turns: Dictionary[String, int] = {}
	for step: int in count:
		var slot: String = slots[step]
		if GameCatalog.find_family(slot).is_empty():
			if step >= families_from:
				out.append(slot)
			continue
		var forms: Array[Dictionary] = GameCatalog.family_games(slot, group)
		var turn: int = turns.get(slot, 0)
		turns[slot] = turn + 1
		if step < families_from:
			continue
		var first: int = absi(hash([path_seed, slot])) % forms.size()
		var game_id: String = str(forms[(first + turn) % forms.size()]["id"])
		var before: String = out[step - 1] if step > 0 else ""
		var after: String = slots[step + 1]
		var tries: int = 1
		while (game_id == before or game_id == after) and tries < forms.size():
			game_id = str(forms[(first + turn + tries) % forms.size()]["id"])
			tries += 1
		out.append(game_id)
	return out


## Blocks of `ids` (each once per block, shuffled with the child's seed), the focus game added once
## more per block while a focus is on.
static func _games_of(ids: Array[String], count: int, path_seed: int, focus: Array) -> Array[String]:
	var out: Array[String] = []
	var parts: Array[Dictionary] = focus_parts(focus)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	for k: int in parts.size():
		var start: int = int(parts[k]["from"])
		var end: int = int(parts[k + 1]["from"]) if k + 1 < parts.size() else count
		end = mini(end, count)
		if start >= end:
			continue
		var game_id: String = str(parts[k]["game"])
		var block: int = 0
		while out.size() < end:
			# The first part with no focus keeps the original seeds, so unchanged paths stay the same.
			rng.seed = hash([path_seed, block]) if k == 0 and game_id.is_empty() else hash([path_seed, start, block])
			var previous: String = out[out.size() - 1] if not out.is_empty() else ""
			out.append_array(_block(rng, ids, game_id, previous))
			block += 1
		out.resize(end)
	return out


## The path split into parts with one focus each, oldest first, always starting with step 0. Changes
## for an unknown game count as no focus; a later change at the same step replaces an earlier one.
static func focus_parts(focus: Array) -> Array[Dictionary]:
	var parts: Array[Dictionary] = [{"from": 0, "game": ""}]
	for change: Variant in focus:
		if not change is Dictionary:
			continue
		var from: int = maxi(0, int((change as Dictionary).get("from", 0)))
		var game_id: String = str((change as Dictionary).get("game", ""))
		if GameCatalog.find(game_id).is_empty():
			game_id = ""
		if from < int(parts[parts.size() - 1]["from"]):
			continue
		if from == int(parts[parts.size() - 1]["from"]):
			parts[parts.size() - 1]["game"] = game_id
		else:
			parts.append({"from": from, "game": game_id})
	return parts


## The game a parent asked for more of now, or "".
static func current_focus(focus: Array) -> String:
	var parts: Array[Dictionary] = focus_parts(focus)
	return str(parts[parts.size() - 1]["game"])


## One block: every id once in a shuffled order, plus `focus_game` once more (not next to itself),
## never starting with `previous`.
static func _block(rng: RandomNumberGenerator, all_ids: Array[String], focus_game: String, previous: String) -> Array[String]:
	var ids: Array[String] = all_ids.duplicate()
	for i: int in range(ids.size() - 1, 0, -1):
		var j: int = rng.randi_range(0, i)
		var swap: String = ids[i]
		ids[i] = ids[j]
		ids[j] = swap
	if focus_game.is_empty():
		if ids.size() > 1 and not previous.is_empty() and ids[0] == previous:
			ids[0] = ids[1]
			ids[1] = previous
		return ids
	var at: int = ids.find(focus_game)
	var spots: Array[int] = []
	for spot: int in ids.size() + 1:
		# Inserting before index `spot`; at `at` or `at + 1` it would sit next to the other copy.
		if spot == at or spot == at + 1 or (spot == 0 and previous == focus_game):
			continue
		spots.append(spot)
	ids.insert(spots[rng.randi_range(0, spots.size() - 1)], focus_game)
	if not previous.is_empty() and ids[0] == previous:
		for j: int in range(1, ids.size()):
			_swap(ids, 0, j)
			if ids[0] != previous and not _has_repeat(ids):
				break
			_swap(ids, 0, j)
	return ids


static func _swap(ids: Array[String], a: int, b: int) -> void:
	var keep: String = ids[a]
	ids[a] = ids[b]
	ids[b] = keep


static func _has_repeat(ids: Array[String]) -> bool:
	for i: int in range(1, ids.size()):
		if ids[i] == ids[i - 1]:
			return true
	return false
