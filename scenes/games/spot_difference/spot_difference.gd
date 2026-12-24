extends RoundGame
## Spot the Difference (careful looking): two pictures, one above the other, look the same, but a few
## things are different: a thing changed into another, or a thing is gone. Tap each difference (in
## either picture). A found difference gets a ring in both pictures. A tap on something that is the
## same gives a little wobble. After three wrong taps in a row one difference glows and the magnifier
## (L-12) hovers over it. A found difference is shown big in the magnifier for a moment. A picture is
## one trial: it counts as right with at most one wrong tap.
## Level fields: "items" (things in each picture), "diffs" (differences).

const _GAP: float = 20.0
## The cream frame around each picture, and the least room around a thing (a part of its space).
const _FRAME: float = 12.0
const _ROOM: float = 0.06
const _MAX_SIDE: float = 190.0

## One thing in the pictures: {"code", "at" (0..1 in the panel), "diff" (""/"changed"/"gone"),
## "other" (the changed code), "top", "bottom" (its two cards, or null), "found"}.
var _things: Array[Dictionary] = []
var _rings: Array[Rect2] = []
var _left: int = 0
var _overlay: RingOverlay


## One of the two pictures' backgrounds: a soft sky over two pale hills in a cream frame. Always drawn
## the same, so the only differences are the ones to find, and pale, so the things stand out.
class Scenery extends Control:
	const SKY: Color = Color("#dcedf7")
	const FAR_HILL: Color = Color("#d3e6b4")
	const NEAR_HILL: Color = Color("#c3dc9c")
	const RADIUS: float = 28.0

	func _init() -> void:
		layout_direction = Control.LAYOUT_DIRECTION_LTR
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var sky: StyleBoxFlat = StyleBoxFlat.new()
		sky.bg_color = SKY
		sky.set_corner_radius_all(int(RADIUS))
		sky.shadow_color = Color(0, 0, 0, 0.12)
		sky.shadow_size = 8
		sky.shadow_offset = Vector2(0, 5)
		draw_style_box(sky, Rect2(Vector2.ZERO, size))
		_hill(0.56, 0.07, 0.6, FAR_HILL)
		_hill(0.74, 0.08, 3.4, NEAR_HILL)
		# The frame goes last: it covers the hills' square corners.
		var frame: StyleBoxFlat = StyleBoxFlat.new()
		frame.draw_center = false
		frame.border_color = AppTheme.CREAM
		frame.set_border_width_all(int(_FRAME))
		frame.set_corner_radius_all(int(RADIUS))
		draw_style_box(frame, Rect2(Vector2.ZERO, size))

	## A hill across the picture: its top about `top` of the way down, rising and falling by `swell`.
	func _hill(top: float, swell: float, phase: float, color: Color) -> void:
		var inset: float = _FRAME * 0.7
		var points: PackedVector2Array = PackedVector2Array()
		for i: int in 33:
			var t: float = float(i) / 32.0
			points.append(Vector2(lerpf(inset, size.x - inset, t), size.y * (top + swell * sin(t * TAU * 0.8 + phase))))
		points.append(size - Vector2(inset, inset))
		points.append(Vector2(inset, size.y - inset))
		draw_colored_polygon(points, color)


## Draws the rings around the differences found, over both pictures, and the magnifier.
class RingOverlay extends Control:
	## Where the lens is in the magnifier picture, and its inner radius (shares of its width).
	const LENS_CENTER: Vector2 = Vector2(0.38, 0.37)
	const LENS_RADIUS: float = 0.245

	var rings: Array[Rect2] = []
	## The magnifier: its lens centre, picture width, the thing shown big in it, and how visible.
	var lens_at: Vector2 = Vector2.ZERO:
		set(value):
			lens_at = value
			queue_redraw()
	var lens_size: float = 240.0
	var lens_picture: Texture2D = null
	var lens_alpha: float = 0.0:
		set(value):
			lens_alpha = value
			queue_redraw()
	## Hovering (the hint): bobs gently in place.
	var lens_bob: bool = false
	var _magnifier: Texture2D = null
	var _time: float = 0.0

	func _init() -> void:
		layout_direction = Control.LAYOUT_DIRECTION_LTR
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		_magnifier = Art.ui_art("L-12_magnifier")

	func has_magnifier() -> bool:
		return _magnifier != null

	func _process(delta: float) -> void:
		_time += delta
		if lens_bob and lens_alpha > 0.0:
			queue_redraw()

	func _draw() -> void:
		for rect: Rect2 in rings:
			draw_arc(rect.get_center(), rect.size.x * 0.52, 0.0, TAU, 48, Color(1.0, 0.85, 0.3), 7.0, true)
		if _magnifier == null or lens_alpha <= 0.0:
			return
		var at: Vector2 = lens_at
		if lens_bob:
			at += Vector2(sin(_time * 2.2), cos(_time * 1.7)) * 6.0
		var tint: Color = Color(1, 1, 1, lens_alpha)
		draw_texture_rect(_magnifier, Rect2(at - LENS_CENTER * lens_size, Vector2(lens_size, lens_size)), false, tint)
		if lens_picture != null:
			# The thing, big in the glass (drawn over the lens's blue).
			Art.draw_fit(self, lens_picture, at, lens_size * LENS_RADIUS * 1.75, tint)


