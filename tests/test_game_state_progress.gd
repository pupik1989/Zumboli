extends RefCounted
## GameState keeps one PlayerProgress per child: progress_of, snapshot and restore are the seam tests
## and the parent area use. Unknown children never get an entry. Every test puts the active child's
## data back as it was (test user folder only).

var failures: Array[String] = []
var _id: String = ""
var _saved: Dictionary = {}


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func setup(_host: Node) -> void:
	_id = str(GameState.active_player()["playerId"])
	_saved = GameState.snapshot(_id)


func teardown() -> void:
	GameState.restore(_id, _saved)


func test_progress_of_and_snapshot() -> void:
	var progress: PlayerProgress = GameState.progress_of(_id)
	check(progress != null, "the active child has progress")
	check(GameState.progress_of("no-such-child") == null, "an unknown id has none")
	var earlier: Dictionary = GameState.snapshot(_id)
	check(earlier == progress.to_dict(), "the snapshot equals the child's data")
	(earlier["flags"] as Dictionary)["changed"] = true
	check(not progress.has_flag("changed"), "the snapshot is a separate copy")
	var before: Dictionary = GameState.snapshot(_id)
	GameState.set_flag("t.x")
	check(GameState.has_flag("t.x"), "the flag is set")
	GameState.restore(_id, before)
	check(not GameState.has_flag("t.x"), "restore puts the earlier data back")
	check(GameState.snapshot("no-such-child").is_empty(), "snapshot of an unknown id is empty")


func test_unknown_child_creates_nothing() -> void:
	GameState.set_path_focus("ghost", "")
	GameState.set_path_skip_on("ghost", false)
	GameState.restart_story("ghost", "any")
	GameState.restore("ghost", {"flags": {"a": true}})
	check(GameState.ability_for("ghost", "memory-challenge") == AbilityEngine.record_from_history(0, 0, ""), "ability for an unknown child still answers")
	check(GameState.results_for("ghost").is_empty(), "no results")
	check(GameState.level_for("ghost", "x") == 0, "level 0")
	check(GameState.progress_of("ghost") == null, "no entry was made")
	GameState.save_data()
	check(not GameState.store().read_save().contains("ghost"), "nothing about it was saved")


func test_v1_save_migrates() -> void:
	var before: SaveStore = GameState.store()
	var store: MemoryStore = MemoryStore.new()
	store.write_save(JSON.stringify({"version": 1, "levels": {"memory-challenge": 2}, "results": [{"gameId": "memory-challenge", "startedAt": "s1"}], "flags": {}}))
	GameState.use_store(store)
	var child: String = str(GameState.active_player()["playerId"])
	check(GameState.players().size() == 1, "one child")
	check(GameState.level_for(child, "memory-challenge") == 2, "the level moved over")
	var results: Array[Dictionary] = GameState.results_for(child)
	check(results.size() == 1 and results[0].get("playerId", "") == child, "the result belongs to the child")
	GameState.use_store(before)


func test_view_is_a_copy() -> void:
	var id: String = str(GameState.active_player()["playerId"])
	var saved: Dictionary = GameState.snapshot(id)
	var view: Adventure = GameState.adventure_view()
	var from: int = view.current()
	view.skip(from, "now")
	view.set_skip_on(not view.skip_on())
	check(GameState.adventure_view().current() == from, "a screen's skip does not reach the save")
	check(GameState.snapshot(id) == saved, "the saved path is unchanged")
	check(GameState.skip_current_stop(), "the real skip works")
	var after: Adventure = GameState.adventure_view()
	check(after.current() == from + 1 and after.stop_state(from) == Adventure.StopState.SKIPPED, "saved as skipped")
	GameState.restore(id, saved)


func test_unknown_child() -> void:
	var view: Adventure = GameState.adventure_view("no-such-child")
	check(view.current() == 0, "an empty path")
	check(GameState.path_skip_on("no-such-child"), "skip on")
	GameState.set_path_skip_on("no-such-child", false)
	check(GameState.path_skip_on("no-such-child"), "skip stays on: nothing was stored")
	check(GameState.path_focus("no-such-child") == "", "no focus")
	GameState.set_path_focus("no-such-child", "space-focus")
	check(GameState.progress_of("no-such-child") == null, "no progress made")
