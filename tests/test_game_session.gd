extends RefCounted
## GameSession, one run of a game: its difficulty ladder, timing and reaction times, and the part of
## the GameResult every game shares. Checked without a scene, GameState or the clock.

var failures: Array[String] = []


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func _plan(start: int, fast: bool = false) -> Dictionary:
	return {"start": start, "min": 1, "max": 10, "pace": 1.0, "fastStart": fast, "group": "",
		"decisions": [{"trial": 0, "from": start, "to": start, "reason": "plan"}]}


func test_starts_at_the_plans_level_within_the_ladder() -> void:
	check(GameSession.new("g", _plan(3), 1, 5, 2, 1).level() == 3, "plan start")
	check(GameSession.new("g", _plan(9), 1, 5, 2, 1).level() == 5, "kept within the game's ladder")
	var session: GameSession = GameSession.new("g", _plan(3), 1, 5, 2, 1)
	check(session.decisions().size() == 1, "the plan's decisions are logged")


func test_judge_moves_the_level_and_keeps_the_highest() -> void:
	var session: GameSession = GameSession.new("g", _plan(2), 1, 5, 2, 1)
	session.judge(true)
	session.judge(true)
	check(session.level() == 3, "two good in a row: up")
	session.judge(false)
	check(session.level() == 2, "a hard one: down")
	var result: GameResult = session.result(0)
	check(result.start_level == 2 and result.difficulty_level == 2 and result.max_level_reached == 3, "start, end and highest level")


func test_a_held_step_up_stays() -> void:
	var session: GameSession = GameSession.new("g", _plan(2), 1, 5, 2, 1)
	session.judge(true, "slow")
	session.judge(true, "slow")
	check(session.level() == 2, "held: no step up")


func test_fast_start_climbs_after_one() -> void:
	var session: GameSession = GameSession.new("g", _plan(2, true), 1, 5, 2, 1)
	session.judge(true)
	check(session.level() == 3, "first sessions climb after one good")


func test_result_has_the_shared_fields() -> void:
	var session: GameSession = GameSession.new("space-focus", _plan(2), 1, 5, 2, 1)
	session.begin("2026-12-19T10:00:00", 1000)
	for ms: float in [400.0, 600.0, 500.0]:
		session.add_reaction_time(ms)
	var result: GameResult = session.result(4500)
	check(result.game_id == "space-focus" and result.started_at == "2026-12-19T10:00:00", "game and start")
	check(is_equal_approx(result.duration_seconds, 3.5), "duration from begin")
	check(is_equal_approx(result.average_reaction_time_ms, 500.0), "average reaction time")
	check(is_equal_approx(result.reaction_time_sd_ms, 100.0), "spread of reaction times")
	check(session.reaction_time_count() == 3, "reaction times kept for the game's own checks")


func test_a_new_session_starts_clean() -> void:
	var session: GameSession = GameSession.new("g", _plan(2), 1, 5, 2, 1)
	var result: GameResult = session.result(0)
	check(result.average_reaction_time_ms == 0.0 and result.reaction_time_sd_ms == 0.0, "no times yet: zeros")
	check(result.max_level_reached == 2, "highest is the start")


func test_a_game_without_a_session_has_no_level_or_changes() -> void:
	var game: MiniGame = MiniGame.new()
	check(game._level_now() == 0, "no level yet")
	var decisions: Array[Dictionary] = game._level_decisions()
	check(decisions.is_empty(), "no changes yet")
	game.free()


func test_reaction_times_of_a_round_can_be_dropped() -> void:
	var session: GameSession = GameSession.new("g", _plan(2), 1, 5, 2, 1)
	session.add_reaction_time(100.0)
	var mark: int = session.reaction_time_count()
	session.add_reaction_time(300.0)
	session.add_reaction_time(500.0)
	check(session.reaction_times_since(mark) == [300.0, 500.0], "this round's times")
	session.drop_reaction_times_since(mark)
	check(session.reaction_time_count() == 1 and is_equal_approx(session.result(0).average_reaction_time_ms, 100.0), "the round's times are gone")
	check(session.correct_streak() == 0, "streak readable without the staircase")
