extends RefCounted
## The living things over the painted pages: every land's page life draws.

var failures: Array[String] = []
var _host: Node


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func setup(host: Node) -> void:
	_host = host


## Every land's page life draws without a script error (the runner fails a test on any script error).
func test_every_land_lives() -> void:
	var path: Dictionary = Adventure.empty_path(1234)
	path["step"] = PathScenery.LAND_LENGTH * PathScenery.LANDS.size() + 3
	var view: PathView = PathView.new()
	_host.add_child(view)
	view.size = Vector2(720, 100)
	view.setup(Adventure.new(path, ""))
	view.size = Vector2(720, view.custom_minimum_size.y)
	var lands: Dictionary = {}
	for page: int in view.layout().page_count():
		lands[str(view.layout().page_entry(page)["land"])] = true
	for land: Dictionary in PathScenery.LANDS:
		check(lands.has(str(land["name"])), "a page of %s is on the path" % land["name"])
	for i: int in 6:
		await _host.get_tree().process_frame
	check(view.is_inside_tree(), "the path drew for a few frames")
	view.queue_free()
