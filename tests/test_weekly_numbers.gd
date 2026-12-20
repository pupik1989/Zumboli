extends RefCounted
## The week's numbers the parent area and the play-time limit read (WeeklySummary): minutes per
## local day and per area, worked out in one place.

var failures: Array[String] = []


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func _result(game_id: String, unix: int, seconds: float) -> GameResult:
	return GameResult.from_dict({"gameId": game_id, "startedAt": Time.get_datetime_string_from_unix_time(unix), "durationSeconds": seconds})


func test_minutes_by_day_today_last() -> void:
	var now: int = Time.get_unix_time_from_datetime_string("2026-12-19T12:00:00")
	var results: Array[GameResult] = [
		_result("space-focus", now - 3600, 300.0),
		_result("space-focus", now - 86400, 120.0),
		_result("space-focus", now - 8 * 86400, 600.0),
		GameResult.from_dict({"gameId": "space-focus", "startedAt": "", "durationSeconds": 60.0}),
	]
	var days: Array[float] = WeeklySummary.minutes_by_day(results, now, 0)
	check(days.size() == 7, "seven days")
	check(is_equal_approx(days[6], 5.0) and is_equal_approx(days[5], 2.0), "today and yesterday")
	check(is_equal_approx(days[0] + days[1] + days[2] + days[3] + days[4], 0.0), "older days empty; a week ago not counted")


func test_minutes_by_day_uses_the_local_day() -> void:
	var now: int = Time.get_unix_time_from_datetime_string("2026-12-19T01:00:00")
	var results: Array[GameResult] = [_result("space-focus", now - 2 * 3600, 60.0)]
	check(is_equal_approx(WeeklySummary.minutes_by_day(results, now, 0)[5], 1.0), "UTC: yesterday")
	check(is_equal_approx(WeeklySummary.minutes_by_day(results, now, 180)[6], 1.0), "3 hours east: today")


func test_minutes_by_family_last_week_only() -> void:
	var now: int = Time.get_unix_time_from_datetime_string("2026-12-19T12:00:00")
	var family: String = GameCatalog.family_of("space-focus")
	var results: Array[GameResult] = [_result("space-focus", now - 3600, 120.0), _result("space-focus", now - 9 * 86400, 600.0)]
	var minutes: Dictionary[String, float] = WeeklySummary.minutes_by_family(results, now)
	check(is_equal_approx(minutes.get(family, 0.0), 2.0), "this week's minutes in the game's area")
