extends RefCounted
## AdventurePath, the rules of a child's Adventure path, checked on plain Dictionaries: no GameState,
## no scene tree, no save file.

var failures: Array[String] = []


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func _path(step: int) -> Dictionary:
	var p: Dictionary = AdventurePath.empty(1234)
	p["step"] = step
	return p


func test_empty_path() -> void:
	var p: Dictionary = AdventurePath.empty(7)
	check(p == {"step": 0, "seed": 7, "stops": [], "focus": [], "familiesFrom": 0}, "empty path shape")


func test_ahead_comes_from_planner() -> void:
	var p: Dictionary = _path(0)
	for s: int in 12:
		check(AdventurePath.game_at(p, s, "") == PathPlanner.game_at(s, 1234, [], "", 0), "stop %d planned" % s)


func test_finished_stop_keeps_its_game() -> void:
	var p: Dictionary = _path(0)
	var played: String = "memory-challenge" if AdventurePath.game_at(p, 0, "") != "memory-challenge" else "space-focus"
	check(AdventurePath.finish(p, 0, played, "2026-12-19T10:00:00", "2026-12-19T10:05:00"), "current stop finishes")
	check(int(p["step"]) == 1, "moved on")
	check(AdventurePath.game_at(p, 0, "") == played, "history wins over the planner")
	check(AdventurePath.view(p, "").game_at(0) == played, "snapshot agrees")


func test_finish_only_current() -> void:
	var p: Dictionary = _path(3)
	check(not AdventurePath.finish(p, 2, "space-focus", "a", "b"), "old stop")
	check(not AdventurePath.finish(p, 4, "space-focus", "a", "b"), "future stop")
	check(int(p["step"]) == 3 and (p["stops"] as Array).is_empty(), "nothing changed")


func test_skip_only_current() -> void:
	var p: Dictionary = _path(2)
	check(AdventurePath.skip(p, 2, "", "now"), "current stop skips")
	var rec: Dictionary = (p["stops"] as Array).back()
	check(int(rec["step"]) == 2 and bool(rec["skipped"]) and str(rec["gameId"]) == AdventurePath.game_at(_path(2), 2, ""), "skip record")
	check(not AdventurePath.skip(p, 2, "", "now"), "same stop twice")
	check(int(p["step"]) == 3, "moved once")
	var snap: PathSnapshot = AdventurePath.view(p, "")
	check(snap.is_skipped(2) and not snap.is_skipped(1), "snapshot knows skipped")


func test_focus_starts_after_current() -> void:
	var p: Dictionary = _path(5)
	var at_five: String = AdventurePath.game_at(p, 5, "")
	check(AdventurePath.set_focus(p, "space-focus"), "focus set")
	check(AdventurePath.focus(p) == "space-focus", "focus read back")
	check(int(((p["focus"] as Array).back() as Dictionary)["from"]) == 6, "starts after the current stop")
	check(AdventurePath.game_at(p, 5, "") == at_five, "current stop keeps its game")
	check(not AdventurePath.set_focus(p, "space-focus"), "same focus is a no-op")
	check(not AdventurePath.set_focus(p, "no-such-game"), "unknown game is a no-op")
	check(AdventurePath.set_focus(p, ""), "clearing focus works")


func test_old_and_unknown_records() -> void:
	var old: Dictionary = {"step": 1, "seed": 1234, "stops": [{"step": 0, "gameId": "removed-game", "completedAt": "x"}]}
	check(AdventurePath.game_at(old, 0, "") == PathPlanner.game_at(0, 1234, [], "", 0), "unknown gameId falls back to the planner")
	check(AdventurePath.view(old, "").current == 1, "missing keys load")


func test_stops_since_counts_played_only() -> void:
	var p: Dictionary = _path(0)
	AdventurePath.finish(p, 0, AdventurePath.game_at(p, 0, ""), "s", "2026-12-18T09:00:00")
	AdventurePath.skip(p, 1, "", "2026-12-18T09:10:00")
	AdventurePath.finish(p, 2, AdventurePath.game_at(p, 2, ""), "s", "2026-12-01T09:00:00")
	check(AdventurePath.view(p, "").stops_since("2026-12-12T00:00:00") == 1, "one played stop this week")


func test_snapshot_is_a_copy() -> void:
	var p: Dictionary = _path(0)
	var snap: PathSnapshot = AdventurePath.view(p, "")
	AdventurePath.skip(p, 0, "", "now")
	check(snap.current == 0 and not snap.is_skipped(0), "snapshot does not change with the path")
