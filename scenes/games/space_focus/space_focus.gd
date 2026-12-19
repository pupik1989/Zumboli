extends MiniGame
## Space Focus (sustained and selective attention): tap the blue stars, let the red ones float by.
## Each star is one trial. Difficulty is checked after every block of stars and moves one level
## at a time on the ladder in SpaceFocusConfig; each level changes a single parameter.
## No visible timer, no score to beat; wrong taps just make the star wobble away.
## Top levels add the conditional rule (older children): yellow stars may be tapped only while the
## rocket glows. The glow never changes while a yellow star is on screen, so each star has one answer.

enum Phase { IDLE, DEMO, PLAY, DONE }

const _FIRST_SPAWN_DELAY: float = 0.6
const _SHIP_ZONE: float = 170.0
const _EDGE: float = 16.0
const _SPOT_TRIES: int = 14
const _MAX_SAME_KIND_IN_A_ROW: int = 2

@export var config: SpaceFocusConfig
@export var field: Control
@export var rule_hint: RuleHint
@export var prompt_label: Label
@export var progress_dots: ProgressDots
@export var home_button: Button
@export var help_button: Button
@export var summary_panel: Control
@export var summary_label: Label
@export var play_again_button: Button
@export var summary_home_button: Button

var _phase: Phase = Phase.IDLE
## Counts calls of _begin_play, so a start that waited for the voice knows if it was overtaken.
var _play_token: int = 0
var _ship: SpaceShip
var _pointer: DemoPointer
var _spawn_timer: Timer
var _glow_timer: Timer
var _tones: ToneBank = ToneBank.new()
var _note_player: AudioStreamPlayer
var _fx_player: AudioStreamPlayer
var _stars: Array[SpaceStar] = []
var _demo_requested: bool = false

var _spawned: int = 0
var _resolved: int = 0
var _hits: int = 0
var _false_taps: int = 0
var _misses: int = 0
var _inhibitions: int = 0
var _hit_streak: int = 0
var _block: Array[bool] = []
## Reaction times in the current block only, for the pace check.
var _block_rts: Array[float] = []
var _last_kind_target: bool = true
var _same_kind_run: int = 0
## From the age group (AbilityEngine plan): above 1 gives more time to look and answer.
var _pace: float = 1.0
## Stars in this session (fewer for younger children).
var _session_stars: int = 24


func _ready() -> void:
	home_button.pressed.connect(_go_home)
	summary_home_button.pressed.connect(_go_home)
	play_again_button.pressed.connect(_start_session)
	help_button.pressed.connect(_on_help_pressed)
	BigButton.dress_top_bar(home_button, help_button, prompt_label)
	BigButton.dress_summary(play_again_button, summary_home_button, game_id)

	_ship = SpaceShip.new()
	field.add_child(_ship)
	field.resized.connect(_place_ship)
	_pointer = DemoPointer.new()
	add_child(_pointer)
	_spawn_timer = Timer.new()
	_spawn_timer.one_shot = true
	_spawn_timer.timeout.connect(_on_spawn_timer)
	add_child(_spawn_timer)
	_glow_timer = Timer.new()
	_glow_timer.one_shot = true
	_glow_timer.timeout.connect(_on_glow_timer)
	add_child(_glow_timer)
	_note_player = AudioStreamPlayer.new()
	_fx_player = AudioStreamPlayer.new()
	add_child(_note_player)
	add_child(_fx_player)
	_start_session()


func _start_session() -> void:
	summary_panel.hide()
	var plan: Dictionary = GameState.session_plan(game_id)
	_session = GameSession.new(game_id, plan, 1, config.levels.size(), config.up_after_good_blocks, config.down_after_hard_blocks)
	_pace = float(plan["pace"])
	_session_stars = AgeGroups.scaled_count(config.stars_per_session, str(plan["group"]), config.block_size)
	_spawned = 0
	_resolved = 0
	_hits = 0
	_false_taps = 0
	_reset_process_counts()
	_misses = 0
	_inhibitions = 0
	_hit_streak = 0
	_same_kind_run = 0
	_block.clear()
	_block_rts.clear()
	progress_dots.setup(ProgressDots.steps_for(_session_stars, ceili(float(_session_stars) / float(maxi(1, config.block_size)))))
	_apply_level()
	_demo_requested = not GameState.has_flag(_demo_flag())
	await get_tree().process_frame  # let the field get its size
	_place_ship()
	await _run_needed_demos(false)
	_session.begin(Time.get_datetime_string_from_system(true), Time.get_ticks_msec())
	_begin_play()


