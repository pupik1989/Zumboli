class_name PathSnapshot
extends RefCounted
## A read-only picture of one child's Adventure path, for screens (PathView, PathMap, the parent
## area). Made by AdventurePath.view(); it keeps its own copy, so later changes to the path don't
## show here: ask for a new one.

## The child's own seed: the order of their games and the path's decorations.
var path_seed: int = 0
## The stop the child stands on (= stops finished).
var current: int = 0

var _path: Dictionary = {}
var _group: String = ""
## Planned games of the first stops, grown in batches as screens ask further ahead.
var _planned: Array[String] = []
## Finished stops' saved games (step -> gameId), for games GameCatalog still knows.
var _played: Dictionary[int, String] = {}
var _skipped: Dictionary[int, bool] = {}


func _init(path: Dictionary, group: String) -> void:
	_path = path.duplicate(true)
	_group = group
	path_seed = int(_path.get("seed", 0))
	current = maxi(0, int(_path.get("step", 0)))
	for stop: Variant in _path.get("stops", []):
		if not stop is Dictionary:
			continue
		var record: Dictionary = stop
		var step: int = int(record.get("step", -1))
		if step < 0 or step >= current:
			continue
		if bool(record.get("skipped", false)):
			_skipped[step] = true
		var game_id: String = str(record.get("gameId", ""))
		if not GameCatalog.find(game_id).is_empty():
			_played[step] = game_id


## The game at stop `step` (0 = the first stop): a finished stop keeps the game it was played with;
## the others are the planner's.
func game_at(step: int) -> String:
	if _played.has(step):
		return _played[step]
	if step >= _planned.size():
		_planned = PathPlanner.games(maxi(step + 1, maxi(_planned.size() * 2, 16)), path_seed,
			_path.get("focus", []), _group, int(_path.get("familiesFrom", 0)))
	return _planned[step]


## True when the child skipped stop `step` (passed it without playing).
func is_skipped(step: int) -> bool:
	return _skipped.has(step)


## Stops played (not skipped) and finished at `iso` (a UTC date-time string) or later.
func stops_since(iso: String) -> int:
	var count: int = 0
	for stop: Variant in _path.get("stops", []):
		if stop is Dictionary and not bool((stop as Dictionary).get("skipped", false)) \
				and str((stop as Dictionary).get("completedAt", "")) >= iso:
			count += 1
	return count
