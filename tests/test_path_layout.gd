extends RefCounted
## PathLayout, where the Adventure path's pages, stops and trail go: checked without a scene tree,
## with made-up pictures (a function from picture id to its size; ZERO = no such picture).

var failures: Array[String] = []

## The page pictures' size (as the real painted pages).
const _PAGE: Vector2 = Vector2(1296, 2304)


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


## Every page picture exists; join pictures only when `seams`.
static func _art(seams: bool) -> Callable:
	return func(id: String) -> Vector2:
		if id.begins_with("S-"):
			return _PAGE * Vector2(1.0, 0.5) if seams else Vector2.ZERO
		return _PAGE


static func _no_art(_id: String) -> Vector2:
	return Vector2.ZERO


func _layout(current: int, width: float = 720.0, compact: bool = false, seams: bool = false) -> PathLayout:
	return PathLayout.new(current, compact, width, _art(seams))


func test_stops_shown_around_the_current_one() -> void:
	var full: PathLayout = _layout(7)
	check(full.first == 0 and full.last == 7 + PathLayout.AHEAD, "the full map: from the start to well ahead")
	var small: PathLayout = _layout(7, 600.0, true)
	check(small.first == 3 and small.last == 9, "the small map: a few stops around the current one")
	check(_layout(1, 600.0, true).first == 0, "never before the first stop")


func test_first_stops_sit_on_the_first_pages_pads() -> void:
	var layout: PathLayout = _layout(2)
	var page: Rect2 = layout.page_rect(0)
	check(is_equal_approx(page.size.x, 720.0) and absf(page.size.y - 720.0 * _PAGE.y / _PAGE.x) < 1.0, "page fills the width, keeps its shape")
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


func test_no_pictures_and_small_maps_have_no_pages() -> void:
	var bare: PathLayout = PathLayout.new(3, false, 720.0, _no_art)
	check(bare.page_count() == 0, "no pictures: no pages")
	check(is_equal_approx(bare.stop_point(4).x, PathScenery.trail_x(4, 720.0)), "the stops follow the drawn trail")
	check(_layout(12, 600.0, true).page_count() == 0, "the small map stays simple")


func test_joins_between_pages() -> void:
	var with_joins: PathLayout = _layout(12, 720.0, false, true)
	var without: PathLayout = _layout(12)
	check(with_joins.has_seams() and not without.has_seams(), "joins only when every join picture exists")
	var step_with: float = with_joins.page_rect(0).position.y - with_joins.page_rect(1).position.y
	var step_without: float = without.page_rect(0).position.y - without.page_rect(1).position.y
	check(step_with > with_joins.page_size.y and step_without < without.page_size.y, "joins put space between pages; without, pages overlap")
	check(with_joins.seam_art(0).begins_with("S-"), "a join's picture id")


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
