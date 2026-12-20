class_name PathLayout
extends RefCounted
## Where the Adventure path goes on screen: the painted pages, each stop's place and size, and the
## trail the child's picture walks along. Pure layout: no drawing, no nodes. Which pictures exist
## (and their size) comes from `art_size` (picture id -> size, ZERO when there is none; real_art()
## asks Art), so tests can lay out a path with made-up pictures. PathView draws it.

## Stops laid out past the current one (the full map): about seven pages of road (and their joins)
## to scroll up and look ahead at.
const AHEAD: int = 35

## Painted pages (docs/art/art-asset-list.md group D, D-100…): each picture holds 5 stops on its
## stone pads; page k holds stops 5k..5k+4, from the bottom. Each page shows its land's pictures
## (any picture if the land has none yet), every other one mirrored left to right, so the map is
## always full and a land's two pages differ.
## "pads": centre (0..1 of the picture, bottom pad first) and half-width (part of the picture's
## width) of each stone; "exit_x": where the painted path leaves the top edge.
const PAGES: Array[Dictionary] = [
	{"id": "D-100_page_meadow_a", "water": [Vector2(0.89, 0.56)], "land": "Meadow", "exit_x": 0.51, "pads": _LAYOUT_A,
		"smoke": [Vector2(0.0887, 0.164)],
		"lights": [Vector2(0.229, 0.2257), Vector2(0.182, 0.277), Vector2(0.114, 0.277), Vector2(0.284, 0.258)]},
	{"id": "D-101_page_forest_a", "water": [Vector2(0.89, 0.56)], "land": "Forest", "exit_x": 0.51, "pads": _LAYOUT_A,
		"smoke": [Vector2(0.091, 0.165)],
		"lights": [Vector2(0.230, 0.2235), Vector2(0.185, 0.2726), Vector2(0.2855, 0.256)],
		"beams": Vector2(1.0, 0.0)},
	{"id": "D-102_page_meadow_b", "water": [Vector2(0.33, 0.56)], "land": "Meadow", "order": 2, "exit_x": 0.51, "pads": _LAYOUT_A},
	{"id": "D-103_page_forest_b", "land": "Forest", "order": 2, "exit_x": 0.51, "pads": _LAYOUT_A,
		"lights": [Vector2(0.065, 0.228), Vector2(0.29, 0.215)]},
	{"id": "D-104_page_beach_a", "water": [Vector2(0.22, 0.50), Vector2(0.89, 0.56)], "land": "Beach", "exit_x": 0.51, "pads": _LAYOUT_A},
	{"id": "D-105_page_beach_b", "water": [Vector2(0.89, 0.19)], "land": "Beach", "order": 2, "exit_x": 0.51, "pads": _LAYOUT_A,
		"lights": [Vector2(0.10, 0.14)]},
	{"id": "D-106_page_snow_a", "land": "Snow", "exit_x": 0.51, "pads": _LAYOUT_A, "still_water": true,
		"smoke": [Vector2(0.092, 0.158)], "lights": [Vector2(0.22, 0.24)]},
	{"id": "D-107_page_snow_b", "land": "Snow", "order": 2, "exit_x": 0.51, "pads": _LAYOUT_A,
		"lights": [Vector2(0.20, 0.26)]},
	{"id": "D-108_page_space_a", "land": "Space", "exit_x": 0.51, "pads": _LAYOUT_A,
		"lights": [Vector2(0.074, 0.245), Vector2(0.185, 0.24)]},
	{"id": "D-109_page_space_b", "land": "Space", "order": 2, "exit_x": 0.51, "pads": _LAYOUT_A,
		"lights": [Vector2(0.22, 0.29)]},
	{"id": "D-110_page_volcano_a", "land": "Volcano", "exit_x": 0.51, "pads": _LAYOUT_A,
		"smoke": [Vector2(0.093, 0.12), Vector2(0.87, 0.025), Vector2(0.70, 0.33), Vector2(0.115, 0.6)]},
	{"id": "D-111_page_volcano_b", "land": "Volcano", "order": 2, "exit_x": 0.51, "pads": _LAYOUT_A,
		"smoke": [Vector2(0.83, 0.05), Vector2(0.17, 0.43), Vector2(0.16, 0.75)]},
	{"id": "D-112_page_desert_a", "land": "Desert", "exit_x": 0.51, "pads": _LAYOUT_A},
	{"id": "D-113_page_desert_b", "land": "Desert", "order": 2, "exit_x": 0.51, "pads": _LAYOUT_A},
	{"id": "D-114_page_jungle_a", "water": [Vector2(0.89, 0.56)], "land": "Jungle", "exit_x": 0.51, "pads": _LAYOUT_A},
	{"id": "D-115_page_jungle_b", "land": "Jungle", "order": 2, "exit_x": 0.51, "pads": _LAYOUT_A},
	{"id": "D-116_page_candy_a", "land": "Candy", "exit_x": 0.51, "pads": _LAYOUT_A},
	{"id": "D-117_page_candy_b", "land": "Candy", "order": 2, "exit_x": 0.51, "pads": _LAYOUT_A},
	# Painted straight from the layout sketches: each land gets 2 more path shapes ("order" 1 and 3,
	# so a land's two pages next to each other always have different shapes).
	{"id": "D-118_page_meadow_c", "water": [Vector2(0.11, 0.69)], "land": "Meadow", "order": 1, "exit_x": 0.5, "pads": _LAYOUT_B},
	{"id": "D-119_page_meadow_d", "water": [Vector2(0.22, 0.38)], "land": "Meadow", "order": 3, "exit_x": 0.5, "pads": _LAYOUT_E},
	{"id": "D-120_page_forest_c", "water": [Vector2(0.78, 0.31), Vector2(0.89, 0.50)], "land": "Forest", "order": 1, "exit_x": 0.5, "pads": _LAYOUT_C,
		"smoke": [Vector2(0.85, 0.055)]},
	{"id": "D-121_page_forest_d", "water": [Vector2(0.67, 0.31)], "land": "Forest", "order": 3, "exit_x": 0.5, "pads": _LAYOUT_F},
	{"id": "D-122_page_beach_c", "water": [Vector2(0.22, 0.31), Vector2(0.22, 0.06), Vector2(0.11, 0.56)], "land": "Beach", "order": 1, "exit_x": 0.5, "pads": _LAYOUT_D},
	{"id": "D-123_page_beach_d", "water": [Vector2(0.78, 0.44), Vector2(0.78, 0.19), Vector2(0.78, 0.62)], "land": "Beach", "order": 3, "exit_x": 0.5, "pads": _LAYOUT_G},
	{"id": "D-124_page_snow_c", "land": "Snow", "order": 1, "exit_x": 0.5, "pads": _LAYOUT_B,
		"still_water": true, "smoke": [Vector2(0.1, 0.03), Vector2(0.94, 0.76)],
		"lights": [Vector2(0.62, 0.08), Vector2(0.4, 0.4), Vector2(0.62, 0.6)]},
	{"id": "D-125_page_snow_d", "land": "Snow", "order": 3, "exit_x": 0.5, "pads": _LAYOUT_F,
		"still_water": true, "lights": [Vector2(0.18, 0.47)]},
	{"id": "D-126_page_space_c", "land": "Space", "order": 1, "exit_x": 0.5, "pads": _LAYOUT_E},
	{"id": "D-127_page_space_d", "land": "Space", "order": 3, "exit_x": 0.5, "pads": _LAYOUT_C},
	{"id": "D-128_page_volcano_c", "lava": [Vector2(0.11, 0.62), Vector2(0.89, 0.81), Vector2(0.67, 0.50)], "land": "Volcano", "order": 1, "exit_x": 0.5, "pads": _LAYOUT_B,
		"smoke": [Vector2(0.8, 0.035), Vector2(0.13, 0.1), Vector2(0.92, 0.55)]},
	{"id": "D-129_page_volcano_d", "lava": [Vector2(0.78, 0.56)], "land": "Volcano", "order": 3, "exit_x": 0.5, "pads": _LAYOUT_G,
		"smoke": [Vector2(0.86, 0.04), Vector2(0.12, 0.02), Vector2(0.05, 0.41), Vector2(0.86, 0.87)]},
	{"id": "D-130_page_desert_c", "land": "Desert", "order": 1, "exit_x": 0.5, "pads": _LAYOUT_D},
	{"id": "D-131_page_desert_d", "land": "Desert", "order": 3, "exit_x": 0.5, "pads": _LAYOUT_C,
		"lights": [Vector2(0.82, 0.24)]},
	{"id": "D-132_page_jungle_c", "water": [Vector2(0.67, 0.31), Vector2(0.22, 0.56), Vector2(0.89, 0.50), Vector2(0.11, 0.38), Vector2(0.44, 0.69)], "land": "Jungle", "order": 1, "exit_x": 0.5, "pads": _LAYOUT_F},
	{"id": "D-133_page_jungle_d", "land": "Jungle", "order": 3, "exit_x": 0.5, "pads": _LAYOUT_G,
		"lights": [Vector2(0.07, 0.24), Vector2(0.86, 0.25), Vector2(0.79, 0.53), Vector2(0.79, 0.74), Vector2(0.19, 0.08)]},
	{"id": "D-134_page_candy_c", "land": "Candy", "order": 1, "exit_x": 0.5, "pads": _LAYOUT_E},
	{"id": "D-135_page_candy_d", "land": "Candy", "order": 3, "exit_x": 0.5, "pads": _LAYOUT_B},
]
## Page life (see PageLife, scenes/path/page_life.gd), in page coordinates (0..1, as unmirrored): "smoke" chimneys,
## "lights" windows and lamps that glow and flicker, "beams" the corner sunbeams come from, "water"
## where fish jump, "lava" where lava bubbles pop (found from the paintings' colours).
## Pad layouts (path shapes). A: the pages painted from the first Meadow page. B-G: the layout
## sketches (docs/art/art-asset-list.md, D-118…), pads where the sketch put them.
const _LAYOUT_B: Array[Vector3] = [Vector3(0.27, 0.86, 0.115), Vector3(0.73, 0.70, 0.115),
	Vector3(0.27, 0.52, 0.115), Vector3(0.73, 0.34, 0.115), Vector3(0.36, 0.14, 0.115)]
