extends RefCounted
## Adventure, the rules of a child's Adventure path, checked on plain Dictionaries: no GameState,
## no scene tree, no save file.

var failures: Array[String] = []


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func _path(step: int) -> Dictionary:
	var p: Dictionary = Adventure.empty_path(1234)
	p["step"] = step
	return p


func test_empty_path() -> void:
	var p: Dictionary = Adventure.empty_path(7)
	check(p == {"step": 0, "seed": 7, "stops": [], "focus": [], "familiesFrom": 0}, "empty path shape")


func test_ahead_comes_from_planner() -> void:
	var a: Adventure = Adventure.new(_path(0), "")
	for s: int in 12:
		check(a.game_at(s) == PathPlanner.game_at(s, 1234, [], "", 0), "stop %d planned" % s)


func test_finished_stop_keeps_its_game() -> void:
	var p: Dictionary = _path(0)
	var a: Adventure = Adventure.new(p, "")
	var played: String = "memory-challenge" if a.game_at(0) != "memory-challenge" else "space-focus"
	check(a.finish(0, played, "2026-12-19T10:00:00", "2026-12-19T10:05:00"), "current stop finishes")
	check(int(p["step"]) == 1, "moved on")
	check(a.game_at(0) == played, "history wins over the planner")
	check(Adventure.new(p, "").game_at(0) == played, "a fresh module agrees")


func test_finish_only_current() -> void:
	var p: Dictionary = _path(3)
	var a: Adventure = Adventure.new(p, "")
	check(not a.finish(2, "space-focus", "a", "b"), "old stop")
	check(not a.finish(4, "space-focus", "a", "b"), "future stop")
	check(int(p["step"]) == 3 and (p["stops"] as Array).is_empty(), "nothing changed")


func test_skip_only_current() -> void:
	var p: Dictionary = _path(2)
	var a: Adventure = Adventure.new(p, "")
	var planned: String = Adventure.new(_path(2), "").game_at(2)
	check(a.skip(2, "now"), "current stop skips")
	var rec: Dictionary = (p["stops"] as Array).back()
	check(int(rec["step"]) == 2 and bool(rec["skipped"]) and str(rec["gameId"]) == planned, "skip record")
	check(not a.skip(2, "now"), "same stop twice")
	check(int(p["step"]) == 3, "moved once")
	check(a.stop_state(2) == Adventure.StopState.SKIPPED and a.stop_state(1) != Adventure.StopState.SKIPPED, "knows skipped")


func test_focus_starts_after_current() -> void:
	var p: Dictionary = _path(5)
	var a: Adventure = Adventure.new(p, "")
	var at_five: String = a.game_at(5)
	check(a.set_focus("space-focus"), "focus set")
	check(a.focus() == "space-focus", "focus read back")
	check(int(((p["focus"] as Array).back() as Dictionary)["from"]) == 6, "starts after the current stop")
	check(a.game_at(5) == at_five, "current stop keeps its game")
	check(not a.set_focus("space-focus"), "same focus is a no-op")
	check(not a.set_focus("no-such-game"), "unknown game is a no-op")
	check(a.set_focus(""), "clearing focus works")


func test_stops_since_counts_played_only() -> void:
	var a: Adventure = Adventure.new(_path(0), "")
	a.finish(0, a.game_at(0), "s", "2026-12-18T09:00:00")
	a.skip(1, "2026-12-18T09:10:00")
	a.finish(2, a.game_at(2), "s", "2026-12-01T09:00:00")
	check(a.stops_since("2026-12-12T00:00:00") == 1, "one played stop this week")


func test_stop_states() -> void:
	var p: Dictionary = Adventure.empty_path(1234)
	var a: Adventure = Adventure.new(p, "")
	check(a.finish(0, a.game_at(0), "s", "2026-12-19T10:00:00"), "stop 0 played")
	check(a.skip(1, "2026-12-19T10:10:00"), "stop 1 skipped")
	check(a.stop_state(-1) == Adventure.StopState.LOCKED, "below 0 is locked")
	check(a.stop_state(0) == Adventure.StopState.PLAYED, "played")
	check(a.stop_state(1) == Adventure.StopState.SKIPPED, "skipped")
	check(a.stop_state(2) == Adventure.StopState.CURRENT, "current")
	check(a.stop_state(3) == Adventure.StopState.COMING_UP, "1 ahead")
	check(a.stop_state(4) == Adventure.StopState.COMING_UP, "2 ahead")
	check(a.stop_state(5) == Adventure.StopState.LOCKED, "3 ahead is locked")


func test_old_and_unknown_records() -> void:
	var old: Dictionary = {"step": 2, "seed": 1234, "stops": [
		{"step": 0, "gameId": "removed-game", "completedAt": "x"},
		{"step": 1, "gameId": "removed-game", "skipped": true, "completedAt": "x"}]}
	var a: Adventure = Adventure.new(old, "")
	check(a.game_at(0) == PathPlanner.game_at(0, 1234, [], "", 0), "unknown gameId falls back to the planner")
	check(a.stop_state(0) == Adventure.StopState.PLAYED, "unknown game, played")
	check(a.stop_state(1) == Adventure.StopState.SKIPPED, "unknown game, skipped")
	check(a.current() == 2, "missing keys load")


