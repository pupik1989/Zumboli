extends RefCounted
## PathLayout, where the Adventure path's pages, stops and trail go: checked without a scene tree.

var failures: Array[String] = []


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func _layout(current: int, width: float = 720.0) -> PathLayout:
	return PathLayout.new(current, width)


func test_stops_from_the_start_to_well_ahead() -> void:
	var layout: PathLayout = _layout(7)
	check(layout.current == 7 and layout.last == 7 + PathLayout.AHEAD, "the last stop is well ahead of the current one")
	check(layout.pages * PathLayout.PAGE_STOPS > layout.last + PathLayout.PAGE_STOPS, "every stop is on a page, and one more page goes on above")


func test_first_stops_sit_on_the_first_pages_pads() -> void:
	var layout: PathLayout = _layout(2)
	var page: Rect2 = layout.page_rect(0)
	check(is_equal_approx(page.size.x, 720.0) and absf(page.size.y - 1280.0) < 1.0, "page fills the width, keeps its shape")
	var pads: Array = (layout.page_entry(0)["pads"] as Array)
	for i: int in PathLayout.PAGE_STOPS:
		var pad: Vector3 = pads[i]
		var expected: Vector2 = page.position + Vector2(pad.x, pad.y) * page.size
		check(layout.stop_point(i).distance_to(expected) < 1.0, "stop %d on its pad" % i)
		check(absf(layout.stop_radius(i) - pad.z * page.size.x * PathLayout.PAD_INNER) < 0.01, "stop %d sized to its pad" % i)


func test_wide_screen_keeps_pages_phone_wide_and_centred() -> void:
	var page: Rect2 = _layout(2, 1920.0).page_rect(0)
	check(page.size.x < 1000.0 and absf(page.get_center().x - 960.0) < 1.0, "page not stretched, centred")


func test_the_path_goes_up() -> void:
	var layout: PathLayout = _layout(12)
	for step: int in range(0, 30):
		check(layout.stop_point(step + 1).y < layout.stop_point(step).y, "stop %d is above stop %d" % [step + 1, step])
	check(layout.content_height() > 0.0, "the map has a height")


func test_joins_between_pages() -> void:
	var layout: PathLayout = _layout(12)
	var step: float = layout.page_rect(0).position.y - layout.page_rect(1).position.y
	check(step > layout.page_size.y, "a join has its space between two pages")
	check(layout.seam_art(0) == "S-meadow_a-meadow_c", "a join's picture id names the page below and above: %s" % layout.seam_art(0))


func test_trail_runs_through_the_stops() -> void:
	var layout: PathLayout = _layout(4)
	for step: int in 8:
		check(layout.trail_point(step, 0.0).distance_to(layout.stop_point(step)) < 2.0, "the trail starts at stop %d" % step)
	var mid: Vector2 = layout.trail_point(2, 0.5)
	check(mid.y < layout.stop_point(2).y and mid.y > layout.stop_point(3).y, "half way is between the stops")


func test_a_mirrored_page_flips_its_points() -> void:
	var layout: PathLayout = _layout(40)
	var mirrored: int = -1
	for page: int in layout.page_count():
		if layout.page_mirrored(page):
			mirrored = page
			break
	check(mirrored >= 0, "some page is mirrored")
	if mirrored >= 0:
		var rect: Rect2 = layout.page_rect(mirrored)
		check(is_equal_approx(layout.page_point(mirrored, Vector2(0.2, 0.5)).x, rect.position.x + 0.8 * rect.size.x), "x flipped")
