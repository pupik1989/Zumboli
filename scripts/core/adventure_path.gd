class_name AdventurePath
extends RefCounted
## The rules of a child's Adventure path, on its saved Dictionary:
## {"step" (stops finished = the current stop), "seed", "stops" (one record per finished stop:
## step, gameId, startedAt, completedAt, skipped), "focus" (PathPlanner), "familiesFrom", "skip"}.
## Pure: no GameState, no scene tree, no clock (callers pass `now`). Changes are made in place and
## return true when something changed; saving is the caller's job (GameState).


## A new path. Each child gets their own seed, so their order of games is their own.
static func empty(path_seed: int) -> Dictionary:
	return {"step": 0, "seed": path_seed, "stops": [], "focus": [], "familiesFrom": 0}


## What screens read: see PathSnapshot.
static func view(path: Dictionary, group: String) -> PathSnapshot:
	return PathSnapshot.new(path, group)


## The game at stop `step` for a child in age group `group`.
static func game_at(path: Dictionary, step: int, group: String) -> String:
	return view(path, group).game_at(step)


## The child finished playing `game_id` at stop `step`: it is recorded and they move on. False (and
## nothing changes) when `step` is not their current stop.
static func finish(path: Dictionary, step: int, game_id: String, started_at: String, now: String) -> bool:
	if not _is_current(path, step):
		return false
	_stops(path).append({"step": step, "gameId": game_id, "startedAt": started_at, "completedAt": now})
	path["step"] = step + 1
	return true


## The child passes stop `step` without playing it: recorded with "skipped": true, and they move on.
## False (nothing changes) when `step` is not their current stop.
static func skip(path: Dictionary, step: int, group: String, now: String) -> bool:
	if not _is_current(path, step):
		return false
	_stops(path).append({"step": step, "gameId": game_at(path, step, group), "skipped": true, "completedAt": now})
	path["step"] = step + 1
	return true


## A parent asks for more of `game_id` ("" = every game equally). It starts after the current stop,
## so the stop shown now (and every finished one) keeps its game. False for an unknown game or the
## focus already on.
static func set_focus(path: Dictionary, game_id: String) -> bool:
	if not game_id.is_empty() and GameCatalog.find(game_id).is_empty():
		return false
	if focus(path) == game_id:
		return false
	var changes: Array = path.get("focus", [])
	changes.append({"from": int(path.get("step", 0)) + 1, "game": game_id})
	path["focus"] = changes
	return true


## The game a parent asked for more of now, or "".
static func focus(path: Dictionary) -> String:
	return PathPlanner.current_focus(path.get("focus", []))


static func _is_current(path: Dictionary, step: int) -> bool:
	return step >= 0 and int(path.get("step", 0)) == step


static func _stops(path: Dictionary) -> Array:
	if not path.get("stops") is Array:
		path["stops"] = []
	return path["stops"]