func _begin_play() -> void:
	_set_phase(Phase.PLAY)
	_play_token += 1
	var token: int = _play_token
	prompt_label.text = Loc.t("Tap the blue stars!")
	if _yellow_active():
		_say(Loc.t("Tap the blue stars. Yellow ones only when the rocket glows!"))
	else:
		_say(Loc.t("Tap the blue stars!"))
	# The first stars wait until the rule has been said.
	await _until_said()
	if token != _play_token or _phase != Phase.PLAY or not is_inside_tree():
		return
	if _yellow_active():
		_start_glow_cycle()
	_spawn_timer.start(_FIRST_SPAWN_DELAY)


## Stops play for a demo: the stars on screen are put away without being counted.
func _pause_play() -> void:
	_spawn_timer.stop()
	_glow_timer.stop()
	_ship.set_glow(false)
	for star: SpaceStar in _stars:
		star.vanish()
	_spawned -= _stars.size()
	_stars.clear()


func _level_params() -> SpaceFocusLevel:
	return config.levels[_session.level() - 1]


func _yellow_active() -> bool:
	return _level_params().yellow_ratio > 0.0


func _apply_level() -> void:
	rule_hint.set_rules(_level_params().similar_distractors, _yellow_active())
	if not _yellow_active():
		_glow_timer.stop()
		_ship.set_glow(false)
	elif _phase == Phase.PLAY and _glow_timer.is_stopped():
		_start_glow_cycle()


# --- Glow (yellow-star rule) --------------------------------------------------------------------

func _start_glow_cycle() -> void:
	_ship.set_glow(false)
	_glow_timer.start(config.glow_off_time)


## Toggles the glow, but only when no yellow star is on screen (each yellow star keeps one answer).
func _on_glow_timer() -> void:
	if _phase != Phase.PLAY or not _yellow_active():
		return
	for star: SpaceStar in _stars:
		if star.is_yellow:
			_glow_timer.start(0.5)
			return
	var on: bool = not _ship.is_glowing()
	_ship.set_glow(on)
	if on:
		_play_note(5)
	_glow_timer.start(config.glow_on_time if on else config.glow_off_time)


# --- Spawning -----------------------------------------------------------------------------------

func _on_spawn_timer() -> void:
	if _phase != Phase.PLAY:
		return
	var params: SpaceFocusLevel = _level_params()
	if _spawned < _session_stars and _stars.size() < params.max_on_screen:
		_spawn_star(params)
	if _spawned < _session_stars:
		_spawn_timer.start(params.spawn_interval * _pace)


func _spawn_star(params: SpaceFocusLevel) -> void:
	var star: SpaceStar = SpaceStar.new()
	var yellow: bool = params.yellow_ratio > 0.0 and randf() < params.yellow_ratio
	var target: bool
	if yellow:
		target = _ship.is_glowing()
		_note_kind(target)
	else:
		target = _choose_target(params.distractor_ratio)
	star.setup(target, params.similar_distractors, params.lifetime * _pace, config.star_size, yellow)
	star.position = _free_spot()
	star.tapped.connect(_on_star_tapped)
	star.expired.connect(_on_star_expired)
	field.add_child(star)
	field.move_child(_ship, -1)
	_stars.append(star)
	_spawned += 1


## Random kind, but never more than two of the same kind in a row (keeps it fair and engaging).
func _choose_target(distractor_ratio: float) -> bool:
	var target: bool = randf() >= distractor_ratio
	if target == _last_kind_target and _same_kind_run >= _MAX_SAME_KIND_IN_A_ROW:
		target = not target
	_note_kind(target)
	return target


func _note_kind(target: bool) -> void:
	if target == _last_kind_target:
		_same_kind_run += 1
	else:
		_same_kind_run = 1
	_last_kind_target = target


## A random spot in the open sky above the ship, as far from other stars as we can find.
func _free_spot() -> Vector2:
	var max_x: float = maxf(_EDGE, field.size.x - config.star_size - _EDGE)
	var max_y: float = maxf(_EDGE, field.size.y - config.star_size - _SHIP_ZONE)
	var best: Vector2 = Vector2(_EDGE, _EDGE)
	var best_distance: float = -1.0
	for i: int in _SPOT_TRIES:
		var spot: Vector2 = Vector2(randf_range(_EDGE, max_x), randf_range(_EDGE, max_y))
		var nearest: float = INF
		for star: SpaceStar in _stars:
			nearest = minf(nearest, spot.distance_to(star.position))
		if nearest >= config.star_size * 1.2:
			return spot
		if nearest > best_distance:
			best_distance = nearest
			best = spot
	return best


