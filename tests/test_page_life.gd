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
	var draws: Array[int] = [0]
	view.draw.connect(func() -> void: draws[0] += 1)
	# Only what is near the screen is drawn, so each page is brought onto it in turn.
	for page: int in view.layout().page_count():
		view.position.y = -view.layout().page_rect(page).position.y
		await _host.get_tree().process_frame
		await _host.get_tree().process_frame
		check(PageLife.pages_near(view.layout(), view.shown_area()).has(page), "page %d lives when on screen" % page)
	check(draws[0] > 0, "the path drew")
	view.queue_free()


## Far along a long path only the pages and stops near the screen are drawn (drawing them all made the
## map jerky in browsers), and none of those on screen is left out.
func test_only_what_is_near_the_screen_is_drawn() -> void:
	var path: Dictionary = Adventure.empty_path(1234)
	path["step"] = 60
	var view: PathView = PathView.new()
	_host.add_child(view)
	view.size = Vector2(720, 100)
	view.setup(Adventure.new(path, ""))
	view.size = Vector2(720, view.custom_minimum_size.y)
	var layout: PathLayout = view.layout()
	var screen: float = view.get_viewport_rect().size.y
	view.position.y = -(layout.stop_point(60).y - screen * 0.45)
	var shown: Rect2 = view.shown_area()
	var pages: Array[int] = PageLife.pages_near(layout, shown)
	var stops: Vector2i = view.stops_near(shown)
	check(pages.size() < layout.page_count() / 2, "%d of %d pages live" % [pages.size(), layout.page_count()])
	check(stops.y - stops.x < layout.last / 2, "stops %s of %d drawn" % [stops, layout.last])
	for page: int in layout.page_count():
		if layout.page_rect(page).intersects(shown):
			check(pages.has(page), "page %d on screen lives" % page)
	for step: int in layout.last + 1:
		if shown.has_point(layout.stop_point(step)):
			check(step >= stops.x and step <= stops.y, "stop %d on screen is drawn" % step)
	view.queue_free()
