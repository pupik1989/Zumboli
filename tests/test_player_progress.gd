extends RefCounted
## PlayerProgress: one child's saved progress, its shape, cleaning and reads.

var failures: Array[String] = []

const KEYS: Array = ["ability", "adaptationLog", "flags", "levels", "path", "results", "sessions", "stickers"]


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func test_empty_has_every_key() -> void:
	var keys: Array = PlayerProgress.empty().to_dict().keys()
	keys.sort()
	check(keys == KEYS, "empty keys: %s" % str(keys))


func test_round_trip_keeps_shape() -> void:
	var d: Dictionary = {
		"levels": {"memory-challenge": 3},
		"results": [{"gameId": "memory-challenge", "startedAt": "2026-01-01T10:00:00", "completed": true}],
		"adaptationLog": [{"gameId": "memory-challenge", "change": 1}],
		"flags": {"x.demo-seen": true},
		"sessions": [{"old": 1}],
		"path": {"step": 2, "seed": 7, "stops": [], "focus": [{"from": 1, "game": "tower-stack"}], "familiesFrom": 1, "skip": false},
		"ability": {"memory-challenge": AbilityEngine.new_record()},
		"stickers": StickerBook.empty(),
	}
	var back: Dictionary = PlayerProgress.from_dict(d.duplicate(true)).to_dict()
	check(JSON.stringify(back, "", true) == JSON.stringify(d, "", true), "round trip differs")


func test_from_dict_cleans() -> void:
	var p: PlayerProgress = PlayerProgress.from_dict({
		"levels": {"a": "4"},
		"results": [1, {"gameId": "a"}],
		"path": {"step": -3, "seed": 5},
		"ability": {"a": {"comfort": 0.5}, "b": 3},
		"flags": {"f": 1},
	})
	check(p.level("a") == 4 and typeof(p.level("a")) == TYPE_INT, "level a is int 4")
	check(p.results().size() == 1, "one result kept")
	var path: Dictionary = p.to_dict()["path"]
	check(int(path["step"]) == 0, "step clamped")
	check(int(path["familiesFrom"]) == 0, "familiesFrom clamped")
	check(int(path["seed"]) == 5, "seed kept")
	check(bool(path["skip"]), "skip defaults on")
	var ability: Dictionary = p.to_dict()["ability"]
	check(ability.keys() == ["a"], "only a record for a")
	var record: Dictionary = p.ability_for("a")
	check(is_equal_approx(float(record["comfort"]), 0.5), "comfort kept")
	for key: Variant in AbilityEngine.new_record():
		check(record.has(key), "record has %s" % str(key))
	check(p.has_flag("f"), "flag f")
	var a: Dictionary = PlayerProgress.from_dict({}).to_dict()
	var b: Dictionary = PlayerProgress.empty().to_dict()
	for key: String in KEYS:
		if key != "path":
			check(JSON.stringify(a[key], "", true) == JSON.stringify(b[key], "", true), "empty equals for %s" % key)


func test_reads() -> void:
	var p: PlayerProgress = PlayerProgress.from_dict({
		"results": [
			{"gameId": "a", "startedAt": "2026-01-01", "completed": true},
			{"gameId": "b", "startedAt": "2026-01-02", "completed": true},
			{"gameId": "a", "startedAt": "2026-01-03", "completed": true},
		],
	})
	check(p.results("a").size() == 2, "results a")
	check(p.results().size() == 3, "results all")
	check(p.level("zzz") == 0, "unknown level 0")
	check(p.level("never-played", 5) == 5, "default level for an unplayed game")
	p.set_level("played", 3)
	check(p.level("played", 5) == 3, "a played game ignores the default")
	check(not p.has_flag("g"), "flag unset")
	p.set_flag("g")
	check(p.has_flag("g"), "flag set")
	p.set_level("a", 2)
	check(p.level("a") == 2, "set_level")
	var expected: Dictionary = AbilityEngine.record_from_history(2, 2, "2026-01-03")
	check(JSON.stringify(p.ability_for("a"), "", true) == JSON.stringify(expected, "", true), "ability from history")
	var got: Dictionary = p.ability_for("a")
	got["comfort"] = 99.0
	check(JSON.stringify(p.ability_for("a"), "", true) == JSON.stringify(expected, "", true), "ability_for returns a copy")
	var stored: PlayerProgress = PlayerProgress.from_dict({"ability": {"a": {"comfort": 0.5}}})
	var rec: Dictionary = stored.ability_for("a")
	rec["comfort"] = 7.0
	check(is_equal_approx(float(stored.ability_for("a")["comfort"]), 0.5), "stored record copy")


const NOW: String = "2026-12-20T10:00:00"


