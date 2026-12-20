class_name GameCatalog
extends RefCounted
## The list of mini-games, shared by the main menu and the parent area.
## "icon" is the picture key (a painted C-.. picture, see AvatarView._ART, or a Twemoji code) shown on the game's buttons and cards (pictures first, for pre-readers).
## "level_name" is how the parent area describes a level ("Level", or "Sequence length" for Memory).
## "levels": the game's level limits, and per age group (Little, Middle, Big; see AgeGroups) the start
## level of a new player and the top of the comfortable range. AbilityEngine can open levels above
## that range after strong, steady play, never above "max".
## "family": the GameCatalog.FAMILIES id the game belongs to (one area of the home map each).
## "min_group" (optional): the youngest AgeGroups group the game is offered to (e.g. "middle"); the
## family picker, Free play and the Adventure path leave it out for younger children.

## Families of games: one area of the home map each. Tapping an area opens its family's games
## (FamilyPicker). "icon" is the family's Twemoji picture, "skill" what the whole family practises.
## "color" matches the family's monster buddy (HintGuide.BUDDIES), deep enough for white words.
## One colour per area, shared by the family and all its games (the icons tell the games apart).
const _ATTENTION: Color = Color("#1e88d8")
const _STOPPING: Color = Color("#ef7a16")
const _SORTING: Color = Color("#8450c0")
const _MEMORY: Color = Color("#18a0a0")
const _PATTERNS: Color = Color("#8ab52a")
const _PLANNING: Color = Color("#e5525a")
const _ADVENTURES: Color = Color("#c98a2e")

const FAMILIES: Array[Dictionary] = [
	{"id": "attention", "icon": "1f680", "title": "Attention", "skill": "Attention", "color": _ATTENTION},
	{"id": "stopping", "icon": "1f6a6", "title": "Stop & Go", "skill": "Stopping and waiting", "color": _STOPPING},
	{"id": "sorting", "icon": "1f992", "title": "Sorting", "skill": "Sorting into groups", "color": _SORTING},
	{"id": "memory", "icon": "1f3b6", "title": "Memory", "skill": "Remembering", "color": _MEMORY},
	{"id": "patterns", "icon": "C-08", "title": "Patterns", "skill": "Spotting patterns", "color": _PATTERNS},
	{"id": "planning", "icon": "C-09", "title": "Planning", "skill": "Planning ahead", "color": _PLANNING},
	# Not a training family: its games have their own progress, so the Adventure path leaves it out.
	{"id": "adventures", "icon": "1f3f0", "title": "Adventures", "skill": "Thinking ahead", "color": _ADVENTURES, "on_path": false},
]

