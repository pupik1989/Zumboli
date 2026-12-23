extends TrialStreamGame
## Space Focus (sustained and selective attention): tap the blue stars, let the red ones float by.
## Each star is one trial. Difficulty is checked after every block of stars and moves one level
## at a time on the ladder in SpaceFocusConfig; each level changes a single parameter.
## No visible timer, no score to beat; wrong taps just make the star wobble away.
## Top levels add the conditional rule (older children): yellow stars may be tapped only while the
## rocket glows. The glow never changes while a yellow star is on screen, so each star has one answer.

const _BACKDROP: GDScript = preload("res://scenes/games/space_focus/space_backdrop.gd")
const _FIRST_SPAWN_DELAY: float = 0.6
const _SHIP_ZONE: float = 170.0
const _EDGE: float = 16.0
const _SPOT_TRIES: int = 14
const _MAX_SAME_KIND_IN_A_ROW: int = 2

var _ship: SpaceShip
var _rule_hint: RuleHint
var _spawn_timer: Timer
var _glow_timer: Timer
var _stars: Array[SpaceStar] = []


func _ready() -> void:
	_rule_hint = RuleHint.new()
	_build_stream_screen(_BACKDROP.new() as Control, _rule_hint)
	_ship = SpaceShip.new()
	field.add_child(_ship)
	field.resized.connect(_place_ship)
	_spawn_timer = _make_timer(_on_spawn_timer)
	_glow_timer = _make_timer(_on_glow_timer)
	_start_session()


func _prepare_session() -> void:
	await super._prepare_session()
	_place_ship()


func _rules() -> SpaceFocusConfig:
	return config as SpaceFocusConfig


func _say_rule() -> void:
	prompt_label.text = Loc.t("Tap the blue stars!")
	if _has_extra_rule():
		_say(Loc.t("Tap the blue stars. Yellow ones only when the rocket glows!"))
	else:
		_say(Loc.t("Tap the blue stars!"))


func _start_stream() -> void:
	if _has_extra_rule():
		_start_glow_cycle()
	_spawn_timer.start(_FIRST_SPAWN_DELAY)


func _stop_stream() -> void:
	_spawn_timer.stop()
	_glow_timer.stop()
	_ship.set_glow(false)


func _put_away() -> int:
	var count: int = _stars.size()
	for star: SpaceStar in _stars:
		star.vanish()
	_stars.clear()
	return count


func _level_params() -> SpaceFocusLevel:
	return _rules().levels[_session.level() - 1]


## Yellow stars: the rule that only the top levels have.
func _has_extra_rule() -> bool:
	return _level_params().yellow_ratio > 0.0


func _extra_demo_flag() -> String:
	return game_id + ".yellow-demo-seen"


func _time_window() -> float:
	return _level_params().lifetime


func _apply_level() -> void:
	_rule_hint.set_rules(_level_params().similar_distractors, _has_extra_rule())
	if not _has_extra_rule():
		_glow_timer.stop()
		_ship.set_glow(false)
	elif is_playing() and _glow_timer.is_stopped():
		_start_glow_cycle()


# --- Glow (yellow-star rule) --------------------------------------------------------------------

func _start_glow_cycle() -> void:
	_ship.set_glow(false)
	_glow_timer.start(_rules().glow_off_time)


## Toggles the glow, but only when no yellow star is on screen (each yellow star keeps one answer).
func _on_glow_timer() -> void:
	if not is_playing() or not _has_extra_rule():
		return
	for star: SpaceStar in _stars:
		if star.is_yellow:
			_glow_timer.start(0.5)
			return
	var on: bool = not _ship.is_glowing()
	_ship.set_glow(on)
	if on:
		_play_note(5)
	_glow_timer.start(_rules().glow_on_time if on else _rules().glow_off_time)


# --- Spawning -----------------------------------------------------------------------------------

func _on_spawn_timer() -> void:
	if not is_playing():
		return
	var params: SpaceFocusLevel = _level_params()
	if _more_to_show() and _stars.size() < params.max_on_screen:
		_spawn_star(params)
	if _more_to_show():
		_spawn_timer.start(params.spawn_interval * _pace)


func _spawn_star(params: SpaceFocusLevel) -> void:
	var star: SpaceStar = SpaceStar.new()
	var yellow: bool = params.yellow_ratio > 0.0 and randf() < params.yellow_ratio
	var target: bool
	if yellow:
		target = _ship.is_glowing()
		_note_kind(target)
	else:
		target = _choose_go(params.distractor_ratio, _MAX_SAME_KIND_IN_A_ROW, _MAX_SAME_KIND_IN_A_ROW)
	star.setup(target, params.similar_distractors, params.lifetime * _pace, _rules().star_size, yellow)
	star.position = _free_spot()
	star.tapped.connect(_on_star_tapped)
	star.expired.connect(_on_star_expired)
	field.add_child(star)
	field.move_child(_ship, -1)
	_stars.append(star)
	_target_shown()


