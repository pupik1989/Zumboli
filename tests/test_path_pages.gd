extends RefCounted
## The Adventure path's painted pages: the first five stops stand on the stone pads painted in the
## first Meadow page, the stops after it go on above the page, and the path still goes up.

var failures: Array[String] = []
var _host: Node


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func setup(host: Node) -> void:
	_host = host


## A path with seed 1234 at stop `step`, as screens see it.
static func _at(step: int) -> Adventure:
	var path: Dictionary = Adventure.empty_path(1234)
	path["step"] = step
	return Adventure.new(path, "")


func _view(width: float, current: int) -> PathView:
	var view: PathView = PathView.new()
	_host.add_child(view)
	view.size = Vector2(width, 100)
	view.setup(_at(current))
	view.size = Vector2(width, view.custom_minimum_size.y)
	return view


func test_first_stops_sit_on_painted_pads() -> void:
	check(Art.path_art(str(PathLayout.PAGES[0]["id"])) != null, "first meadow page art exists")
	var view: PathView = _view(720.0, 2)
	var page: Rect2 = view.layout().page_rect(0)
	check(is_equal_approx(page.size.x, 720.0), "page fills a phone-wide path")
	check(absf(page.size.y - 720.0 * 2304.0 / 1296.0) < 1.0, "page keeps the picture's shape")
	var pads: Array = PathLayout.PAGES[0]["pads"]
	for i: int in 5:
		var pad: Vector3 = pads[i]
		var expected: Vector2 = page.position + Vector2(pad.x, pad.y) * page.size
		check(view.layout().stop_point(i).distance_to(expected) < 1.0, "stop %d on its pad" % i)
		check(absf(view.layout().stop_radius(i) - pad.z * page.size.x * PathLayout.PAD_INNER) < 6.0, "stop %d sized to its pad" % i)
	view.queue_free()


func test_path_goes_up_past_the_page() -> void:
	var view: PathView = _view(720.0, 8)
	var page: Rect2 = view.layout().page_rect(0)
	check(view.layout().stop_point(5).y < page.position.y, "stop after the page is above it")
	for i: int in range(0, 14):
		check(view.layout().stop_point(i + 1).y < view.layout().stop_point(i).y, "stop %d above stop %d" % [i + 1, i])
	check(page.end.y <= view.layout().content_height() + 1.0, "page bottom inside the map")
	check(view.layout().content_height() - view.layout().stop_point(0).y > 400.0, "room below the first stop for Go!")
	view.queue_free()


func test_wide_screen_keeps_page_phone_width() -> void:
	var view: PathView = _view(1920.0, 2)
	var page: Rect2 = view.layout().page_rect(0)
	check(page.size.x < 1000.0, "page not stretched across a wide screen")
	check(absf(page.get_center().x - 960.0) < 1.0, "page centred")
	view.queue_free()


func test_compact_view_has_no_pages() -> void:
	var view: PathView = PathView.new()
	view.compact = true
	_host.add_child(view)
	view.size = Vector2(600, 100)
	view.setup(_at(12))
	check(view.layout().page_count() == 0, "parent area's small path stays simple")
	view.queue_free()


func test_pages_fill_the_whole_map() -> void:
	var view: PathView = _view(720.0, 23)
	var top: Rect2 = view.layout().page_rect(view.layout().page_count() - 1)
	check(top.position.y <= 0.0, "painted pages reach the top of the map")
	for page: int in view.layout().page_count() - 1:
		var low: Rect2 = view.layout().page_rect(page)
		var high: Rect2 = view.layout().page_rect(page + 1)
		# With join pictures the space between two pages is painted by the join; without, pages overlap.
		var reach: float = high.end.y + (low.size.y * 0.3 if view.layout().has_seams() else 0.0)
		check(reach > low.position.y, "page %d meets the one below (no empty gap)" % (page + 1))
	view.queue_free()