# --- Responses ----------------------------------------------------------------------------------

func _on_star_tapped(star: SpaceStar) -> void:
	if _phase != Phase.PLAY:
		return
	_stars.erase(star)
	if star.is_target:
		_hits += 1
		var rt: float = float(Time.get_ticks_msec() - star.spawned_ms)
		_session.add_reaction_time(rt)
		_block_rts.append(rt)
		star.collect()
		_ship.zap(star.position + star.size / 2.0)
		_play_note(_hit_streak)
		_hit_streak += 1
		_record_trial(true)
	else:
		_false_taps += 1
		if star.is_yellow:
			_count_error("tapYellowNoGlow")  # a yellow star while the rocket wasn't glowing
		else:
			_count_error("tapPurple" if star.is_similar else "tapRed")
		_hit_streak = 0
		star.decline()
		_play_fx(_tones.try_again())
		_record_trial(false)


func _on_star_expired(star: SpaceStar) -> void:
	if _phase != Phase.PLAY:
		return
	_stars.erase(star)
	if star.is_target:
		if config.show_missed_targets:
			star.show_missed()
		_misses += 1
		_hit_streak = 0
		_record_trial(false)
	else:
		_inhibitions += 1
		_record_trial(true)


func _record_trial(good: bool) -> void:
	_resolved += 1
	progress_dots.show_fraction(float(_resolved) / float(maxi(1, _session_stars)))
	_block.append(good)
	if _block.size() >= config.block_size:
		_evaluate_block()
	if _resolved >= _session_stars:
		_finish_session()


## A good block moves the level up, a hard block moves it down, anything in between keeps it.
func _evaluate_block() -> void:
	var good_count: int = _block.count(true)
	var accuracy: float = float(good_count) / float(_block.size())
	_block.clear()
	var hold: String = PaceCheck.hold_reason(_block_rts, config.slow_rt_share * _level_params().lifetime * _pace * 1000.0, config.max_rt_variation)
	_block_rts.clear()
	if accuracy >= config.good_block_accuracy:
		_session.judge(true, hold)
	elif accuracy < config.hard_block_accuracy:
		_session.judge(false)
	_apply_level()
	if _yellow_active() and not GameState.has_flag(_yellow_demo_flag()):
		_interrupt_for_yellow_demo.call_deferred()


func _finish_session() -> void:
	_spawn_timer.stop()
	_glow_timer.stop()
	_ship.set_glow(false)
	_set_phase(Phase.DONE)
	var result: GameResult = _make_result()
	_record(result, _level_now(), _level_decisions())
	finished.emit(result)
	if in_playlist:
		return  # the Adventure path shows the walk to the next stop instead

	prompt_label.text = ""
	if _hits > 0:
		summary_label.text = Loc.t("You did it!") + "\n" + Loc.plural(_hits, "You caught 1 star!", "You caught %d stars!")
	else:
		summary_label.text = Loc.t("You did it!\nLet's play again!")
	summary_panel.show()
	Juice.summary_in(summary_panel, summary_label, play_again_button, summary_home_button)
	_play_fx(_tones.celebration())
	Confetti.burst(self)


# --- MiniGame overrides (used for finished games and for games left part-way) ---------------------

## The result so far, built from the current counters.
func _make_result() -> GameResult:
	var result: GameResult = _session.result(Time.get_ticks_msec())
	result.total_trials = _resolved
	result.correct_answers = _hits
	result.incorrect_answers = _false_taps
	result.missed_targets = _misses
	result.correct_inhibitions = _inhibitions
	_add_process_counts(result)
	return result


func _counted_trials() -> int:
	return _resolved


func _is_done() -> bool:
	return _phase == Phase.DONE


# --- Demo ---------------------------------------------------------------------------------------

func _on_help_pressed() -> void:
	if _phase != Phase.PLAY:
		return
	_count_help_request()
	_pause_play()
	await _run_needed_demos(true)
	_begin_play()


## The first time a yellow level is reached mid-session, pause and show how the new rule works.
func _interrupt_for_yellow_demo() -> void:
	if _phase != Phase.PLAY:
		return
	_pause_play()
	await _run_yellow_demo()
	_begin_play()


