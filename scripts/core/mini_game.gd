class_name MiniGame
extends Control
## Base class for every mini-game, so menus and sessions can launch games without knowing their internals.

## Emitted when a play session of this game ends.
signal finished(result: GameResult)

## How much shorter a demo's pauses are than the times written in the games.
const _DEMO_SPEED: float = 1.6

## Stable id used for saved results and difficulty levels, e.g. "memory-challenge".
@export var game_id: String = ""

## Set by the Adventure path (PathMap) before the game enters the tree: the game then skips its own summary
## (and Play again) after `finished`, and the path walks the child on to the next stop instead.
var in_playlist: bool = false
## Set by the Adventure path (PathMap) with in_playlist: the stop this run is played for. Results
## are saved through _record(), which hands it to GameState.record_session.
var path_ticket: PathTicket = null

## The game's screen (_build_screen) and the parts of it that games use.
var _screen: GameScreen
## Where the game puts its trial (fills the screen under the top bar).
var field: Control
var prompt_label: Label
var _progress_dots: ProgressDots
var _help_button: Button
## The "You did it!" panel and its parts. _finish_session shows it after a run played outside the
## Adventure path.
var summary_panel: Control
var summary_label: Label
var play_again_button: Button
var summary_home_button: Button

## The run being played (difficulty, timing, reaction times); made by _start_session from the
## game's _session_ladder(), and begun (_session.begin) once _before_counted_play is over, when
## counted play starts. The level to resume at and the difficulty changes come from it.
var _session: GameSession = null
## Bumped when a session starts. _start_session checks it across its own awaits; a game with a
## long-running loop in _play_session compares the token it was given with this one, and the others
## stop through their phase and timers (see _end_play).
var _session_token: int = 0
## How long this session is, in the game's own unit (GameConfig.length_for the child's age group).
var _session_length: int = 0
## The trial on screen in a game where the child may try again (RoundGame makes one for every trial);
## null before the first one.
var _trial: Trial = null
## From the age group (AbilityEngine plan): above 1 gives more time to look.
var _pace: float = 1.0
## True once this session has finished (and recorded itself).
var _done: bool = false
var _tones: ToneBank = ToneBank.new()
## Made once, when the game enters the tree (see _notification), for _play_fx and the game's notes.
var _fx_player: AudioStreamPlayer
var _note_player: AudioStreamPlayer

## How the child got there, not just right or wrong (see docs/matific-review.md, suggestion 2). Each game
## resets these with _reset_process_counts() when a session starts and counts with _count_*(); they are
## copied into the result by _add_process_counts().
var _help_requests: int = 0
var _hints_shown: int = 0
var _error_types: Dictionary[String, int] = {}
## Googi, the guide monster who points at a hint (made on first use; see _guide_point()).
var _guide: HintGuide


## This game's area colour (GameCatalog.color_for): its top bar, progress bars and play pieces.
func area_color() -> Color:
	return GameCatalog.color_for(game_id)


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


# --- Screen ---------------------------------------------------------------------------------------

## Builds the game's screen in front of `backdrop` and connects its buttons; the first thing in a
## game's _ready.
func _build_screen(backdrop: Control) -> void:
	layout_direction = Control.LAYOUT_DIRECTION_LTR
	_screen = GameScreen.new(game_id, backdrop, _has_buddy())
	add_child(_screen)
	field = _screen.field
	prompt_label = _screen.prompt_label
	_progress_dots = _screen.progress_dots
	_help_button = _screen.help_button
	summary_panel = _screen.summary_panel
	summary_label = _screen.summary_label
	play_again_button = _screen.play_again_button
	summary_home_button = _screen.summary_home_button
	_screen.home_button.pressed.connect(_go_home)
	summary_home_button.pressed.connect(_go_home)
	play_again_button.pressed.connect(_start_session)
	_help_button.pressed.connect(_on_help_pressed)


# --- Session lifecycle ----------------------------------------------------------------------------

