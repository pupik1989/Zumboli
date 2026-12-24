extends RefCounted
## ChildReport: every number the parent's Progress panel shows, worked out from results alone.
## Games used (from GameCatalog): "space-focus" and "stop-and-go" are offered to every age group and
## come in that order in the catalog; "switch-sort" has min_group "middle", so for "little" it is
## a played-but-not-offered game; "quest" is a game the app no longer has.

var failures: Array[String] = []
const _NOW: String = "2026-12-20T12:00:00"


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func _r(game_id: String, started_at: String, start_level: int, difficulty_level: int, completed: bool = true, trials: int = 10, good: int = 5, seconds: float = 60.0) -> GameResult:
	var r: GameResult = GameResult.new()
	r.game_id = game_id
	r.started_at = started_at
	r.start_level = start_level
	r.difficulty_level = difficulty_level
	r.completed = completed
	r.total_trials = trials
	r.correct_answers = good
	r.duration_seconds = seconds
	return r


func _now() -> int:
	return int(Time.get_unix_time_from_datetime_string(_NOW))


func _build(results: Array[GameResult], levels: Dictionary = {}, stops: int = 0, focus: String = "", group: String = "little") -> ChildReport:
	return ChildReport.build(results, levels, stops, focus, group, _now(), 0)


func _row(report: ChildReport, game_id: String) -> ChildReport.Row:
	for row: ChildReport.Row in report.rows:
		if row.game_id == game_id:
			return row
	return null


func test_totals() -> void:
	var results: Array[GameResult] = [
		_r("space-focus", "2026-12-18T09:00:00", 1, 1),
		_r("space-focus", "2026-12-20T08:30:00", 1, 1),
		_r("stop-and-go", "2026-12-19T10:00:00", 1, 1),
	]
	var report: ChildReport = _build(results, {}, 7)
	check(report.games_played == 3, "games_played")
	check(is_equal_approx(report.seconds, 180.0), "seconds is the sum")
	check(report.last_played == "2026-12-20T08:30:00", "last_played is the latest start")
	check(report.stops_finished == 7, "stops_finished kept")
	check(report.treasures_found == Adventure.treasures_found(7), "treasures from stops")


func test_rows_in_catalog_order() -> void:
	var results: Array[GameResult] = [
		_r("stop-and-go", "2026-12-19T10:00:00", 1, 1),
		_r("space-focus", "2026-12-18T09:00:00", 1, 1),
		_r("stop-and-go", "2026-12-20T10:00:00", 1, 1),
	]
	var report: ChildReport = _build(results)
	check(report.rows.size() == 2, "two rows")
	check(report.rows[0].game_id == "space-focus" and report.rows[1].game_id == "stop-and-go", "catalog order")
	check(report.rows[0].sessions == 1 and report.rows[1].sessions == 2, "sessions counted")


func test_trend_last_ten_finished() -> void:
	var results: Array[GameResult] = []
	for i: int in 12:
		results.append(_r("space-focus", "2026-12-10T10:%02d:00" % i, 1, 1, true, 20, i))
	# Stopped early, in the middle of the run, with a share nobody else has.
	results.append(_r("space-focus", "2026-12-10T10:05:30", 1, 1, false, 20, 19))
	results.reverse()
	var trend: Array[float] = _row(_build(results), "space-focus").trend
	check(trend.size() == 10, "trend keeps ten")
	var ok: bool = trend.size() == 10
	for i: int in mini(trend.size(), 10):
		ok = ok and is_equal_approx(trend[i], float(i + 2) / 20.0)
	check(ok, "trend is the last ten finished, oldest first")
	check(_row(_build(results), "space-focus").sessions == 13, "sessions include the stopped one")