func _result(game_id: String, started: String, completed: bool) -> GameResult:
	var r: GameResult = GameResult.new()
	r.game_id = game_id
	r.started_at = started
	r.completed = completed
	r.total_trials = 3
	return r


func _ticket(player_id: String, step: int, game_id: String) -> PathTicket:
	var t: PathTicket = PathTicket.new()
	t.player_id = player_id
	t.step = step
	t.game_id = game_id
	return t


func test_records_result_level_and_log() -> void:
	var p: PlayerProgress = PlayerProgress.empty()
	var r: GameResult = _result("memory-challenge", "S1", false)
	p.record_session("p1", r, 3, [{"change": "up"}], "middle", NOW)
	check(p.level("memory-challenge") == 3, "level saved")
	check(p.results().size() == 1 and p.results()[0]["playerId"] == "p1", "result with playerId")
	var log: Array = p.to_dict()["adaptationLog"]
	check(log.size() == 1, "one log line")
	if log.size() == 1:
		var line: Dictionary = log[0]
		check(line["gameId"] == "memory-challenge" and line["sessionStartedAt"] == "S1" and line["change"] == "up", "log line keys")


func test_resave_replaces_entry_and_log() -> void:
	var p: PlayerProgress = PlayerProgress.empty()
	p.record_session("p1", _result("memory-challenge", "S1", false), 1, [{"change": "a"}], "middle", NOW)
	p.results()[0]["sessionId"] = "keep-me"
	var done: GameResult = _result("memory-challenge", "S1", true)
	p.record_session("p1", done, 2, [{"change": "b"}], "middle", NOW)
	var all: Array[Dictionary] = p.results()
	check(all.size() == 1, "one entry after re-save")
	check(bool(all[0]["completed"]), "entry replaced by finished one")
	check(all[0].get("sessionId", "") == "keep-me", "sessionId kept")
	# Lines now: the second save's own decision plus whatever the ability update decided.
	var log: Array = p.to_dict()["adaptationLog"]
	var own_lines: int = 0
	for line: Dictionary in log:
		if line.get("change", "") == "b":
			own_lines += 1
	check(own_lines == 1, "second save's decision logged once")
	for line: Dictionary in log:
		check(line.get("change", "") != "a", "first save's log line gone")


func test_finished_twice_updates_ability_once() -> void:
	var p: PlayerProgress = PlayerProgress.empty()
	p.record_session("p1", _result("memory-challenge", "S1", true), 1, [], "middle", NOW)
	p.record_session("p1", _result("memory-challenge", "S1", true), 1, [], "middle", NOW)
	check(int(p.ability_for("memory-challenge")["sessions"]) == 1, "ability counted once")


func test_part_way_run_leaves_ability() -> void:
	var p: PlayerProgress = PlayerProgress.empty()
	p.record_session("p1", _result("memory-challenge", "S1", false), 1, [], "middle", NOW)
	check(not (p.to_dict()["ability"] as Dictionary).has("memory-challenge"), "no ability record")


func test_ticket_moves_path_once() -> void:
	var p: PlayerProgress = PlayerProgress.empty()
	var step: int = p.adventure("middle").current()
	var game: String = p.adventure("middle").game_at(step)
	var t: PathTicket = _ticket("p1", step, game)
	p.record_session("p1", _result(game, "S1", true), 1, [], "middle", NOW, t)
	check(int(p.results()[0].get("pathStep", -1)) == step, "result tagged")
	check(p.adventure("middle").current() == step + 1, "moved on")
	p.record_session("p1", _result(game, "S1", true), 1, [], "middle", NOW, t)
	check(p.adventure("middle").current() == step + 1, "not moved twice")


func test_ticket_for_other_child_or_game_ignored() -> void:
	var p: PlayerProgress = PlayerProgress.empty()
	var step: int = p.adventure("middle").current()
	var game: String = p.adventure("middle").game_at(step)
	p.record_session("p1", _result(game, "S1", true), 1, [], "middle", NOW, _ticket("p2", step, game))
	check(not p.results()[0].has("pathStep"), "other child: no pathStep")
	check(p.adventure("middle").current() == step, "other child: path stays")
	p.record_session("p1", _result(game, "S2", true), 1, [], "middle", NOW, _ticket("p1", step, game + "-x"))
	check(not p.results()[1].has("pathStep"), "other game: no pathStep")
	check(p.adventure("middle").current() == step, "other game: path stays")


func test_old_story_progress_is_dropped() -> void:
	var p: PlayerProgress = PlayerProgress.from_dict({"levels": {"a": 2}, "story": {"active": "stars", "stories": {}}})
	check(not p.to_dict().has("story"), "the removed picture stories leave the save")
	check(p.level("a") == 2, "the rest of an older save is kept")