## Starts a session (on open and on Play again): the plan and ladder, the game's own setup, the demo
## the first time, then counted play. A session started again meanwhile, or a game that left the
## tree, stops this one at its next step.
func _start_session() -> void:
	_session_token += 1
	var token: int = _session_token
	_done = false
	summary_panel.hide()
	if _game_buddy() != null:
		_game_buddy().set_away(false)
	var plan: Dictionary = GameState.session_plan(game_id)
	_pace = float(plan["pace"])
	var ladder: Vector4i = _session_ladder()
	_session = GameSession.new(game_id, plan, ladder.x, ladder.y, ladder.z, ladder.w)
	_session_length = _game_config().length_for(str(plan["group"]))
	_reset_process_counts()
	await _prepare_session()
	if token != _session_token or not is_inside_tree():
		return
	var first_time: bool = not GameState.has_flag(_demo_flag())
	await _before_counted_play(first_time)
	if token != _session_token or not is_inside_tree():
		return
	if first_time:
		GameState.set_flag(_demo_flag())
	_session.begin(Time.get_datetime_string_from_system(true), Time.get_ticks_msec())
	_play_session(token)


## Ends the session once: play stops, the result is saved, then `finished`; outside the Adventure
## path the "You did it!" summary shows.
func _finish_session() -> void:
	if _done:
		return
	_done = true
	_end_play()
	var result: GameResult = _make_result()
	_record(result, _level_now(), _level_decisions())
	finished.emit(result)
	if in_playlist:
		return  # the Adventure path shows its own winning window (WinWindow), then the walk on
	var line: String = _summary_text()
	summary_label.text = Loc.t("You did it!") + ("\n" + line if not line.is_empty() else "")
	send_buddy_away()  # the summary has its own, cheering
	summary_panel.show()
	Juice.summary_in(summary_panel, summary_label, play_again_button, summary_home_button)
	_play_fx(_tones.celebration())
	Confetti.burst(self)


## A round (the adaptation block) is over: at least `good_at` right moves the level up (unless the
## response times hold it, see PaceCheck), below `hard_below` moves it down, anything between keeps it.
func _judge_round(accuracy: float, good_at: float, hard_below: float, rts: Array[float], slow_ms: float,
		max_variation: float, min_samples: int = 4) -> void:
	if accuracy >= good_at:
		_session.judge(true, PaceCheck.hold_reason(rts, slow_ms, max_variation, min_samples))
	elif accuracy < hard_below:
		_session.judge(false)


## True once this session has finished (and recorded itself).
func _is_done() -> bool:
	return _done


## Saves a run's result (finished or left part-way) with this game's Adventure path ticket, if any.
func _record(result: GameResult, next_level: int, decisions: Array[Dictionary]) -> void:
	GameState.record_session(result, next_level, decisions, path_ticket)


## The flag set once this game's opening demo has been seen.
func _demo_flag() -> String:
	return game_id + ".demo-seen"


## Waits using a child Timer, so pending waits are dropped safely if this scene is freed.
func _wait(seconds: float) -> void:
	var timer: Timer = Timer.new()
	timer.one_shot = true
	add_child(timer)
	timer.start(seconds)
	await timer.timeout
	timer.queue_free()


## A pause in a "show me how" demo. All demos share one pace: a higher _DEMO_SPEED makes them shorter.
func _demo_wait(seconds: float) -> void:
	await _wait(seconds / _DEMO_SPEED)


func _play_fx(stream: AudioStreamWAV) -> void:
	if _game_config().sound_enabled:
		_fx_player.stream = stream
		_fx_player.play()


func _say(text: String) -> void:
	if _game_config().speak_prompts:
		Speech.say(text)


## The centre of `control`, in this game's own coordinates.
func _center_in_self(control: Control) -> Vector2:
	return control.get_global_rect().get_center() - get_global_rect().position


## Waits until the prompts said so far have been heard, so the game's next step (the tiles
## lighting up, the first light) doesn't run ahead of the voice. A demo's finger moves while the voice
## speaks; a demo waits only before it shows a second rule, and at its end. Returns at once without a voice.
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


## The game's monster hops in and points at `target` (a global rectangle), the place the hint shows. Call it
## next to _count_hint_shown() when the hint marks one place; it leaves by itself after a moment.
func _guide_point(target: Rect2, min_size: float = 160.0, inside: bool = false) -> void:
	_bring_guide()
	_guide.point_at(target, min_size, inside)


## Googi peeks up from the corner, thinking: a hint that marks no one place (a clue said again).
func _guide_think() -> void:
	_bring_guide()
	_guide.think()