func test_level_now_rule() -> void:
	var saved: ChildReport = _build([_r("space-focus", "2026-12-18T09:00:00", 2, 3)], {"space-focus": 4})
	check(_row(saved, "space-focus").level_now == 4, "saved level wins")
	var last: ChildReport = _build([_r("space-focus", "2026-12-19T09:00:00", 2, 3), _r("space-focus", "2026-12-18T09:00:00", 2, 5)], {"space-focus": 0})
	check(_row(last, "space-focus").level_now == 3, "else the last difficulty")
	var first: ChildReport = _build([_r("space-focus", "2026-12-19T09:00:00", 3, 0), _r("space-focus", "2026-12-18T09:00:00", 2, 0)])
	check(_row(first, "space-focus").level_now == 2, "else the start level of the first game")
	check(_row(first, "space-focus").start_level == 2, "start level is the first game's")
	var none: ChildReport = _build([_r("space-focus", "2026-12-18T09:00:00", 0, 0)])
	check(_row(none, "space-focus").level_now == 1 and _row(none, "space-focus").start_level == 1, "at least 1")


func test_history_newest_first() -> void:
	var results: Array[GameResult] = [
		_r("space-focus", "2026-12-18T09:00:00", 1, 1),
		_r("stop-and-go", "2026-12-20T09:00:00", 1, 1),
		_r("space-focus", "2026-12-19T09:00:00", 1, 1),
	]
	var history: Array[GameResult] = _build(results).history
	check(history.size() == results.size(), "history has every result")
	var ok: bool = true
	for i: int in range(1, history.size()):
		ok = ok and history[i - 1].started_at > history[i].started_at
	check(ok, "strictly newest first")


func test_unplayed() -> void:
	var report: ChildReport = _build([_r("space-focus", "2026-12-18T09:00:00", 1, 1)], {}, 0, "", "little")
	var want: Array[String] = []
	for game: Dictionary in GameCatalog.GAMES:
		if GameCatalog.allowed_for(game, "little") and str(game["id"]) != "space-focus":
			want.append(str(game["id"]))
	check(report.unplayed == want, "unplayed = allowed minus played, catalog order")
	check(not report.unplayed.has("switch-sort"), "a game not offered to little is not unplayed")


func test_played_game_outside_age_keeps_its_row() -> void:
	var report: ChildReport = _build([_r("switch-sort", "2026-12-18T09:00:00", 1, 1)], {}, 0, "", "little")
	check(_row(report, "switch-sort") != null, "row kept")
	check(not report.unplayed.has("switch-sort"), "not unplayed")


func test_unknown_game_result() -> void:
	var report: ChildReport = _build([_r("removed-game", "2026-12-18T09:00:00", 1, 1)])
	check(report.games_played == 1 and is_equal_approx(report.seconds, 60.0), "counted in totals")
	check(report.history.size() == 1, "in history")
	check(report.rows.is_empty(), "no row")


func test_no_results() -> void:
	var report: ChildReport = _build([], {}, 0, "", "middle")
	check(report.games_played == 0 and report.seconds == 0.0, "zeros")
	check(report.last_played == "", "no last played")
	check(report.rows.is_empty() and report.history.is_empty(), "no rows or history")
	var want: Array[String] = []
	for game: Dictionary in GameCatalog.GAMES:
		if GameCatalog.allowed_for(game, "middle"):
			want.append(str(game["id"]))
	check(report.unplayed == want, "every offered game is unplayed")


func _want_choices(group: String, focus: String) -> Array[String]:
	var want: Array[String] = [""]
	for game: Dictionary in GameCatalog.GAMES:
		if GameCatalog.allowed_for(game, group) or str(game["id"]) == focus:
			want.append(str(game["id"]))
	return want


func test_focus_choices() -> void:
	var report: ChildReport = _build([], {}, 0, "", "little")
	check(report.focus_choices[0] == "", "first is Off")
	check(report.focus_choices == _want_choices("little", ""), "choices = Off plus allowed games, catalog order")
	check(not report.focus_choices.has("switch-sort"), "a game not offered to little is left out")
	var current: ChildReport = _build([], {}, 0, "switch-sort", "little")
	check(current.focus_choices.has("switch-sort"), "...unless it is the current focus")
	check(current.focus_choices == _want_choices("little", "switch-sort"), "choices with the current focus kept")
	var removed: ChildReport = _build([], {}, 0, "quest", "little")
	check(not removed.focus_choices.has("quest"), "a removed game is no choice, even as the saved focus")