const _LAYOUT_C: Array[Vector3] = [Vector3(0.58, 0.87, 0.115), Vector3(0.80, 0.63, 0.115),
	Vector3(0.52, 0.43, 0.115), Vector3(0.22, 0.30, 0.115), Vector3(0.42, 0.10, 0.115)]
const _LAYOUT_D: Array[Vector3] = [Vector3(0.26, 0.87, 0.115), Vector3(0.24, 0.66, 0.115),
	Vector3(0.47, 0.48, 0.115), Vector3(0.76, 0.34, 0.115), Vector3(0.70, 0.12, 0.115)]
const _LAYOUT_E: Array[Vector3] = [Vector3(0.32, 0.88, 0.115), Vector3(0.76, 0.76, 0.115),
	Vector3(0.30, 0.57, 0.115), Vector3(0.74, 0.38, 0.115), Vector3(0.30, 0.18, 0.115)]
const _LAYOUT_F: Array[Vector3] = [Vector3(0.70, 0.87, 0.115), Vector3(0.76, 0.64, 0.115),
	Vector3(0.56, 0.44, 0.115), Vector3(0.28, 0.29, 0.115), Vector3(0.30, 0.10, 0.115)]
const _LAYOUT_G: Array[Vector3] = [Vector3(0.42, 0.88, 0.115), Vector3(0.22, 0.70, 0.115),
	Vector3(0.42, 0.52, 0.115), Vector3(0.24, 0.33, 0.115), Vector3(0.52, 0.14, 0.115)]
