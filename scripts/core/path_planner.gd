class_name PathPlanner
extends RefCounted
## The Adventure path: an endless, winding trail of stops, one mini-game per stop. Pure, so it is
## easy to test. The games come in blocks (each game family once per block, shuffled with the child's
## own path seed; each family stop takes the family's next game in turn), so the path is always the
## same for that child and future stops can be drawn ahead.
## A new land (scenery) starts every LAND_LENGTH stops; every TREASURE_EVERY-th stop has a treasure.
##
## Parent "focus" (docs/matific-review.md, suggestion 4): a parent can ask for more of one game. The
## path keeps a list of changes, `focus` = [{"from": step, "game": id}] ("" = no focus), oldest first.
## From each change on, new blocks start: every block still has every game once, and the focus game
## a second time (never twice in a row). Stops before a change keep their games. With no changes the
## order is exactly the original one.

const LAND_LENGTH: int = 10
const TREASURE_EVERY: int = 5
## Scenery, as painted art ids (assets/art/path/, see Art.path_art): the tiling "ground", the
## "trail" strip, the "transition" strip that blends this land into the next one, the land's
## "icon" (on its sign) and the "decor" scattered beside the trail. The "low"/"high" ground and
## "trail_color" colours are used only if a picture is missing.
const LANDS: Array[Dictionary] = [
	{"name": "Meadow", "icon": "D-50_daisy", "ground": "D-01_meadow", "trail": "D-10_trail_dirt",
		"transition": "D-06a_meadow_to_forest",
		"low": Color(0.36, 0.66, 0.33), "high": Color(0.47, 0.75, 0.4), "trail_color": Color(0.78, 0.6, 0.38),
		"decor": ["D-50_daisy", "D-51_blossom_bush", "D-52_leafy_tree", "D-53_red_mushroom", "D-54_butterfly"]},
	{"name": "Forest", "icon": "D-55_pine_tree", "ground": "D-02_forest", "trail": "D-10_trail_dirt",
		"transition": "D-06b_forest_to_beach",
		"low": Color(0.18, 0.45, 0.26), "high": Color(0.25, 0.54, 0.3), "trail_color": Color(0.62, 0.45, 0.28),
		"decor": ["D-55_pine_tree", "D-52_leafy_tree", "D-57_brown_mushroom", "D-58_bear_cub", "D-59_owl_stump"]},
	{"name": "Beach", "icon": "D-60_palm_tree", "ground": "D-03_beach", "trail": "D-11_trail_sand",
		"transition": "D-06c_beach_to_snow",
		"low": Color(0.93, 0.82, 0.55), "high": Color(0.55, 0.8, 0.9), "trail_color": Color(0.85, 0.68, 0.45),
		"decor": ["D-60_palm_tree", "D-61_sea_shell", "D-62_crab", "D-63_wave_splash", "D-64_fish_rock_pool"]},
	{"name": "Snow", "icon": "D-65_snowman", "ground": "D-04_snow", "trail": "D-12_trail_snow",
		"transition": "D-06d_snow_to_space",
		"low": Color(0.82, 0.89, 0.96), "high": Color(0.9, 0.94, 1.0), "trail_color": Color(0.62, 0.72, 0.86),
		"decor": ["D-65_snowman", "D-66_snowflake", "D-67_snowy_pine", "D-68_penguin", "D-66_snowflake"]},
	{"name": "Space", "icon": "D-69_ringed_planet", "ground": "D-05_space", "trail": "D-13_trail_stardust",
		"transition": "D-06e_space_to_meadow",
		"low": Color(0.13, 0.12, 0.3), "high": Color(0.08, 0.07, 0.2), "trail_color": Color(0.5, 0.45, 0.8),
		"decor": ["D-69_ringed_planet", "D-70_star", "D-71_rocket", "D-72_earth", "D-70_star"]},
	# Lands added with the painted pages (D-100…). They have no tiles of their own: the small path
	# in the parent area borrows a near land's ground, trail and decor; "icon_code" is the Twemoji
	# picture on their sign (no painted sign picture yet).
	{"name": "Jungle", "icon": "", "icon_code": "1f99c", "ground": "D-02_forest", "trail": "D-10_trail_dirt",
		"transition": "D-06b_forest_to_beach",
		"low": Color(0.16, 0.5, 0.3), "high": Color(0.22, 0.6, 0.32), "trail_color": Color(0.62, 0.45, 0.28),
		"decor": ["D-52_leafy_tree", "D-60_palm_tree", "D-54_butterfly", "D-53_red_mushroom", "D-52_leafy_tree"]},
	{"name": "Desert", "icon": "", "icon_code": "1f335", "ground": "D-03_beach", "trail": "D-11_trail_sand",
		"transition": "D-06c_beach_to_snow",
		"low": Color(0.93, 0.78, 0.5), "high": Color(0.96, 0.84, 0.58), "trail_color": Color(0.85, 0.66, 0.42),
		"decor": ["D-60_palm_tree", "D-61_sea_shell", "D-60_palm_tree", "D-61_sea_shell", "D-62_crab"]},
	{"name": "Volcano", "icon": "", "icon_code": "1f30b", "ground": "D-03_beach", "trail": "D-11_trail_sand",
		"transition": "D-06c_beach_to_snow",
		"low": Color(0.45, 0.3, 0.25), "high": Color(0.55, 0.35, 0.28), "trail_color": Color(0.75, 0.55, 0.4),
		"decor": ["D-53_red_mushroom", "D-57_brown_mushroom", "D-53_red_mushroom", "D-70_star", "D-57_brown_mushroom"]},
	{"name": "Candy", "icon": "", "icon_code": "1f36d", "ground": "D-01_meadow", "trail": "D-10_trail_dirt",
		"transition": "D-06e_space_to_meadow",
		"low": Color(0.95, 0.7, 0.8), "high": Color(0.98, 0.8, 0.88), "trail_color": Color(0.85, 0.6, 0.45),
		"decor": ["D-51_blossom_bush", "D-50_daisy", "D-53_red_mushroom", "D-54_butterfly", "D-51_blossom_bush"]},
]


