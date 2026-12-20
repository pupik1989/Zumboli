class_name Adventure
extends RefCounted
## A child's Adventure path: the rules and the picture screens read, on the path's saved Dictionary
## {"step" (stops finished = the current stop), "seed", "stops" (one record per finished stop:
## step, gameId, startedAt, completedAt, skipped), "focus" (PathPlanner), "familiesFrom", "skip"}.
## It wraps that Dictionary live (no copy): changes show in the Dictionary at once, and changes made
## to the Dictionary elsewhere show here. Pass `path.duplicate(true)` for a picture that stays put.
## Pure: no GameState, no scene tree, no clock (callers pass `now`) and it never saves; that is the
## caller's job. Changing methods return true when something changed.

enum StopState { PLAYED, SKIPPED, CURRENT, COMING_UP, LOCKED }

## How many stops past the current one are shown as coming up.
const COMING_UP_STOPS: int = 2

## The child's own seed: the order of their games and the path's decorations.
var path_seed: int = 0

var _path: Dictionary
var _group: String
## Planned games of the first stops, grown in batches as screens ask further ahead.
var _planned: Array[String] = []


## A new path. Each child gets their own seed, so their order of games is their own.
static func empty_path(new_seed: int) -> Dictionary:
	return {"step": 0, "seed": new_seed, "stops": [], "focus": [], "familiesFrom": 0}


func _init(path: Dictionary, group: String) -> void:
	_path = path
	_group = group
	path_seed = int(path.get("seed", 0))


## The stop the child stands on (= stops finished).
func current() -> int:
	return maxi(0, int(_path.get("step", 0)))


## The game at stop `step` (0 = the first stop): a finished stop keeps the game it was played with
## (if GameCatalog still knows it); the others are the planner's.
func game_at(step: int) -> String:
	if step < current():
		var record: Dictionary = _record(step)
		var saved: String = str(record.get("gameId", ""))
		if not GameCatalog.find(saved).is_empty():
			return saved
	if step >= _planned.size():
		_planned = PathPlanner.games(maxi(step + 1, maxi(_planned.size() * 2, 16)), path_seed,
			_path.get("focus", []), _group, int(_path.get("familiesFrom", 0)))
	return _planned[step]


## How stop `step` looks to the child.
func stop_state(step: int) -> StopState:
	var now_at: int = current()
	if step < 0:
		return StopState.LOCKED
	if step < now_at:
		return StopState.SKIPPED if bool(_record(step).get("skipped", false)) else StopState.PLAYED
	if step == now_at:
		return StopState.CURRENT
	if step - now_at <= COMING_UP_STOPS:
		return StopState.COMING_UP
	return StopState.LOCKED


## Stops played (not skipped) and finished at `iso` (a UTC date-time string) or later.
func stops_since(iso: String) -> int:
	var count: int = 0
	for stop: Variant in _stops():
		if stop is Dictionary and not bool((stop as Dictionary).get("skipped", false)) \
				and str((stop as Dictionary).get("completedAt", "")) >= iso:
			count += 1
	return count


## The game a parent asked for more of now, or "".
func focus() -> String:
	return PathPlanner.current_focus(_path.get("focus", []))


## Whether the child may skip a stop (parent setting, on by default).
func skip_on() -> bool:
	return bool(_path.get("skip", true))


func set_skip_on(on: bool) -> void:
	_path["skip"] = on


## The child finished playing `game_id` at stop `step`: it is recorded and they move on. False (and
## nothing changes) when `step` is not their current stop.
func finish(step: int, game_id: String, started_at: String, now: String) -> bool:
	if not _is_current(step):
		return false
	_stops().append({"step": step, "gameId": game_id, "startedAt": started_at, "completedAt": now})
	_path["step"] = step + 1
	_planned.clear()
	return true


## The child passes stop `step` without playing it: recorded with "skipped": true, and they move on.
## False (nothing changes) when `step` is not their current stop.
func skip(step: int, now: String) -> bool:
	if not _is_current(step):
		return false
	_stops().append({"step": step, "gameId": game_at(step), "skipped": true, "completedAt": now})
	_path["step"] = step + 1
	_planned.clear()
	return true


## A parent asks for more of `game_id` ("" = every game equally). It starts after the current stop,
## so the stop shown now (and every finished one) keeps its game. False for an unknown game or the
## focus already on.
func set_focus(game_id: String) -> bool:
	if not game_id.is_empty() and GameCatalog.find(game_id).is_empty():
		return false
	if focus() == game_id:
		return false
	var changes: Array = _path.get("focus", [])
	changes.append({"from": current() + 1, "game": game_id})
	_path["focus"] = changes
	_planned.clear()
	return true


## The ticket for the stop the child stands on now.
func ticket(player_id: String) -> PathTicket:
	var t: PathTicket = PathTicket.new()
	t.player_id = player_id
	t.step = current()
	t.game_id = game_at(t.step)
	return t


## A game was played for `ticket`. Only the ticket's own child and game count; a finished run moves
## the child on (once: a stale ticket changes nothing). Returns the stop to record on the result
## ("pathStep"), or -1 when the ticket does not apply.
func accept(ticket: PathTicket, player_id: String, result: GameResult, now: String) -> int:
	if ticket == null or ticket.player_id != player_id or ticket.game_id != result.game_id:
		return -1
	if result.completed:
		finish(ticket.step, result.game_id, result.started_at, now)
	return ticket.step


func _is_current(step: int) -> bool:
	return step >= 0 and current() == step


## The saved record of finished stop `step`, or {}.
func _record(step: int) -> Dictionary:
	for stop: Variant in _stops():
		if stop is Dictionary and int((stop as Dictionary).get("step", -1)) == step:
			return stop
	return {}


func _stops() -> Array:
	if not _path.get("stops") is Array:
		_path["stops"] = []
	return _path["stops"]