const _LAYOUT_A: Array[Vector3] = [
	Vector3(0.4954, 0.8767, 0.125), Vector3(0.5463, 0.6372, 0.1173), Vector3(0.4730, 0.3928, 0.1134),
	Vector3(0.5910, 0.2387, 0.1073), Vector3(0.4946, 0.0868, 0.1049)]
const PAGE_STOPS: int = 5
## The flat top of a pad inside its stone rim, as a part of its half-width (a stop's radius).
const PAD_INNER: float = 0.8
## Pages keep a phone's width on wide screens (centred, their sides fading into the land around).
const _PAGE_MAX_WIDTH: float = 900.0
## Pages overlap by this part of their height; the upper one fades in over the lower one there.
const PAGE_OVERLAP: float = 0.05
## Join pictures (assets/art/path/S-<lower>-<upper>.png): painted from the upper page's bottom
## SEAM_KEEP on top and the lower page's top SEAM_KEEP below, with new art between. Their middle
## SEAM_GAP (of a page's height) goes between the two pages, blending SEAM_BLEND into each.
const SEAM_KEEP: float = 0.36
const SEAM_GAP: float = 0.28
const SEAM_BLEND: float = 0.07


## The stop the child stands on, and the stops laid out (the full map: from the first stop to AHEAD
## past the current one; the small map: a few around it).
var current: int = 0
var first: int = 0
var last: int = 0
## The width laid out for (the PathView's width).
var width: float = 720.0
## 1 on the full map; smaller on the small (parent area) map.
var scale: float = 1.0
var spacing: float = 230.0
var margin: float = 220.0
## Space below the first stop (the full map keeps it clear of the Go! button).
var bottom: float = 420.0
## Painted pages in use: how many, their size and left edge.
var pages: int = 0
var page_size: Vector2 = Vector2.ZERO
var page_left: float = 0.0
## The trail, bottom to top (see trail_point).
var curve: Curve2D = Curve2D.new()

