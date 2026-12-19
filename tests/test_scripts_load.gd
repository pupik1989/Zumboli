extends RefCounted
## Every script in scenes/ and scripts/ loads (no parse or compile error), so a caller left pointing
## at a removed function fails the suite even when no test opens its screen.

var failures: Array[String] = []


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func test_every_script_loads() -> void:
	var paths: Array[String] = []
	for root: String in ["res://scenes", "res://scripts"]:
		_collect(root, paths)
	check(paths.size() > 50, "found the project's scripts (%d)" % paths.size())
	for path: String in paths:
		var script: GDScript = ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_REPLACE) as GDScript
		check(script != null and script.can_instantiate(), "%s loads" % path)


static func _collect(dir_path: String, out: Array[String]) -> void:
	for file: String in DirAccess.get_files_at(dir_path):
		if file.ends_with(".gd"):
			out.append(dir_path.path_join(file))
	for sub: String in DirAccess.get_directories_at(dir_path):
		_collect(dir_path.path_join(sub), out)