func test_each_land_has_its_own_pages() -> void:
	var view: PathView = _view(720.0, 23)
	check(view.layout().page_art(0) == "D-100_page_meadow_a", "stops 1-5 on the first meadow page")
	check(view.layout().page_art(1) == "D-118_page_meadow_c", "stops 6-10 on a meadow page with another path shape")
	check(view.layout().page_art(2) == "D-101_page_forest_a", "stops 11-15 on the first forest page")
	check(view.layout().page_art(3) == "D-120_page_forest_c", "stops 16-20 on a forest page with another path shape")
	check(not view.layout().page_mirrored(0) and not view.layout().page_mirrored(1), "the meadow is as painted")
	check(view.layout().page_mirrored(2) and view.layout().page_mirrored(3), "the next land is mirrored (the next round looks new)")
	var rect: Rect2 = view.layout().page_rect(2)
	var pad: Vector3 = (PathLayout.PAGES[0]["pads"] as Array)[0]
	check(absf(view.layout().stop_point(10).x - (rect.position.x + (1.0 - pad.x) * rect.size.x)) < 1.0,
		"stop on a mirrored page stands on its mirrored pad")
	view.queue_free()


func test_next_pages_change_path_shape() -> void:
	var lands: int = PathScenery.LANDS.size()
	var view: PathView = _view(720.0, PathScenery.LAND_LENGTH * lands * 2 + 3)
	var shapes: Dictionary = {}
	for page: int in range(1, lands * 4):
		var here: Array = _pads_of(view.layout().page_art(page))
		check(here != _pads_of(view.layout().page_art(page - 1)) or view.layout().page_mirrored(page) != view.layout().page_mirrored(page - 1),
			"page %d does not repeat the path of the page under it" % page)
		shapes[str(here)] = true
	check(shapes.size() >= 7, "the path takes at least 7 shapes (has %d)" % shapes.size())
	var pages_per_land: int = PathScenery.LAND_LENGTH / PathLayout.PAGE_STOPS
	var second: int = pages_per_land * lands
	check(view.layout().page_art(second) == "D-102_page_meadow_b", "back in the meadow: its other pictures")
	check(view.layout().page_art(second + 1) == "D-119_page_meadow_d", "back in the meadow: its fourth picture")
	view.queue_free()


func test_pages_meet_through_painted_joins() -> void:
	var lands: int = PathScenery.LANDS.size()
	var view: PathView = _view(720.0, PathScenery.LAND_LENGTH * lands * 4)
	check(view.layout().has_seams(), "every join between pages has its picture (no clouds, no fade)")
	for page: int in view.layout().page_count() - 1:
		check(Art.path_art(view.layout().seam_art(page)) != null, "join %s exists" % view.layout().seam_art(page))
	var gap: float = view.layout().page_rect(0).position.y - view.layout().page_rect(1).end.y
	check(gap > 0.0, "the join picture has its own space between two pages")
	var rect: Rect2 = view.layout().page_rect(1)
	var pad: Vector3 = (_pads_of(view.layout().page_art(1)))[0]
	check(absf(view.layout().stop_point(5).y - (rect.position.y + pad.y * rect.size.y)) < 1.0,
		"stops still stand on their pads with the joins between pages")
	view.queue_free()


func _pads_of(id: String) -> Array:
	for entry: Dictionary in PathLayout.PAGES:
		if str(entry["id"]) == id:
			return entry["pads"]
	return []


func test_every_land_has_four_pictures() -> void:
	for land: Dictionary in PathScenery.LANDS:
		var pictures: int = 0
		for page: Dictionary in PathLayout.PAGES:
			if str(page["land"]) == str(land["name"]) and Art.path_art(str(page["id"])) != null:
				pictures += 1
		check(pictures == 4, "%s has 4 painted pages (has %d)" % [land["name"], pictures])
		check(not Loc.t(str(land["name"])).is_empty(), "%s has a name" % land["name"])
		var sign_art: bool = not str(land["icon"]).is_empty() and Art.path_art(str(land["icon"])) != null
		check(sign_art or land.has("icon_code"), "%s has a sign picture" % land["name"])