func _rule_text() -> String:
	return Loc.t("Find what is different!")


func _begin_trial(params: Dictionary) -> void:
	_build(int(params["items"]), int(params["diffs"]), true)
	prompt_label.text = Loc.plural(_left, "1 thing is different", "%d things are different")


func _misses_allowed(_params: Dictionary) -> int:
	return 1


func _panel(top: bool) -> Rect2:
	var height: float = (field.size.y - _GAP) / 2.0
	return Rect2(Vector2(0, 0 if top else height + _GAP), Vector2(field.size.x, height))


func _build(count: int, diffs: int, interactive: bool) -> void:
	_clear_field()
	_things.clear()
	_rings.clear()
	for top: bool in [true, false]:
		var back: Scenery = Scenery.new()
		back.position = _panel(top).position
		back.size = _panel(top).size
		field.add_child(back)
	var codes: Array[String] = PicturePool.pick(_rng, count + diffs)
	var side: float = _item_side(count)
	var spots: Array[Vector2] = _spread(count, side)
	var changed: Array = range(count)
	PicturePool.shuffle(_rng, changed)
	changed = changed.slice(0, diffs)
	for i: int in count:
		var thing: Dictionary = {"code": codes[i], "at": spots[i], "diff": "", "other": "", "found": false}
		if changed.has(i):
			thing["diff"] = "gone" if _rng.randf() < 0.35 else "changed"
			thing["other"] = codes[count + changed.find(i)]
		for top: bool in [true, false]:
			var code: String = codes[i]
			if not top and thing["diff"] == "gone":
				thing["bottom"] = null
				continue
			if not top and thing["diff"] == "changed":
				code = str(thing["other"])
			var panel: Rect2 = _panel(top)
			var cell: Rect2 = Rect2(panel.position + spots[i] * panel.size - Vector2(side, side) / 2.0, Vector2(side, side))
			var card: PictureCard = _add_card(code, cell)
			card.face_color = Color(1, 1, 1, 0.0)
			card.pad = 0.03
			card.value = i
			card.tappable = interactive
			card.pressed.connect(_on_thing)
			thing["top" if top else "bottom"] = card
		_things.append(thing)
	_left = diffs
	_overlay = RingOverlay.new()
	_overlay.size = field.size
	field.add_child(_overlay)


## Columns and rows for `count` things in a picture of `area`: the split that lets them be biggest (at
## least two rows, so it stays a scene and not a line).
static func _split(count: int, area: Vector2) -> Vector2i:
	var best: Vector2i = Vector2i(count, 1)
	var best_side: float = 0.0
	for rows: int in range(mini(2, count), count + 1):
		var columns: int = ceili(float(count) / float(rows))
		var side: float = minf(area.x / float(columns), area.y / float(rows))
		if side > best_side:
			best_side = side
			best = Vector2i(columns, rows)
	return best


## The room for things inside a picture's frame.
func _inside_size() -> Vector2:
	return _panel(true).size - Vector2.ONE * _FRAME * 2.0


func _item_side(count: int) -> float:
	var area: Vector2 = _inside_size()
	var split: Vector2i = _split(count, area)
	return minf(minf(area.x / float(split.x), area.y / float(split.y)) * (1.0 - _ROOM), _MAX_SIDE)