func test_focus_clears_the_plan() -> void:
	var p: Dictionary = Adventure.empty_path(1234)
	p["step"] = 5
	var a: Adventure = Adventure.new(p, "")
	var at_five: String = a.game_at(5)
	for s: int in 20:
		a.game_at(s)  # fill the stored plan
	check(a.set_focus("space-focus"), "focus set")
	check(a.game_at(5) == at_five, "current stop keeps its game")
	var fresh: Adventure = Adventure.new(p, "")
	for s: int in 20:
		check(a.game_at(s) == fresh.game_at(s), "stop %d follows the new focus" % s)


func test_ticket_is_for_the_current_stop() -> void:
	var p: Dictionary = Adventure.empty_path(1234)
	p["step"] = 4
	var t: PathTicket = Adventure.new(p, "").ticket("p1")
	check(t.player_id == "p1" and t.step == 4 and t.game_id == Adventure.new(p, "").game_at(4), "ticket for stop 4")


func test_accept_rules() -> void:
	var p: Dictionary = Adventure.empty_path(1234)
	var a: Adventure = Adventure.new(p, "")
	var t: PathTicket = a.ticket("p1")
	var left: GameResult = _result(t.game_id, false)
	check(a.accept(t, "p1", left, "now") == 0 and a.current() == 0, "left part-way: step reported, child stays")
	check(a.accept(t, "p2", _result(t.game_id, true), "now") == -1 and a.current() == 0, "other child: nothing")
	check(a.accept(t, "p1", _result("other-game", true), "now") == -1 and a.current() == 0, "other game: nothing")
	check(a.accept(null, "p1", _result(t.game_id, true), "now") == -1, "no ticket: nothing")
	check(a.accept(t, "p1", _result(t.game_id, true), "now") == 0 and a.current() == 1, "finished: moved on")
	check(a.accept(t, "p1", _result(t.game_id, true), "now") == 0 and a.current() == 1, "stale ticket: step reported, not moved twice")


func test_skip_on() -> void:
	var a: Adventure = Adventure.new(Adventure.empty_path(1), "")
	check(a.skip_on(), "skip defaults on")
	a.set_skip_on(false)
	check(not a.skip_on(), "turned off")


func test_many_stops() -> void:
	var count: int = 2000
	var p: Dictionary = _path(count)
	var games: Array[String] = ["memory-challenge", "space-focus"]
	for step: int in count:
		var record: Dictionary = {"step": step, "gameId": games[step % 2], "completedAt": "x"}
		if step % 3 == 0:
			record["skipped"] = true
		(p["stops"] as Array).append(record)
	var a: Adventure = Adventure.new(p, "")
	var wrong: int = 0
	for step: int in count:
		var want: Adventure.StopState = Adventure.StopState.SKIPPED if step % 3 == 0 else Adventure.StopState.PLAYED
		if a.stop_state(step) != want or a.game_at(step) != games[step % 2]:
			wrong += 1
	check(wrong == 0, "every one of %d stops reads right (%d wrong)" % [count, wrong])
	check(a.stop_state(count) == Adventure.StopState.CURRENT, "then the current stop")


func test_duplicate_records() -> void:
	var p: Dictionary = _path(3)
	p["stops"] = [
		{"step": 0, "gameId": "memory-challenge", "completedAt": "a"},
		{"step": 0, "gameId": "space-focus", "completedAt": "b"},
		{"step": 1, "gameId": "space-focus", "skipped": true, "completedAt": "c"},
		{"step": 1, "gameId": "memory-challenge", "completedAt": "d"},
		{"step": 2, "gameId": "memory-challenge", "completedAt": "e"},
		{"step": 2, "gameId": "no-such-game", "completedAt": "f"},
		{"step": 7, "gameId": "space-focus", "completedAt": "g"},
		{"step": -1, "gameId": "space-focus", "completedAt": "h"},
	]
	var a: Adventure = Adventure.new(p, "")
	check(a.game_at(0) == "space-focus", "the last known game wins")
	check(a.stop_state(0) == Adventure.StopState.PLAYED, "not skipped")
	check(a.game_at(1) == "memory-challenge", "the last record's game, though an earlier one skipped")
	check(a.stop_state(1) == Adventure.StopState.SKIPPED, "any skipped record skips the stop")
	check(a.game_at(2) == "memory-challenge", "an unknown game does not hide the known one")
	check(a.game_at(3) == PathPlanner.game_at(3, 1234, [], "", 0), "records past the current stop are ignored")


func test_questions_do_not_write() -> void:
	var p: Dictionary = {"step": 0, "seed": 5}
	var a: Adventure = Adventure.new(p, "")
	a.stops_since("")
	a.stop_state(0)
	a.game_at(0)
	check(not p.has("stops"), "reading leaves the Dictionary alone")
	a.finish(0, "space-focus", "s", "n")
	check(p.has("stops") and a.stop_state(0) == Adventure.StopState.PLAYED, "finish makes the list and shows at once")


func test_treasure_rule() -> void:
	check(Adventure.TREASURE_EVERY == 5, "a treasure every fifth stop")
	check(not Adventure.is_treasure(3) and Adventure.is_treasure(4) and Adventure.is_treasure(9), "stops 5 and 10 (counting from 1)")
	check(Adventure.treasures_found(4) == 0 and Adventure.treasures_found(5) == 1 and Adventure.treasures_found(12) == 2, "found once passed")


func _result(game_id: String, completed: bool) -> GameResult:
	var r: GameResult = GameResult.new()
	r.game_id = game_id
	r.started_at = "2026-12-19T10:00:00"
	r.completed = completed
	return r