## A random spot in the open sky above the ship, as far from other stars as we can find.
func _free_spot() -> Vector2:
	var max_x: float = maxf(_EDGE, field.size.x - _rules().star_size - _EDGE)
	var max_y: float = maxf(_EDGE, field.size.y - _rules().star_size - _SHIP_ZONE)
	var best: Vector2 = Vector2(_EDGE, _EDGE)
	var best_distance: float = -1.0
	for i: int in _SPOT_TRIES:
		var spot: Vector2 = Vector2(randf_range(_EDGE, max_x), randf_range(_EDGE, max_y))
		var nearest: float = INF
		for star: SpaceStar in _stars:
			nearest = minf(nearest, spot.distance_to(star.position))
		if nearest >= _rules().star_size * 1.2:
			return spot
		if nearest > best_distance:
			best_distance = nearest
			best = spot
	return best


# --- Responses ----------------------------------------------------------------------------------

func _on_star_tapped(star: SpaceStar) -> void:
	if not is_playing():
		return
	_stars.erase(star)
	if star.is_target:
		star.collect()
		_ship.zap(star.position + star.size / 2.0)
		_tapped_go(star.spawned_ms)
		return
	star.decline()
	if star.is_yellow:
		_tapped_stop("tapYellowNoGlow")  # a yellow star while the rocket wasn't glowing
	else:
		_tapped_stop("tapPurple" if star.is_similar else "tapRed")


func _on_star_expired(star: SpaceStar) -> void:
	if not is_playing():
		return
	_stars.erase(star)
	if star.is_target and config.show_missed_targets:
		star.show_missed()
	_ran_out(star.is_target)


## The line under "You did it!".
func _summary_text() -> String:
	if _hits > 0:
		return Loc.plural(_hits, "You caught 1 star!", "You caught %d stars!")
	return Loc.t("Let's play again!")


# --- Demo ---------------------------------------------------------------------------------------

## "Show me how": the finger taps a blue star, then points at a red one and shakes "no".
## Demo stars are not connected to the scoring, so nothing here is recorded.
func _run_demo() -> void:
	var similar: bool = _level_params().similar_distractors
	var blue: SpaceStar = _make_demo_star(true, similar, Vector2(0.28, 0.3))
	var red: SpaceStar = _make_demo_star(false, similar, Vector2(0.72, 0.3))
	prompt_label.text = Loc.t("Tap the blue stars!")
	await _demo_wait(1.0)
	await _until_said()
	await _pointer.tap_at(_center_in_self(blue))
	blue.collect()
	_ship.zap(blue.position + blue.size / 2.0)
	_play_note(0)
	await _demo_wait(0.6)
	var warning: String = Loc.t("Not the purple ones!") if similar else Loc.t("Not the red ones!")
	prompt_label.text = warning
	await _pointer.point_at(_center_in_self(red) + Vector2(0, 50))
	await _pointer.shake()
	red.decline()
	await _demo_wait(0.8)
	await _until_said()


## "Show me how" for the yellow rule: with the glow, tap yellow; without it, leave yellow alone.
func _run_extra_demo() -> void:
	_ship.set_glow(true)
	_play_note(5)
	var first: SpaceStar = _make_demo_star(true, false, Vector2(0.5, 0.3), true)
	prompt_label.text = Loc.t("Glow? Tap yellow!")
	_say(Loc.t("When the rocket glows, tap the yellow stars!"))
	await _demo_wait(1.6)
	await _pointer.tap_at(_center_in_self(first))
	first.collect()
	_ship.zap(first.position + first.size / 2.0)
	_play_note(0)
	await _demo_wait(0.8)
	await _until_said()
	_ship.set_glow(false)
	var second: SpaceStar = _make_demo_star(false, false, Vector2(0.5, 0.3), true)
	prompt_label.text = Loc.t("No glow? Leave yellow!")
	await _demo_wait(1.0)
	await _until_said()
	await _pointer.point_at(_center_in_self(second) + Vector2(0, 50))
	await _pointer.shake()
	second.decline()
	await _demo_wait(0.8)


func _make_demo_star(target: bool, similar: bool, at: Vector2, yellow: bool = false) -> SpaceStar:
	var star: SpaceStar = SpaceStar.new()
	star.setup(target, similar, 999.0, _rules().star_size, yellow)
	star.position = Vector2(field.size.x * at.x, field.size.y * at.y) - star.size / 2.0
	star.mouse_filter = Control.MOUSE_FILTER_IGNORE
	field.add_child(star)
	return star


# --- Helpers ------------------------------------------------------------------------------------

func _place_ship() -> void:
	_ship.position = Vector2((field.size.x - _ship.size.x) / 2.0, field.size.y - _ship.size.y)