## `count` spots (0..1 of a panel) for things `side` wide: each has its own space and is moved about
## in it as far as it goes, so no two ever overlap.
func _spread(count: int, side: float) -> Array[Vector2]:
	var area: Vector2 = _inside_size()
	var split: Vector2i = _split(count, area)
	var space: Vector2 = area / Vector2(split)
	var slots: Array = range(split.x * split.y)
	PicturePool.shuffle(_rng, slots)
	var spare: Vector2 = ((space - Vector2(side, side)) / 2.0).max(Vector2.ZERO)
	var out: Array[Vector2] = []
	for k: int in count:
		var slot: int = int(slots[k])
		var at: Vector2 = (Vector2(slot % split.x, slot / split.x) + Vector2(0.5, 0.5)) * space
		at += Vector2(_rng.randf_range(-spare.x, spare.x), _rng.randf_range(-spare.y, spare.y))
		out.append((at + Vector2.ONE * _FRAME) / _panel(true).size)
	return out


func _on_thing(card: PictureCard) -> void:
	if not is_playing():
		return
	var thing: Dictionary = _things[int(card.value)]
	if str(thing["diff"]).is_empty():
		var hint: bool = _wrong_try("notDifferent")
		card.wobble()
		_play_fx(_tones.try_again())
		if hint:
			_hint()
		return
	if bool(thing["found"]):
		return
	_trial.right_step()
	_mark(thing)
	_play_fx(_tones.success_chime())
	_left -= 1
	prompt_label.text = Loc.plural(_left, "1 thing is different", "%d things are different") if _left > 0 else Loc.t("All found!")
	if _left == 0:
		_settle()
		await _wait(0.7)
		_answer_settled()


func _mark(thing: Dictionary) -> void:
	thing["found"] = true
	for key: String in ["top", "bottom"]:
		var card: PictureCard = thing.get(key, null)
		var panel: Rect2 = _panel(key == "top")
		var side: float = _item_side(_things.size())
		var at: Vector2 = panel.position + Vector2(thing["at"]) * panel.size
		_rings.append(Rect2(at - Vector2(side, side) / 2.0, Vector2(side, side)))
		if card != null:
			card.glowing = false
			card.tappable = false
			card.pop()
	_overlay.rings = _rings
	_overlay.queue_redraw()
	_magnify(thing, false)


## The magnifier glides over `thing` in the top picture and shows it big. A found thing: for a
## moment, then the magnifier fades away. The hint (`stay`): it hovers there until found.
func _magnify(thing: Dictionary, stay: bool) -> void:
	if not _overlay.has_magnifier():
		return
	var overlay: RingOverlay = _overlay
	var panel: Rect2 = _panel(true)
	var target: Vector2 = panel.position + Vector2(thing["at"]) * panel.size
	var side: float = _item_side(_things.size())
	overlay.lens_size = minf(side * 1.4 / (RingOverlay.LENS_RADIUS * 2.0), 320.0)
	overlay.lens_picture = PicturePool.texture(str(thing["code"]))
	overlay.lens_bob = false
	if overlay.lens_alpha <= 0.0:
		overlay.lens_at = target + Vector2(120, 160)
	var tween: Tween = overlay.create_tween()
	tween.tween_property(overlay, "lens_at", target, 0.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(overlay, "lens_alpha", 1.0, 0.2)
	if stay:
		tween.tween_callback(func() -> void: overlay.lens_bob = true)
		return
	tween.tween_interval(0.7)
	tween.tween_property(overlay, "lens_alpha", 0.0, 0.3)


func _hint() -> void:
	for thing: Dictionary in _things:
		if not str(thing["diff"]).is_empty() and not bool(thing["found"]):
			var card: PictureCard = thing["top"]
			card.glowing = true
			_magnify(thing, true)
			return


func _run_demo() -> void:
	prompt_label.text = Loc.t("Find what is different!")
	_say(Loc.t("The two pictures look the same. But one thing is different. Find it!"))
	_build(4, 1, false)
	await _demo_wait(0.8)
	for thing: Dictionary in _things:
		if not str(thing["diff"]).is_empty():
			var card: PictureCard = thing["top"]
			await _pointer.tap_at(_center_in_self(card))
			_mark(thing)
			_play_fx(_tones.success_chime())
	await _demo_wait(1.0)
	_clear_field()