var _compact: bool = false
var _art_size: Callable
## The PAGES whose pictures exist.
var _available: Array[Dictionary] = []
var _seams: bool = false


## A path standing on stop `current_step`, laid out `layout_width` wide; `compact` is the small,
## read-only map (no painted pages).
func _init(current_step: int, compact: bool, layout_width: float, art_size: Callable = real_art) -> void:
	_compact = compact
	_art_size = art_size
	width = layout_width
	current = maxi(0, current_step)
	if compact:
		scale = 0.55
		first = maxi(0, current - 4)
		last = current + 2
	else:
		scale = 1.0
		first = 0
		last = current + AHEAD
	spacing = 230.0 * scale
	margin = 220.0 * scale
	bottom = margin if compact else 420.0
	_update_pages()
	_build_trail()


## The real pictures (assets/art/path/, through Art).
static func real_art(id: String) -> Vector2:
	var texture: Texture2D = Art.path_art(id)
	return texture.get_size() if texture != null else Vector2.ZERO


func _has_art(id: String) -> bool:
	return _art_size.call(id) != Vector2.ZERO


func content_height() -> float:
	return margin + bottom + _rise(last) - _rise(first)


## Where a stop's centre is drawn, in the PathView's coordinates.
func stop_point(step: int) -> Vector2:
	var x: float = PathScenery.trail_x(step, width)
	if is_painted(step):
		x = page_left + pad(step).x * page_size.x
	return Vector2(x, stop_y(step))


func stop_radius(step: int) -> float:
	if is_painted(step):
		return pad(step).z * page_size.x * PAD_INNER
	return (74.0 if step == current else 58.0) * scale


## How many painted pages the path uses (none in the small parent-area view).
func page_count() -> int:
	return pages


## Where painted page `page` is drawn.
func page_rect(page: int) -> Rect2:
	var page_bottom: float = stop_point(0).y + (1.0 - pad(0).y) * page_size.y - page * page_stride()
	return Rect2(Vector2(page_left, page_bottom - page_size.y), page_size)


## True if page `page` is drawn mirrored left to right (every other round of the pictures).
func page_mirrored(page: int) -> bool:
	var choices: Array[Dictionary] = _page_choices(page)
	return (_page_turn(page) / choices.size() + PathScenery.land_index(page * PAGE_STOPS)) % 2 == 1


