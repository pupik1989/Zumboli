class_name MiniGame
extends Control
## Base class for every mini-game, so menus and sessions can launch games without knowing their internals.

## Emitted when a play session of this game ends.
signal finished(result: GameResult)

## Stable id used for saved results and difficulty levels, e.g. "memory-challenge".
@export var game_id: String = ""

## Set by the Adventure path (PathMap) before the game enters the tree: the game then skips its own summary
## (and Play again) after `finished`, and the path walks the child on to the next stop instead.
var in_playlist: bool = false
## Set by the Adventure path (PathMap) with in_playlist: the stop this run is played for. Results
## are saved through _record(), which hands it to GameState.record_session.
var path_ticket: PathTicket = null

## The run being played (difficulty, timing, reaction times); made by each game when a session
## starts, and begun (_session.begin) once any demo is over, when counted play starts. The level to
## resume at and the difficulty changes come from it.
var _session: GameSession = null

## How the child got there, not just right or wrong (see docs/matific-review.md, suggestion 2). Each game
## resets these with _reset_process_counts() when a session starts and counts with _count_*(); they are
## copied into the result by _add_process_counts().
var _help_requests: int = 0
var _hints_shown: int = 0
var _error_types: Dictionary[String, int] = {}
## Googi, the guide monster who points at a hint (made on first use; see _guide_point()).
var _guide: HintGuide


## Saves a game left part-way (Home, a scene change, or the app going to the background or closing)
## as a session that "stopped early", if at least one real trial was played. GameState updates the
## result in place if the game later finishes, so it is never counted twice.
func save_unfinished() -> void:
	if _is_done() or _counted_trials() <= 0:
		return
	var result: GameResult = _make_result()
	if result == null:
		return
	result.completed = false
	_record(result, _level_now(), _level_decisions())


## Saves a run's result (finished or left part-way) with this game's Adventure path ticket, if any.
func _record(result: GameResult, next_level: int, decisions: Array[Dictionary]) -> void:
	GameState.record_session(result, next_level, decisions, path_ticket)


## Waits until the prompts said so far have been heard, so the game's next step (a demo move, the
## tiles lighting up, the first light) doesn't run ahead of the voice. Returns at once without a voice.
func _until_said() -> void:
	await Speech.finish(get_tree())


func _reset_process_counts() -> void:
	_help_requests = 0
	_hints_shown = 0
	_error_types.clear()


## A "?" press during counted play.
func _count_help_request() -> void:
	_help_requests += 1


## A hint the game gave by itself.
func _count_hint_shown() -> void:
	_hints_shown += 1


## Googi slides in and points at `target` (a global rectangle), the place the hint shows. Call it
## next to _count_hint_shown() when the hint marks one place; Googi leaves by itself after a moment.
func _guide_point(target: Rect2, min_size: float = 160.0) -> void:
	if _guide == null:
		_guide = HintGuide.new()
		add_child(_guide)
	else:
		move_child(_guide, -1)  # stay on top of anything the game added since
	_guide.point_at(target, min_size)


## Googi peeks up from the corner, thinking: a hint that marks no one place (a clue said again).
func _guide_think() -> void:
	if _guide == null:
		_guide = HintGuide.new()
		add_child(_guide)
	else:
		move_child(_guide, -1)
	_guide.think()


## Googi leaves at once (the child found the answer, or the board is changing).
func _guide_leave() -> void:
	if _guide != null:
		_guide.leave()


## One mistake of the given kind (a key such as "wrongOrder"; see docs/05-data-model.md).
func _count_error(kind: String) -> void:
	_error_types[kind] = int(_error_types.get(kind, 0)) + 1


func _add_process_counts(result: GameResult) -> void:
	result.help_requests = _help_requests
	result.hints_shown = _hints_shown
	result.error_types = _error_types.duplicate()


func _exit_tree() -> void:
	save_unfinished()


## Home: back to the screen the game was opened from (GameState.return_scene: free play, the
## Adventure path or the menu). A game left part-way is saved as it leaves (see save_unfinished).
func _go_home() -> void:
	Juice.change_scene(self, GameState.return_scene, false)


## True for games played by ear: no background music while they are open (see Sounds).
func needs_quiet() -> bool:
	return false


func _notification(what: int) -> void:
	# Every game, whatever its own _ready/_exit_tree do, tells Sounds when it opens and closes.
	if what == NOTIFICATION_ENTER_TREE:
		Sounds.game_entered(self)
	elif what == NOTIFICATION_EXIT_TREE:
		Sounds.game_exited(self)
	elif what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_unfinished()
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST and not in_playlist and has_method("_go_home"):
		# Android Back: like the game's Home button (the Adventure path handles Back itself).
		call_deferred("_go_home")  # deferred: the notification is still travelling through the tree


# --- Overridden by each game ---------------------------------------------------------------------

## The result so far, built from the game's current counters.
func _make_result() -> GameResult:
	return null


## Trials that count (never demo trials).
func _counted_trials() -> int:
	return 0


## True once the game's own session has finished (and recorded itself).
func _is_done() -> bool:
	return true


## The level to resume at next time.
func _level_now() -> int:
	return _session.level() if _session != null else 0


## The difficulty changes made so far.
func _level_decisions() -> Array[Dictionary]:
	if _session == null:
		return []
	return _session.decisions()
