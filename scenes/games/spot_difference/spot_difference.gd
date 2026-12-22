extends RoundGame
## Spot the Difference (careful looking): two pictures, one above the other, look the same, but a few
## things are different: a thing changed into another, or a thing is gone. Tap each difference (in
## either picture). A found difference gets a ring in both pictures. A tap on something that is the
## same gives a little wobble. After three wrong taps in a row one difference glows and the magnifier
## (L-12) hovers over it. A found difference is shown big in the magnifier for a moment. A picture is
## one trial: it counts as right with at most one wrong tap.
## Level fields: "items" (things in each picture), "diffs" (differences).

const _GAP: float = 20.0

## One thing in the pictures: {"code", "at" (0..1 in the panel), "diff" (""/"changed"/"gone"),
## "other" (the changed code), "top", "bottom" (its two cards, or null), "found"}.
var _things: Array[Dictionary] = []
var _rings: Array[Rect2] = []
var _left: int = 0
var _misses: int = 0
var _wrong_in_a_row: int = 0
var _overlay: RingOverlay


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
			draw_arc(rect.get_center(), rect.size.x * 0.62, 0.0, TAU, 48, Color(1.0, 0.85, 0.3), 7.0, true)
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
	_misses = 0
	_wrong_in_a_row = 0
	_build(int(params["items"]), int(params["diffs"]), true)
	prompt_label.text = Loc.plural(_left, "1 thing is different", "%d things are different")


func _panel(top: bool) -> Rect2:
	var height: float = (field.size.y - _GAP) / 2.0
	return Rect2(Vector2(0, 0 if top else height + _GAP), Vector2(field.size.x, height))


func _build(count: int, diffs: int, interactive: bool) -> void:
	_clear_field()
	_things.clear()
	_rings.clear()
	for top: bool in [true, false]:
		var back: Panel = Panel.new()
		back.layout_direction = Control.LAYOUT_DIRECTION_LTR
		var style: StyleBoxFlat = StyleBoxFlat.new()
		style.bg_color = Color(0.93, 0.97, 0.9) if top else Color(0.93, 0.95, 0.99)
		style.set_corner_radius_all(28)
		back.add_theme_stylebox_override("panel", style)
		back.position = _panel(top).position
		back.size = _panel(top).size
		back.mouse_filter = Control.MOUSE_FILTER_IGNORE
		field.add_child(back)
	var codes: Array[String] = PicturePool.pick(_rng, count + diffs)
	var spots: Array[Vector2] = _spread(count)
	var changed: Array = range(count)
	PicturePool.shuffle(_rng, changed)
	changed = changed.slice(0, diffs)
	var side: float = _item_side(count)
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
			card.value = i
			card.tappable = interactive
			card.pressed.connect(_on_thing)
			thing["top" if top else "bottom"] = card
		_things.append(thing)
	_left = diffs
	_overlay = RingOverlay.new()
	_overlay.size = field.size
	field.add_child(_overlay)


func _item_side(count: int) -> float:
	var panel: Rect2 = _panel(true)
	return clampf(sqrt(panel.size.x * panel.size.y / float(count)) * 0.55, 70.0, 150.0)


## `count` spots (0..1) spread over a panel without overlapping: a jittered grid.
func _spread(count: int) -> Array[Vector2]:
	var columns: int = ceili(sqrt(float(count) * 1.6))
	var rows: int = ceili(float(count) / float(columns))
	var slots: Array = range(columns * rows)
	PicturePool.shuffle(_rng, slots)
	var out: Array[Vector2] = []
	for k: int in count:
		var slot: int = int(slots[k])
		var x: float = (float(slot % columns) + 0.5 + _rng.randf_range(-0.18, 0.18)) / float(columns)
		var y: float = (float(slot / columns) + 0.5 + _rng.randf_range(-0.15, 0.15)) / float(rows)
		out.append(Vector2(lerpf(0.1, 0.9, x), lerpf(0.14, 0.86, y)))
	return out


func _on_thing(card: PictureCard) -> void:
	if not is_playing():
		return
	var thing: Dictionary = _things[int(card.value)]
	if str(thing["diff"]).is_empty():
		_misses += 1
		_wrong_in_a_row += 1
		_count_error("notDifferent")
		card.wobble()
		_play_fx(_tones.try_again())
		if _wrong_in_a_row == 3:
			_hint()
		return
	if bool(thing["found"]):
		return
	_wrong_in_a_row = 0
	_mark(thing)
	_play_fx(_tones.success_chime())
	_left -= 1
	prompt_label.text = Loc.plural(_left, "1 thing is different", "%d things are different") if _left > 0 else Loc.t("All found!")
	if _left == 0:
		_settle()
		await _wait(0.7)
		_answer(_misses <= 1, true)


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
			_count_hint_shown()
			return


func _run_demo() -> void:
	prompt_label.text = Loc.t("Find what is different!")
	_say(Loc.t("The two pictures look the same. But one thing is different. Find it!"))
	_build(4, 1, false)
	await _wait(0.8)
	await _until_said()
	for thing: Dictionary in _things:
		if not str(thing["diff"]).is_empty():
			var card: PictureCard = thing["top"]
			await _pointer.tap_at(_center_in_self(card))
			_mark(thing)
			_play_fx(_tones.success_chime())
	await _wait(1.0)
	_clear_field()