## Where a point of painted page `page` is drawn (`at` in 0..1 of the unmirrored picture).
func page_point(page: int, at: Vector2) -> Vector2:
	var rect: Rect2 = page_rect(page)
	var x: float = 1.0 - at.x if page_mirrored(page) else at.x
	return rect.position + Vector2(x, at.y) * rect.size


## The picture id painted page `page` shows.
func page_art(page: int) -> String:
	return str(page_entry(page)["id"])


func page_entry(page: int) -> Dictionary:
	var choices: Array[Dictionary] = _page_choices(page)
	return choices[_page_turn(page) % choices.size()]


## Which of its land's pictures page `page` takes, counting on each time the path comes back to
## the land: its pages 0 and 1 the first time, 2 and 3 the next, and so on (then round again,
## mirrored the other way).
func _page_turn(page: int) -> int:
	var pages_per_land: int = PathScenery.LAND_LENGTH / PAGE_STOPS
	var visit: int = page / (pages_per_land * PathScenery.LANDS.size())
	return page % pages_per_land + visit * pages_per_land


## The pictures that can show page `page`: its land's (in their "order": a land's pages next to
## each other have different path shapes), or any if the land has none yet.
func _page_choices(page: int) -> Array[Dictionary]:
	var land: String = str(PathScenery.land_at(page * PAGE_STOPS)["name"])
	var choices: Array[Dictionary] = []
	for entry: Dictionary in _available:
		if str(entry["land"]) == land:
			choices.append(entry)
	if choices.is_empty():
		return _available
	choices.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.get("order", 0)) < int(b.get("order", 0)))
	return choices


## Height from one page's bottom to the next one's.
func page_stride() -> float:
	if _seams:
		return page_size.y * (1.0 + SEAM_GAP)
	return page_size.y * (1.0 - PAGE_OVERLAP)


## The join picture between page `page` and the one above it.
func seam_art(page: int) -> String:
	return "S-%s-%s" % [page_art(page).get_slice("_page_", 1), page_art(page + 1).get_slice("_page_", 1)]


## True when every join between the drawn pages has its picture (else pages overlap and fade).
func has_seams() -> bool:
	return _seams


## The point `weight` (0..1) of the way along the trail from stop `step` to the next one.
func trail_point(step: int, weight: float) -> Vector2:
	var from: float = curve.get_closest_offset(stop_point(step))
	var to: float = curve.get_closest_offset(stop_point(step + 1))
	return curve.sample_baked(lerpf(from, to, weight), true)


func _update_pages() -> void:
	pages = 0
	_available.clear()
	if not _compact:
		for page: Dictionary in PAGES:
			if _has_art(str(page["id"])):
				_available.append(page)
	if _available.is_empty():
		return
	# Every stop on a page, and one more page above the last stop (behind the mist).
	pages = ceili(float(last + 1) / PAGE_STOPS) + 1
	var picture: Vector2 = _art_size.call(str(_available[0]["id"]))
	var page_width: float = minf(width, _PAGE_MAX_WIDTH)
	page_size = Vector2(page_width, page_width * picture.y / picture.x)
	page_left = (width - page_width) * 0.5
	_seams = true
	for page: int in pages - 1:
		if not _has_art(seam_art(page)):
			_seams = false
			break


## True if the stop stands on a painted page's pad.
func is_painted(step: int) -> bool:
	return step >= 0 and step < pages * PAGE_STOPS


## The pad of a painted stop (see PAGES).
func pad(step: int) -> Vector3:
	var page: int = step / PAGE_STOPS
	var found: Vector3 = (page_entry(page)["pads"] as Array)[step % PAGE_STOPS]
	if page_mirrored(page):
		found.x = 1.0 - found.x
	return found


## How far above the first stop a stop is (below it for negative steps).
func _rise(step: int) -> float:
	var painted: int = pages * PAGE_STOPS
	if painted == 0 or step < 0:
		return step * spacing
	var first_pad: float = pad(0).y
	if step < painted:
		return (step / PAGE_STOPS) * page_stride() + (first_pad - pad(step).y) * page_size.y
	# Above the painted pages: from their top edge, the usual spacing.
	var pages_top: float = (pages - 1) * page_stride() + first_pad * page_size.y
	return pages_top + spacing * 0.7 + (step - painted) * spacing


