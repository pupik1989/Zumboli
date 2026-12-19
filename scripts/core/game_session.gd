class_name GameSession
extends RefCounted
## One run of a game: its difficulty ladder (a Staircase built from the child's session plan), when
## play began, the reaction times, and the highest level reached. result() fills the part of the
## GameResult every game shares; each game adds its own counts (right, wrong, missed, ...).
## No clock or GameState inside: callers pass the time.

var _staircase: Staircase
## Every counted response time this run, in order.
var _reaction_times_ms: Array[float] = []
var _game_id: String = ""
var _start_level: int = 0
var _max_level: int = 0
var _started_at: String = ""
var _start_ms: int = 0


## `plan`: GameState.session_plan(game_id). The ladder is the game's own (`ladder_min`..`ladder_max`),
## narrowed by the plan; up after `up_after` good outcomes in a row, down after `down_after` hard ones.
func _init(game_id: String, plan: Dictionary, ladder_min: int, ladder_max: int, up_after: int, down_after: int) -> void:
	_game_id = game_id
	_staircase = AbilityEngine.staircase_for(plan, ladder_min, ladder_max, up_after, down_after)
	_start_level = _staircase.level
	_max_level = _start_level


## Play begins now (after any demo): the result's start time and duration count from here.
func begin(started_at: String, now_ms: int) -> void:
	_started_at = started_at
	_start_ms = now_ms


## The level to play now.
func level() -> int:
	return _staircase.level


## Every level change so far (the plan's own lines first), for the adaptation log.
func decisions() -> Array[Dictionary]:
	return _staircase.decisions


## Good outcomes in a row since the level last changed (or held).
func correct_streak() -> int:
	return _staircase.correct_streak()


## A good (true) or hard (false) outcome: the level may step (see Staircase.record; `hold` stops a
## step up). The highest level reached is kept.
func judge(good: bool, hold: String = "") -> void:
	_staircase.record(good, hold)
	_max_level = maxi(_max_level, _staircase.level)


func add_reaction_time(ms: float) -> void:
	_reaction_times_ms.append(ms)


## How many reaction times are kept: a mark for reaction_times_since / drop_reaction_times_since.
func reaction_time_count() -> int:
	return _reaction_times_ms.size()


## The reaction times added after `mark` (see reaction_time_count).
func reaction_times_since(mark: int) -> Array[float]:
	return _reaction_times_ms.slice(mark)


## Forgets the reaction times added after `mark` (e.g. a round played again with help).
func drop_reaction_times_since(mark: int) -> void:
	_reaction_times_ms.resize(mini(mark, _reaction_times_ms.size()))


## The shared part of this run's result so far (`now_ms`: the time it is built at).
func result(now_ms: int) -> GameResult:
	var out: GameResult = GameResult.new()
	out.game_id = _game_id
	out.started_at = _started_at
	out.duration_seconds = float(now_ms - _start_ms) / 1000.0
	out.start_level = _start_level
	out.difficulty_level = _staircase.level
	out.max_level_reached = _max_level
	out.average_reaction_time_ms = average(_reaction_times_ms)
	out.reaction_time_sd_ms = standard_deviation(_reaction_times_ms)
	return out


static func average(values: Array[float]) -> float:
	if values.is_empty():
		return 0.0
	var total: float = 0.0
	for value: float in values:
		total += value
	return total / float(values.size())


static func standard_deviation(values: Array[float]) -> float:
	if values.size() < 2:
		return 0.0
	var mean: float = average(values)
	var squares: float = 0.0
	for value: float in values:
		squares += (value - mean) * (value - mean)
	return sqrt(squares / float(values.size() - 1))