## `force`: run them even if already seen (the "?" button).
func _run_needed_demos(force: bool) -> void:
	if force or _demo_requested:
		await _run_demo()
	if _yellow_active() and (force or not GameState.has_flag(_yellow_demo_flag())):
		await _run_yellow_demo()


## "Show me how": the finger taps a blue star, then points at a red one and shakes "no".
## Demo stars are not connected to the scoring, so nothing here is recorded.
func _run_demo() -> void:
	_demo_requested = false
	_set_phase(Phase.DEMO)
	var similar: bool = _level_params().similar_distractors
	var blue: SpaceStar = _make_demo_star(true, similar, Vector2(0.28, 0.3))
	var red: SpaceStar = _make_demo_star(false, similar, Vector2(0.72, 0.3))
	prompt_label.text = Loc.t("Tap the blue stars!")
	await _wait(1.0)
	await _until_said()
	await _pointer.tap_at(_center_in_self(blue))
	blue.collect()
	_ship.zap(blue.position + blue.size / 2.0)
	_play_note(0)
	await _wait(0.6)
	var warning: String = Loc.t("Not the purple ones!") if similar else Loc.t("Not the red ones!")
	prompt_label.text = warning
	await _pointer.point_at(_center_in_self(red) + Vector2(0, 50))
	await _pointer.shake()
	red.decline()
	await _wait(0.8)
	await _until_said()
	_pointer.hide()
	prompt_label.text = Loc.t("Your turn!")
	await _wait(1.0)
	await _until_said()
	GameState.set_flag(_demo_flag())


## "Show me how" for the yellow rule: with the glow, tap yellow; without it, leave yellow alone.
func _run_yellow_demo() -> void:
	_set_phase(Phase.DEMO)
	_ship.set_glow(true)
	_play_note(5)
	var first: SpaceStar = _make_demo_star(true, false, Vector2(0.5, 0.3), true)
	prompt_label.text = Loc.t("Glow? Tap yellow!")
	_say(Loc.t("When the rocket glows, tap the yellow stars!"))
	await _wait(1.6)
	await _until_said()
	await _pointer.tap_at(_center_in_self(first))
	first.collect()
	_ship.zap(first.position + first.size / 2.0)
	_play_note(0)
	await _wait(0.8)
	_ship.set_glow(false)
	var second: SpaceStar = _make_demo_star(false, false, Vector2(0.5, 0.3), true)
	prompt_label.text = Loc.t("No glow? Leave yellow!")
	await _wait(1.0)
	await _until_said()
	await _pointer.point_at(_center_in_self(second) + Vector2(0, 50))
	await _pointer.shake()
	second.decline()
	await _wait(0.8)
	_pointer.hide()
	prompt_label.text = Loc.t("Your turn!")
	await _wait(1.0)
	await _until_said()
	GameState.set_flag(_yellow_demo_flag())


func _make_demo_star(target: bool, similar: bool, at: Vector2, yellow: bool = false) -> SpaceStar:
	var star: SpaceStar = SpaceStar.new()
	star.setup(target, similar, 999.0, config.star_size, yellow)
	star.position = Vector2(field.size.x * at.x, field.size.y * at.y) - star.size / 2.0
	star.mouse_filter = Control.MOUSE_FILTER_IGNORE
	field.add_child(star)
	return star


func _center_in_self(control: Control) -> Vector2:
	return control.get_global_rect().get_center() - get_global_rect().position


# --- Helpers ------------------------------------------------------------------------------------

func _set_phase(phase: Phase) -> void:
	_phase = phase
	help_button.disabled = phase != Phase.PLAY


func _place_ship() -> void:
	_ship.position = Vector2((field.size.x - _ship.size.x) / 2.0, field.size.y - _ship.size.y)


func _play_note(step: int) -> void:
	if config.sound_enabled:
		_note_player.stream = _tones.tile_note(step % 6)
		_note_player.play()


func _play_fx(stream: AudioStreamWAV) -> void:
	if config.sound_enabled:
		_fx_player.stream = stream
		_fx_player.play()


func _say(text: String) -> void:
	if config.speak_prompts:
		Speech.say(text)


func _demo_flag() -> String:
	return game_id + ".demo-seen"


func _yellow_demo_flag() -> String:
	return game_id + ".yellow-demo-seen"


## Waits using a child Timer, so pending waits are dropped safely if this scene is freed.
func _wait(seconds: float) -> void:
	var timer: Timer = Timer.new()
	timer.one_shot = true
	add_child(timer)
	timer.start(seconds)
	await timer.timeout
	timer.queue_free()