func stop_y(step: int) -> float:
	return content_height() - bottom - (_rise(step) - _rise(first))


func _build_trail() -> void:
	curve = Curve2D.new()
	# The points of the trail, bottom to top; on the painted pages they follow the painted road
	# (`on_road`), above them they swing from stop to stop.
	var points: PackedVector2Array = PackedVector2Array()
	var on_road: Array[bool] = []
	# The trail starts below the first stop and goes on past the last one, into the mist.
	points.append(stop_point(first) + Vector2(0, bottom))
	on_road.append(is_painted(first))
	var last_painted: int = pages * PAGE_STOPS - 1
	for step: int in range(first, last + 1):
		points.append(stop_point(step))
		on_road.append(is_painted(step))
		if step >= last:
			break
		var road: PackedVector2Array = _road_between(step)
		for point: Vector2 in road:
			points.append(point)
			on_road.append(true)
		if step == last_painted and road.is_empty():
			# Where the painted path leaves the top page, so the trail above joins it.
			var top: Rect2 = page_rect(pages - 1)
			var exit: float = float(page_entry(pages - 1)["exit_x"])
			if page_mirrored(pages - 1):
				exit = 1.0 - exit
			points.append(Vector2(top.position.x + exit * top.size.x, top.position.y))
			on_road.append(false)
	points.append(stop_point(last) - Vector2(0, margin))
	on_road.append(false)
	var handle: Vector2 = Vector2(0, spacing * 0.45)
	for i: int in points.size():
		var h: Vector2 = handle
		if on_road[i]:
			# A gentle bend through the road's points (Catmull-Rom), so the walk keeps to the road.
			var before: Vector2 = points[maxi(0, i - 1)]
			var after: Vector2 = points[mini(points.size() - 1, i + 1)]
			h = (before - after) / 6.0
		var h_in: Vector2 = Vector2.ZERO if i == 0 else h
		var h_out: Vector2 = Vector2.ZERO if i == points.size() - 1 else -h
		curve.add_point(points[i], h_in, h_out)


## The painted road's points after stop `step` and before the next one (none off the pages or where
## a page has no road known). Over the top of a page it goes on up the next page's road.
func _road_between(step: int) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	if not is_painted(step):
		return out
	var page: int = step / PAGE_STOPS
	var pad_index: int = step % PAGE_STOPS
	var road: PackedVector2Array = page_road(page)
	var from: int = _road_index(road, _page_pads(page)[pad_index])
	if from < 0:
		return out
	var to: int = road.size()
	if pad_index < PAGE_STOPS - 1:
		to = _road_index(road, _page_pads(page)[pad_index + 1])
		if to < 0:
			return out
	for i: int in range(from + 1, to):
		out.append(page_point(page, road[i]))
	if pad_index == PAGE_STOPS - 1 and is_painted(step + 1):
		var next_road: PackedVector2Array = page_road(page + 1)
		var next_from: int = _road_index(next_road, _page_pads(page + 1)[0])
		for i: int in range(0, maxi(next_from, 0)):
			out.append(page_point(page + 1, next_road[i]))
	return out


## Where the pad at `centre` lies in `road` (the road goes through every pad's centre), or -1.
static func _road_index(road: PackedVector2Array, centre: Vector3) -> int:
	for i: int in road.size():
		if road[i].distance_to(Vector2(centre.x, centre.y)) < 0.002:
			return i
	return -1


## The road painted on page `page` (0..1 of the unmirrored picture), or none if it isn't known.
func page_road(page: int) -> PackedVector2Array:
	var road: PackedVector2Array = PathRoads.for_page(page_art(page))
	if road.is_empty() and _page_pads(page) == _LAYOUT_A:
		road = PackedVector2Array(PathRoads.ROAD_A)
	return road


## The pads of page `page` as in its picture (unmirrored).
func _page_pads(page: int) -> Array[Vector3]:
	return page_entry(page)["pads"]
