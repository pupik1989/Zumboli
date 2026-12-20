extends RefCounted
## GameResult reads a saved result back (one typed reader, so the string keys live in one place).

var failures: Array[String] = []


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func test_round_trip() -> void:
	var r: GameResult = GameResult.new()
	r.game_id = "memory-challenge"
	r.started_at = "2026-12-19T10:00:00"
	r.duration_seconds = 61.5
	r.start_level = 2
	r.difficulty_level = 3
	r.max_level_reached = 4
	r.total_trials = 10
	r.correct_answers = 7
	r.incorrect_answers = 2
	r.missed_targets = 1
	r.correct_inhibitions = 1
	r.premature_responses = 1
	r.average_reaction_time_ms = 640.0
	r.reaction_time_sd_ms = 80.0
	r.completed = false
	r.help_requests = 1
	r.hints_shown = 2
	r.error_types = {"order": 2}
	r.extra = {"wins": 1}
	check(GameResult.from_dict(r.to_dict()).to_dict() == r.to_dict(), "round trip keeps every key")


func test_from_dict_reads_saved_extras() -> void:
	var d: Dictionary = GameResult.new().to_dict()
	d["pathStep"] = 4
	d["sessionId"] = "s1"
	var r: GameResult = GameResult.from_dict(d)
	check(r.path_step == 4 and r.session_id == "s1", "path step and session id read")
	check(GameResult.from_dict(GameResult.new().to_dict()).path_step == -1, "no path step: -1")
	check(not GameResult.from_dict(d).to_dict().has("pathStep"), "to_dict does not write pathStep")


func test_from_dict_old_save_defaults() -> void:
	var r: GameResult = GameResult.from_dict({"gameId": "space-focus", "startedAt": "x", "errorTypes": "bad"})
	check(r.completed, "missing completed: finished")
	check(r.total_trials == 0 and r.duration_seconds == 0.0, "missing numbers: 0")
	check(r.error_types.is_empty(), "errorTypes not a Dictionary: empty")
	check(GameResult.from_dict({}).game_id == "", "empty dict loads")


func test_good_share() -> void:
	var r: GameResult = GameResult.from_dict({"totalTrials": 10, "correctAnswers": 6, "correctInhibitions": 2})
	check(is_equal_approx(r.good_share(), 0.8), "right answers plus held-back taps")
	check(GameResult.from_dict({}).good_share() == 0.0, "no trials: 0")
	check(is_equal_approx(AbilityEngine.good_share({"totalTrials": 4, "correctAnswers": 1}), 0.25), "AbilityEngine agrees")
