extends RefCounted
## The Adventure path's ticket: PathMap gets one for the stop the child stands on, the game carries
## it, and record_session moves the child on only for a finished run of that ticket's stop.
## Every test puts the active child's data back as it was (test user folder only).

var failures: Array[String] = []
var _id: String = ""
var _saved: Dictionary = {}


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func setup(_host: Node) -> void:
	_id = str(GameState.active_player()["playerId"])
	_saved = (GameState._player_data[_id] as Dictionary).duplicate(true)


func teardown() -> void:
	var data: Dictionary = GameState._player_data[_id]
	data.clear()
	data.merge(_saved)
	GameState.save_data()


func _result(game_id: String, started: String, completed: bool) -> GameResult:
	var r: GameResult = GameResult.new()
	r.game_id = game_id
	r.started_at = started
	r.completed = completed
	r.total_trials = 3
	return r


func test_finished_run_moves_on() -> void:
	var from: int = GameState.adventure_view().current
	var t: PathTicket = GameState.start_current_stop()
	check(t.player_id == _id, "ticket names the active child")
	check(t.step == from and t.game_id == GameState.adventure_view().game_at(from), "ticket names the current stop")
	GameState.record_session(_result(t.game_id, "T1", true), 1, [], t)
	check(GameState.adventure_view().current == from + 1, "moved on")
	check(int(GameState.results_for(_id, t.game_id).back().get("pathStep", -1)) == from, "result tagged")


func test_part_way_run_stays() -> void:
	var from: int = GameState.adventure_view().current
	var t: PathTicket = GameState.start_current_stop()
	GameState.record_session(_result(t.game_id, "T2", false), 1, [], t)
	check(GameState.adventure_view().current == from, "left part-way: stays")
	check(int(GameState.results_for(_id, t.game_id).back().get("pathStep", -1)) == from, "part-way result tagged")


func test_resave_moves_once() -> void:
	var from: int = GameState.adventure_view().current
	var t: PathTicket = GameState.start_current_stop()
	GameState.record_session(_result(t.game_id, "T3", false), 1, [], t)
	GameState.record_session(_result(t.game_id, "T3", true), 1, [], t)
	GameState.record_session(_result(t.game_id, "T3", true), 1, [], t)
	check(GameState.adventure_view().current == from + 1, "moved exactly once")


func test_no_ticket_no_move() -> void:
	var from: int = GameState.adventure_view().current
	GameState.record_session(_result("space-focus", "T4", true), 1, [])
	check(GameState.adventure_view().current == from, "free play does not move the path")


func test_ticket_for_other_child_does_nothing() -> void:
	var from: int = GameState.adventure_view().current
	var t: PathTicket = GameState.start_current_stop()
	t.player_id = "someone-else"
	GameState.record_session(_result(t.game_id, "T5", true), 1, [], t)
	check(GameState.adventure_view().current == from, "another child's ticket moves nobody")


func test_ticket_for_other_game_does_nothing() -> void:
	var from: int = GameState.adventure_view().current
	var t: PathTicket = GameState.start_current_stop()
	var other: String = "space-focus" if t.game_id != "space-focus" else "stop-and-go"
	GameState.record_session(_result(other, "T6", true), 1, [], t)
	check(GameState.adventure_view().current == from, "a different game's result moves nobody")


func test_skip_current_stop() -> void:
	var from: int = GameState.adventure_view().current
	check(GameState.skip_current_stop(), "skips")
	var view: PathSnapshot = GameState.adventure_view()
	check(view.current == from + 1 and view.is_skipped(from), "saved as skipped")


func test_view_of_another_child() -> void:
	check(GameState.adventure_view(_id).current == GameState.adventure_view().current, "by id = active")
	check(GameState.adventure_view("no-such-child").current == 0, "unknown child: an empty path")