func test_week_matches_summary() -> void:
	var results: Array[GameResult] = [
		_r("space-focus", "2026-12-18T09:00:00", 1, 1),
		_r("stop-and-go", "2026-12-19T10:00:00", 1, 1, false),
	]
	var report: ChildReport = _build(results, {}, 0, "", "middle")
	check(report.week == WeeklySummary.build(results, _now(), 0, "middle"), "week = WeeklySummary.build")
	check(report.minutes_by_day == WeeklySummary.minutes_by_day(results, _now(), 0), "minutes by day")
	check(report.minutes_by_family == WeeklySummary.minutes_by_family(results, _now()), "minutes by family")


func test_game_state_child_report() -> void:
	# Read-only: uses the active child's saved results and path as they are.
	var id: String = str(GameState.active_player()["playerId"])
	var report: ChildReport = GameState.child_report(id, _now(), 0)
	check(report.games_played == GameState.results_for(id).size(), "games_played from saved results")
	check(report.stops_finished == GameState.adventure_view(id).current(), "stops from the path")


func test_removed_game_keeps_its_name_in_history() -> void:
	var report: ChildReport = _build([_r("garden-row", "2026-12-18T09:00:00", 1, 1)])
	check(report.history.size() == 1 and report.rows.is_empty(), "its session stays in the history, without a row")
	check(GameCatalog.title_of("garden-row") == "Garden Row", "shown by name, not by id")
	check(GameCatalog.title_of("tower-stack") == "Tower Stack", "a game the app has")
	for group: String in AgeGroups.ORDER:
		var plain: Array[String] = PathPlanner.games(40, 7, [], group)
		check(PathPlanner.games(40, 7, [{"from": 0, "game": "quest"}], group) == plain, "as a saved focus it changes nothing (%s)" % group)


## The path of a child who played games the app no longer has: every stop still shows a game.
func test_removed_games_on_finished_stops() -> void:
	var path: Dictionary = Adventure.empty_path(7)
	path["step"] = 4
	path["stops"] = [{"step": 0, "gameId": "freeze-animals"}, {"step": 1, "gameId": "opposite-day"},
		{"step": 2, "gameId": "maze-mouse"}, {"step": 3, "gameId": "sound-stop", "skipped": true}]
	path["focus"] = [{"from": 1, "game": "opposite-day"}]
	for group: String in AgeGroups.ORDER:
		var adventure: Adventure = Adventure.new(path, group)
		for step: int in 30:
			check(not GameCatalog.find(adventure.game_at(step)).is_empty(), "%s: stop %d has a game" % [group, step])
		check(adventure.game_at(2) == "maze-mouse", "a stop with a game the app has keeps it")
		check(adventure.stop_state(0) == Adventure.StopState.PLAYED, "still a finished stop")
		check(adventure.stop_state(3) == Adventure.StopState.SKIPPED, "still a skipped stop")
		check(adventure.focus().is_empty(), "no focus on a removed game")
	check(GameCatalog.title_of("opposite-day") == "Opposite Day", "history shows the name")
	check(GameCatalog.title_of("sound-stop") == "Sound Stop", "history shows Sound Stop")
	check(GameCatalog.title_of("memory-challenge") == "Memory Challenge", "history shows Memory Challenge")


## A path saved before game families had Memory Challenge on it: Picture Pairs stands in for it.
func test_memory_challenge_gone_from_old_paths() -> void:
	var path: Dictionary = Adventure.empty_path(7)
	path["step"] = 20
	path["familiesFrom"] = 20
	path["stops"] = [{"step": 0, "gameId": "memory-challenge"}]
	path["focus"] = [{"from": 5, "game": "memory-challenge"}]
	for group: String in AgeGroups.ORDER:
		var adventure: Adventure = Adventure.new(path, group)
		for step: int in 40:
			check(not GameCatalog.find(adventure.game_at(step)).is_empty(), "%s: stop %d has a game" % [group, step])
		check(adventure.stop_state(0) == Adventure.StopState.PLAYED, "still a finished stop")
		check(adventure.focus().is_empty(), "no focus on a removed game")