const GAMES: Array[Dictionary] = [
	{"id": "space-focus", "family": "attention", "icon": "1f680", "title": "Attention", "full_title": "Attention", "skill": "Attention",
		"scene": "res://scenes/games/space_focus/space_focus.tscn", "color": _ATTENTION, "level_name": "Level",
		"levels": {"min": 1, "max": 12, "start": [1, 2, 4], "comfort_max": [8, 10, 12]}},
	{"id": "odd-one-out", "family": "attention", "icon": "C-41", "title": "Odd one", "full_title": "Odd One Out", "skill": "Looking carefully",
		"scene": "res://scenes/games/odd_one_out/odd_one_out.tscn", "color": _ATTENTION, "level_name": "Level",
		"levels": {"min": 1, "max": 8, "start": [1, 2, 3], "comfort_max": [5, 7, 8]}},
	{"id": "spot-difference", "family": "attention", "icon": "C-42", "title": "Differences", "full_title": "Spot the Difference", "skill": "Comparing two pictures",
		"scene": "res://scenes/games/spot_difference/spot_difference.tscn", "color": _ATTENTION, "level_name": "Level",
		"levels": {"min": 1, "max": 7, "start": [1, 2, 3], "comfort_max": [4, 6, 7]}},
	{"id": "stop-and-go", "family": "stopping", "icon": "1f6a6", "title": "Stop & Go", "full_title": "Stop & Go", "skill": "Stopping and waiting",
		"scene": "res://scenes/games/stop_and_go/stop_and_go.tscn", "color": _STOPPING, "level_name": "Level",
		"levels": {"min": 1, "max": 12, "start": [1, 2, 4], "comfort_max": [8, 10, 12]}},
	{"id": "freeze-animals", "family": "stopping", "icon": "C-43", "title": "Freeze", "full_title": "Freeze Animals", "skill": "Stopping a quick tap",
		"scene": "res://scenes/games/stop_and_go/freeze_animals.tscn", "color": _STOPPING, "level_name": "Level",
		"levels": {"min": 1, "max": 10, "start": [1, 2, 3], "comfort_max": [6, 8, 10]}},
	{"id": "opposite-day", "family": "stopping", "icon": "C-44", "title": "Opposite", "full_title": "Opposite Day", "skill": "Switching a rule", "min_group": "middle",
		"scene": "res://scenes/games/stop_and_go/opposite_day.tscn", "color": _STOPPING, "level_name": "Level",
		"levels": {"min": 1, "max": 10, "start": [1, 1, 3], "comfort_max": [5, 8, 10]}},
	{"id": "sound-stop", "family": "stopping", "icon": "C-45", "title": "Sounds", "full_title": "Sound Stop", "skill": "Listening and stopping", "min_group": "middle",
		"scene": "res://scenes/games/stop_and_go/sound_stop.tscn", "color": _STOPPING, "level_name": "Level",
		"levels": {"min": 1, "max": 10, "start": [1, 1, 3], "comfort_max": [5, 8, 10]}},
	{"id": "hold-let-go", "family": "stopping", "icon": "C-46", "title": "Hold", "full_title": "Hold & Let Go", "skill": "Stopping an action",
		"scene": "res://scenes/games/hold_let_go/hold_let_go.tscn", "color": _STOPPING, "level_name": "Level",
		"levels": {"min": 1, "max": 10, "start": [1, 2, 3], "comfort_max": [6, 8, 10]}},
	{"id": "animal-sorting", "family": "sorting", "icon": "1f992", "title": "Sorting", "full_title": "Sorting", "skill": "Sorting into groups",
		"scene": "res://scenes/games/animal_sorting/animal_sorting.tscn", "color": _SORTING, "level_name": "Level",
		"levels": {"min": 1, "max": 10, "start": [1, 2, 4], "comfort_max": [6, 8, 10]}},
	{"id": "switch-sort", "family": "sorting", "icon": "C-47", "title": "Switch", "full_title": "Switch Sort", "skill": "Switching between rules", "min_group": "middle",
		"scene": "res://scenes/games/switch_sort/switch_sort.tscn", "color": _SORTING, "level_name": "Level",
		"levels": {"min": 1, "max": 6, "start": [1, 1, 2], "comfort_max": [3, 5, 6]}},
	{"id": "memory-challenge", "family": "memory", "icon": "1f3b6", "title": "Memory", "full_title": "Memory Challenge", "skill": "Remembering sequences",
		"scene": "res://scenes/games/memory/memory_challenge.tscn", "color": _MEMORY, "level_name": "Sequence length",
		"levels": {"min": 2, "max": 7, "start": [2, 2, 3], "comfort_max": [4, 6, 7]}},
	{"id": "picture-pairs", "family": "memory", "icon": "C-49", "title": "Pairs", "full_title": "Picture Pairs", "skill": "Remembering where things are",
		"scene": "res://scenes/games/picture_pairs/picture_pairs.tscn", "color": _MEMORY, "level_name": "Level",
		"levels": {"min": 1, "max": 7, "start": [1, 2, 3], "comfort_max": [4, 6, 7]}},
	{"id": "whats-missing", "family": "memory", "icon": "C-50", "title": "Missing", "full_title": "What's Missing?", "skill": "Remembering what you saw",
		"scene": "res://scenes/games/whats_missing/whats_missing.tscn", "color": _MEMORY, "level_name": "Level",
		"levels": {"min": 1, "max": 8, "start": [1, 2, 3], "comfort_max": [5, 7, 8]}},
	{"id": "backwards-memory", "family": "memory", "icon": "C-51", "title": "Backwards", "full_title": "Backwards Memory", "skill": "Remembering and turning around", "min_group": "middle",
		"scene": "res://scenes/games/memory/backwards_memory.tscn", "color": _MEMORY, "level_name": "Sequence length",
		"levels": {"min": 2, "max": 6, "start": [2, 2, 2], "comfort_max": [3, 4, 6]}},
	{"id": "pattern-train", "family": "patterns", "icon": "C-08", "title": "Patterns", "full_title": "Pattern Train", "skill": "Spotting patterns",
		"scene": "res://scenes/games/pattern_train/pattern_train.tscn", "color": _PATTERNS, "level_name": "Level",
		"levels": {"min": 1, "max": 10, "start": [1, 2, 4], "comfort_max": [6, 8, 10]}},
	{"id": "growing-pattern", "family": "patterns", "icon": "C-52", "title": "Growing", "full_title": "Growing Pattern", "skill": "Number patterns",
		"scene": "res://scenes/games/growing_pattern/growing_pattern.tscn", "color": _PATTERNS, "level_name": "Level",
		"levels": {"min": 1, "max": 8, "start": [1, 2, 3], "comfort_max": [4, 6, 8]}},
	{"id": "mirror-picture", "family": "patterns", "icon": "C-53", "title": "Mirror", "full_title": "Mirror Picture", "skill": "Symmetry and space",
		"scene": "res://scenes/games/mirror_picture/mirror_picture.tscn", "color": _PATTERNS, "level_name": "Level",
		"levels": {"min": 1, "max": 8, "start": [1, 2, 3], "comfort_max": [4, 6, 8]}},
	{"id": "maze-mouse", "family": "planning", "icon": "C-54", "title": "Maze", "full_title": "Maze Mouse", "skill": "Planning a way",
		"scene": "res://scenes/games/maze_mouse/maze_mouse.tscn", "color": _PLANNING, "level_name": "Level",
		"levels": {"min": 1, "max": 8, "start": [1, 2, 3], "comfort_max": [4, 6, 8]}},
	{"id": "tower-stack", "family": "planning", "icon": "C-55", "title": "Tower", "full_title": "Tower Stack", "skill": "Planning moves ahead", "min_group": "middle",
		"scene": "res://scenes/games/tower_stack/tower_stack.tscn", "color": _PLANNING, "level_name": "Moves",
		"levels": {"min": 1, "max": 8, "start": [1, 1, 2], "comfort_max": [3, 5, 8]}},
	{"id": "quest", "family": "adventures", "icon": "1f5fa", "title": "Quest", "full_title": "Quest", "skill": "Solving step by step",
		"scene": "res://scenes/games/quest/quest.tscn", "color": _ADVENTURES, "level_name": "Level",
		"levels": {"min": 1, "max": 8, "start": [1, 2, 3], "comfort_max": [5, 7, 8]}},
	{"id": "garden-row", "family": "adventures", "icon": "1f33b", "title": "Garden Row", "full_title": "Garden Row", "skill": "Thinking ahead",
		"scene": "res://scenes/games/garden_row/garden_row.tscn", "color": _ADVENTURES, "level_name": "Level",
		"levels": {"min": 1, "max": 7, "start": [1, 2, 3], "comfort_max": [4, 6, 7]}},
]