## Googi leaves at once (the child found the answer, or the board is changing).
func _guide_leave() -> void:
	if _guide != null:
		_guide.leave()


## The monster under the progress bars, or null in a game without one.
func _game_buddy() -> GameBuddy:
	return _screen.buddy if _screen != null else null


## The monster leaves its place: a winning window shows it cheering, and there is only one of it.
func send_buddy_away() -> void:
	if _game_buddy() != null:
		_game_buddy().set_away(true)


## The child was right: the game's monster hops.
func _cheer_buddy() -> void:
	if _game_buddy() != null:
		_game_buddy().cheer()


## A wrong try: the game's monster wonders along.
func _puzzle_buddy() -> void:
	if _game_buddy() != null:
		_game_buddy().wonder()


## The hint guide, made on first use, on top of anything the game added since.
func _bring_guide() -> void:
	if _guide == null:
		_guide = HintGuide.new()
		if _game_buddy() != null:
			_guide.monster = HintGuide.buddy_of(game_id)
		add_child(_guide)
		if _game_buddy() != null:
			_game_buddy().guide = _guide
	else:
		move_child(_guide, -1)
	if _game_buddy() != null:
		_guide.friend_side = _game_buddy().side()


## A wrong try at the trial on screen, of the given kind (see _count_error). True when a hint is due
## now: the game shows it. However often it shows, a trial's hints count as one.
func _wrong_try(kind: String) -> bool:
	if _trial.is_settled():
		return false
	_count_error(kind)
	_puzzle_buddy()
	if not _trial.wrong_try():
		return false
	if _trial.count_hint():
		_count_hint_shown()
	return true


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
		_add_audio_players()
		Sounds.game_entered(self)
	elif what == NOTIFICATION_EXIT_TREE:
		Sounds.game_exited(self)
	elif what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_unfinished()
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST and not in_playlist and has_method("_go_home"):
		# Android Back: like the game's Home button (the Adventure path handles Back itself).
		call_deferred("_go_home")  # deferred: the notification is still travelling through the tree


## The sound players every game plays through, made once (before the game's own _ready runs).
func _add_audio_players() -> void:
	if _fx_player != null:
		return
	_note_player = AudioStreamPlayer.new()
	_fx_player = AudioStreamPlayer.new()
	add_child(_note_player)
	add_child(_fx_player)


# --- Overridden by each game ---------------------------------------------------------------------
# _start_session runs these in order: _prepare_session, _before_counted_play, then (play counted
# from here) _play_session; _finish_session runs _end_play, _make_result and _summary_text.

## Whether the game's monster stands under the progress bars (GameBuddy). False for a game whose monster
## already has a part in it, so there is never a second one.
func _has_buddy() -> bool:
	return true


## "?" was pressed: show how the game is played.
func _on_help_pressed() -> void:
	pass


## The game's config (session length, sound and speech switches).
func _game_config() -> GameConfig:
	push_error("%s: _game_config() not overridden" % game_id)
	return null


## The game's own difficulty ladder: (min level, max level, good rounds to step up, hard rounds to
## step down). The session plan narrows it.
func _session_ladder() -> Vector4i:
	return Vector4i(1, 1, 1, 1)


## Coroutine: gets a new session ready (the game's counters, progress dots, layout).
func _prepare_session() -> void:
	pass


## Coroutine: the opening demo when `first_time`, plus any rule demo the current level needs.
## Nothing in it is recorded.
func _before_counted_play(_first_time: bool) -> void:
	pass


## Counted play: the game's loop, and _finish_session() at the end. A long-running loop stops once
## `token` is no longer _session_token; a game driven by timers and taps stops through its phase.
func _play_session(_token: int) -> void:
	pass


## Play is over: stop timers, cancel the trial on screen, clear the prompt.
func _end_play() -> void:
	pass


## The line under "You did it!" ("" for none).
func _summary_text() -> String:
	return ""


## The result so far, built from the game's current counters.
func _make_result() -> GameResult:
	return null


## Trials that count (never demo trials).
func _counted_trials() -> int:
	return 0


## The level to resume at next time.
func _level_now() -> int:
	return _session.level() if _session != null else 0


## The difficulty changes made so far.
func _level_decisions() -> Array[Dictionary]:
	if _session == null:
		return []
	return _session.decisions()