## The five games of the first app version, in their original order. Paths saved before game families
## keep these games for their stops before "familiesFrom" (see games()), so nothing a child already
## saw on the path changes.
const LEGACY_GAMES: Array[String] = ["space-focus", "stop-and-go", "animal-sorting", "memory-challenge", "pattern-train"]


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
	for family: Dictionary in GameCatalog.path_families(group):
		families.append(str(family["id"]))
	# A focus game the age group doesn't play (the group changed after it was chosen), or one that is
	# never on the path (Adventures), counts as none.
	var group_focus: Array = []
	for change: Variant in focus:
		if change is Dictionary:
			var copy: Dictionary = (change as Dictionary).duplicate()
			var focus_game: Dictionary = GameCatalog.find(str(copy.get("game", "")))
			if not focus_game.is_empty() and (not GameCatalog.allowed_for(focus_game, group) or not GameCatalog.on_path_game(focus_game)):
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


static func land_index(step: int) -> int:
	return floori(float(step) / LAND_LENGTH) % LANDS.size()


static func land_at(step: int) -> Dictionary:
	return LANDS[land_index(step)]


## True for the stop that has a treasure beside it (stops 5, 10, 15 … counting from 1).
static func is_treasure(step: int) -> bool:
	return (step + 1) % TREASURE_EVERY == 0


## Treasures found once `steps_done` stops are finished.
static func treasures_found(steps_done: int) -> int:
	return floori(float(steps_done) / TREASURE_EVERY)


## How far across a stop sits (the trail winds left and right around the middle).
static func trail_x(step: int, width: float) -> float:
	return width * 0.5 + sin(step * 0.9) * width * 0.28