## The picture for a game's buttons and cards.
static func icon_for(game: Dictionary) -> Texture2D:
	return AvatarView.texture_for(str(game.get("icon", "")))


## The catalog entry for a family id, or an empty Dictionary.
static func find_family(family_id: String) -> Dictionary:
	for family: Dictionary in FAMILIES:
		if family["id"] == family_id:
			return family
	return {}


## The family id of a game, or "".
static func family_of(game_id: String) -> String:
	return str(find(game_id).get("family", ""))


## True if a game is offered to children of an age group (see "min_group").
static func allowed_for(game: Dictionary, group: String) -> bool:
	var lowest: String = str(game.get("min_group", ""))
	if lowest.is_empty():
		return true
	return AgeGroups.index_of(group) >= AgeGroups.index_of(lowest)


## A family's games for an age group, in catalog order ("" group = every game).
static func family_games(family_id: String, group: String = "") -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for game: Dictionary in GAMES:
		if str(game.get("family", "")) == family_id and (group.is_empty() or allowed_for(game, group)):
			out.append(game)
	return out


## The families that have at least one game for an age group, in FAMILIES order.
static func families_for(group: String = "") -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for family: Dictionary in FAMILIES:
		if not family_games(str(family["id"]), group).is_empty():
			out.append(family)
	return out


## The families the Adventure path rotates: families_for, without those marked "on_path": false.
static func path_families(group: String = "") -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for family: Dictionary in families_for(group):
		if family.get("on_path", true):
			out.append(family)
	return out


## Whether a game may be on the Adventure path (its family is; Adventures' games are not).
static func on_path_game(game: Dictionary) -> bool:
	return bool(find_family(str(game.get("family", ""))).get("on_path", true))


## The catalog entry for a game id, or an empty Dictionary.
static func find(game_id: String) -> Dictionary:
	for game: Dictionary in GAMES:
		if game["id"] == game_id:
			return game
	return {}


## A game's area colour (its family's, matching its buddy), or AppTheme.INK for an unknown game.
static func color_for(game_id: String) -> Color:
	return find(game_id).get("color", AppTheme.INK)
