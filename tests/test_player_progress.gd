extends RefCounted
## PlayerProgress: one child's saved progress, its shape, cleaning and reads.

var failures: Array[String] = []

const KEYS: Array = ["ability", "adaptationLog", "flags", "levels", "path", "results", "sessions", "story"]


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
		"story": StoryProgress.empty(),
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
	var path: Dictionary = p.path()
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