func test_pages_drawn_on_living_layer() -> void:
	var view: PathView = _view(720.0, 4)
	var layer: Control = view.page_layer()
	check(layer != null and layer.get_parent() == view, "pages have their own layer")
	check(layer.show_behind_parent, "pages drawn behind the stops")
	check(layer.mouse_filter == Control.MOUSE_FILTER_IGNORE, "layer never takes a tap")
	var material: ShaderMaterial = layer.material as ShaderMaterial
	check(material != null and material.shader.resource_path.ends_with("living_page.gdshader"), "living shader on the pages")
	view.queue_free()


func test_page_life_follows_mirrored_pages() -> void:
	var view: PathView = _view(720.0, 8)
	var chimney: Vector2 = (PathLayout.PAGES[0]["smoke"] as Array)[0]
	var plain: Rect2 = view.layout().page_rect(0)
	var mirrored: Rect2 = view.layout().page_rect(2)
	check(view.layout().page_point(0, chimney).distance_to(plain.position + chimney * plain.size) < 1.0, "smoke on the cottage chimney")
	var flipped: Vector2 = mirrored.position + Vector2(1.0 - chimney.x, chimney.y) * mirrored.size
	check(view.layout().page_point(2, chimney).distance_to(flipped) < 1.0, "smoke follows a mirrored chimney")
	view.queue_free()


## The child walks along the road painted on the pages (also on mirrored pages and over the join
## to the next page), not straight across the grass from stone to stone.
func test_walk_follows_the_painted_road() -> void:
	var view: PathView = _view(720.0, 40)
	var worst: float = 0.0
	var worst_at: String = ""
	var sampled: int = 0
	var roads: int = 0
	for page: int in view.layout().page_count() - 1:
		var road: PackedVector2Array = view.layout().page_road(page)
		if road.is_empty():
			continue
		roads += 1
		var rect: Rect2 = view.layout().page_rect(page)
		for step: int in range(page * PathLayout.PAGE_STOPS, (page + 1) * PathLayout.PAGE_STOPS - 1):
			if step + 1 > 40:
				break
			for i: int in 21:
				var at: Vector2 = (view.layout().trail_point(step, i / 20.0) - rect.position) / rect.size
				if view.layout().page_mirrored(page):
					at.x = 1.0 - at.x
				var off: float = _distance_to_line(road, at)
				sampled += 1
				if off > worst:
					worst = off
					worst_at = "%s, stop %d, %d%% of the way" % [view.layout().page_art(page), step, i * 5]
	check(roads >= 3, "pages with a known road were checked (%d)" % roads)
	check(sampled > 100, "the walk was checked along the pages (%d points)" % sampled)
	check(worst < 0.03, "the walk keeps to the painted road (worst %.3f of the page at %s)" % [worst, worst_at])
	view.queue_free()


## How far `at` is from the nearest point of the line through `points`.
func _distance_to_line(points: PackedVector2Array, at: Vector2) -> float:
	var best: float = INF
	for i: int in points.size() - 1:
		var on: Vector2 = Geometry2D.get_closest_point_to_segment(at, points[i], points[i + 1])
		best = minf(best, on.distance_to(at))
	return best


func test_view_uses_snapshot() -> void:
	var p: Dictionary = Adventure.empty_path(1234)
	p["step"] = 3
	Adventure.new(p, "").skip(3, "now")
	var view: PathView = PathView.new()
	_host.add_child(view)
	view.size = Vector2(720, 100)
	var adventure: Adventure = Adventure.new(p, "")
	view.setup(adventure)
	check(view.current_step() == 4, "current from the snapshot")
	check(adventure.stop_state(3) == Adventure.StopState.SKIPPED, "skipped from the snapshot")
	view.queue_free()


## A PathView not set up yet lays out nothing painted, so making one (e.g. the parent area's small
## map, made compact only after new()) never loads the page pictures.
func test_new_view_loads_no_pages_before_setup() -> void:
	var view: PathView = PathView.new()
	check(view.layout().page_count() == 0, "no painted pages before setup")
	view.free()
