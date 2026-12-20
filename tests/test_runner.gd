extends Node
## Runs every res://tests/test_*.gd: each is a RefCounted with test_* methods, `failures` and check().
## Only runs against the test user folder (override.cfg → ctg_art_test), never the real save, and
## keeps GameState in a MemoryStore over it, so no test writes the save or settings to disk.
## A script error during a test (it stops the test part-way) counts as a failure.


## Counts script errors (a test that crashes stops early, so its checks alone would look clean).
class _ErrorCounter extends Logger:
	var script_errors: int = 0
	var last: String = ""

	func _log_error(_function: String, _file: String, _line: int, code: String, rationale: String,
			_editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		if error_type == ERROR_TYPE_SCRIPT:
			script_errors += 1
			last = rationale if not rationale.is_empty() else code

	func _log_message(_message: String, _error: bool) -> void:
		pass


func _ready() -> void:
	if not OS.get_user_data_dir().contains("ctg_art_test"):
		print("REFUSED: not the test user dir")
		get_tree().quit(2)
		return
	# Tests see the test folder's data but never write it: every save stays in memory. (GameState
	# loaded the folder's save before this; a version-1 save would have been rewritten then.)
	var store: MemoryStore = MemoryStore.new(FileStore.new())
	GameState.use_store(store)
	var errors: _ErrorCounter = _ErrorCounter.new()
	OS.add_logger(errors)
	var failed: int = 0
	var passed: int = 0
	# TEST_ONLY=test_x.gd runs just that file (quick checks while working; the full suite is the gate).
	var only: String = OS.get_environment("TEST_ONLY")
	for file: String in DirAccess.get_files_at("res://tests"):
		if not file.begins_with("test_") or not file.ends_with(".gd") or file == "test_runner.gd":
			continue
		if not only.is_empty() and file != only:
			continue
		# Every file starts on the shared in-memory store, even if an earlier test swapped it.
		if GameState.store() != store:
			GameState.use_store(store)
		var script: GDScript = load("res://tests/" + file)
		if script == null or not script.can_instantiate():
			failed += 1
			print("FAIL %s: did not load" % file)
			continue
		for method: Dictionary in script.get_script_method_list():
			var name: String = str(method["name"])
			if not name.begins_with("test_"):
				continue
			var suite: Object = script.new()
			if suite.has_method("setup"):
				suite.call("setup", self)
			var errors_before: int = errors.script_errors
			await suite.call(name)
			var failures: Array[String] = suite.get("failures")
			if errors.script_errors > errors_before:
				failures.append("script error: " + errors.last)
			if failures.is_empty():
				passed += 1
				print("PASS %s.%s" % [file.get_basename(), name])
			else:
				failed += 1
				print("FAIL %s.%s: %s" % [file.get_basename(), name, "; ".join(failures)])
			if suite.has_method("teardown"):
				suite.call("teardown")
	OS.remove_logger(errors)
	print("ALL PASSED (%d)" % passed if failed == 0 else "FAILED %d (passed %d)" % [failed, passed])
	get_tree().quit(1 if failed > 0 else 0)
