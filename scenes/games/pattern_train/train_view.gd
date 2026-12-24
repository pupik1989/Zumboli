class_name TrainView
extends Control
## The Pattern Train: a painted locomotive (Twemoji 🚂 without the picture) pulling a row of wagons
## on a chunky track that crosses the whole screen, each wagon carrying one big picture; one wagon is
## empty and shows a flat "?" in `accent` (the area colour, the calm storybook look). Draws itself, no scene needed.
## The game tells it what to do: drive in, fill the gap, hop a wagon (while a note plays), glow the
## wagons that carry a picture (the hint), drive away. Always laid out left to right.

const _LOCO_CODE: String = "1f682"
const _DIR: String = "res://assets/art/patterns/"
## Where the wheels are on the painted engine and wagon: centre and radius, in shares of the picture's
## width (tools/build_train_pictures.py has them in pixels). The L-45 wheel is drawn turning over them.
const _LOCO_WHEELS: Array[Vector3] = [Vector3(0.3277, 0.6163, 0.1267), Vector3(0.7174, 0.5868, 0.1563)]
const _WAGON_WHEELS: Array[Vector3] = [Vector3(0.3086, 0.4705, 0.0903), Vector3(0.6862, 0.4705, 0.0903)]
## The top of the chimney, as a part of the engine's drawn box, and the steam's puffs.
const _CHIMNEY: Vector2 = Vector2(0.285, 0.15)
const _PUFFS: int = 3
## The track: a soft bed on the grass, wooden sleepers, and the rail the wheels stand on.
const _BED: Color = Color(0.36, 0.42, 0.2, 0.28)
const _SLEEPER: Color = Color(0.62, 0.44, 0.29)
const _SLEEPER_EDGE: Color = Color(0.47, 0.32, 0.21)
const _RAIL: Color = Color(0.5, 0.53, 0.6)
const _RAIL_SHINE: Color = Color(0.74, 0.77, 0.83)
const _WAGON_COLORS: Array[Color] = [ShapePainter.COLORS["red"], ShapePainter.COLORS["yellow"],
	ShapePainter.COLORS["green"], ShapePainter.COLORS["blue"], ShapePainter.COLORS["purple"]]
const _GAP_FILL: Color = Color(1, 0.973, 0.922, 0.55)
## The hint glow.
const GLOW_COLOR: Color = AppTheme.GLOW
const _GAP: float = 3.0
const _LOCO_SHARE: float = 1.25
## The picture riding in a wagon, as a part of the wagon's width, and how much of it sinks into it.
const _CARGO: float = 0.92
const _CARGO_SINK: float = 0.3
const _MARGIN: float = 10.0
const _HOP_HEIGHT: float = 0.22
const _HOP_TIME: float = 0.22

var _sequence: Array[SortItem] = []
var _gap: int = -1
var _filled: bool = false
## The empty wagon's ring and "?" (the game's area colour).
var accent: Color = AppTheme.INK
var _slot: float = 100.0
## Per wagon: how far it is lifted (0..1) by a hop, and how strongly it glows (0..1) for the hint.
var _lift: Array[float] = []
var _glow: Array[float] = []
var _hint_item: SortItem = null
var _loco: Texture2D
var _wheel_tex: Texture2D
var _steam_tex: Texture2D
var _wagon_tex: Texture2D
## Shifts the whole train sideways (driving in and away), in pixels.
var _drive: float = 0.0:
	set(value):
		_drive = value
		queue_redraw()


func _init() -> void:
	layout_direction = Control.LAYOUT_DIRECTION_LTR
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	_loco = Art.texture(_DIR + "L-40c_locomotive.png")
	_wheel_tex = Art.texture(_DIR + "L-45_train_wheel.png")
	_steam_tex = Art.texture("res://assets/art/menu/C-63_map_steam.png")
	_wagon_tex = Art.texture(_DIR + "L-41c_wagon.png")
	resized.connect(_layout)


## A new train: `sequence` pictures, the wagon at `gap` left empty.
func setup(sequence: Array[SortItem], gap: int) -> void:
	_sequence = sequence
	_gap = gap
	_filled = false
	_hint_item = null
	_lift.clear()
	_glow.clear()
	for i: int in sequence.size():
		_lift.append(0.0)
		_glow.append(0.0)
	_layout()


## Comes in from the right edge and stops in place.
func drive_in(seconds: float = 0.7) -> void:
	_drive = size.x
	var tween: Tween = create_tween()
	tween.tween_property(self, "_drive", 0.0, seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await tween.finished


## Leaves to the left, then empties.
func drive_away(seconds: float = 0.8) -> void:
	var tween: Tween = create_tween()
	tween.tween_property(self, "_drive", -size.x * 1.1, seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	await tween.finished
	_sequence = []
	queue_redraw()


## Removes the train at once (the demo or "?" interrupts).
func clear() -> void:
	_sequence = []
	_drive = 0.0


## The right picture is now in the empty wagon.
func fill_gap() -> void:
	_filled = true
	_hint_item = null
	for i: int in _glow.size():
		_glow[i] = 0.0
	queue_redraw()


## One wagon jumps up and lands (the game plays its note at the same time).
func hop(index: int) -> void:
	if index < 0 or index >= _lift.size():
		return
	var tween: Tween = create_tween()
	tween.tween_method(_set_lift.bind(index), 0.0, 1.0, _HOP_TIME * 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_method(_set_lift.bind(index), 1.0, 0.0, _HOP_TIME * 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)


## The hint: every wagon carrying `item` glows and pulses twice, so the child sees where it repeats.
func hint(item: SortItem) -> void:
	_hint_item = item
	var tween: Tween = create_tween()
	for i: int in 2:
		tween.tween_method(_set_glow_all, 0.0, 1.0, 0.3)
		tween.tween_method(_set_glow_all, 1.0, 0.45, 0.3)


func hop_time() -> float:
	return _HOP_TIME


## The empty wagon, in global coordinates (cards are dropped on it).
func gap_rect_global() -> Rect2:
	var rect: Rect2 = _cargo_rect(_gap).grow(_slot * 0.1)
	return Rect2(get_global_rect().position + rect.position, rect.size)


## The centre of a wagon in global coordinates.
func wagon_center_global(index: int) -> Vector2:
	return get_global_rect().position + _cargo_rect(index).get_center()


func _set_lift(value: float, index: int) -> void:
	if index < _lift.size():
		_lift[index] = value
		queue_redraw()


func _set_glow_all(value: float) -> void:
	for i: int in _sequence.size():
		_glow[i] = value if _sequence[i] == _hint_item and i != _gap else 0.0
	queue_redraw()


## Slot size: the locomotive and all wagons fit across (with a margin, so nothing is cut at the
## edges), never taller than the view allows. Each slot is a wagon with its picture riding in it.
func _layout() -> void:
	var count: float = float(maxi(1, _sequence.size())) + _LOCO_SHARE
	var by_width: float = (size.x - _MARGIN * 2.0 - _GAP * (count - 1.0)) / count
	_slot = maxf(20.0, minf(by_width, size.y * 0.85 / _column_share()))
	queue_redraw()


## A slot's height as a part of its width: the picture riding in the wagon, and the wagon.
func _column_share() -> float:
	return _CARGO * (1.0 - _CARGO_SINK) + _wagon_aspect()


## The painted wagon's height as a part of its width (its see-through margin left out).
func _wagon_aspect() -> float:
	if _wagon_tex == null:
		return 0.55
	var region: Rect2 = Art.used_region(_wagon_tex)
	return region.size.y / region.size.x


func _train_left() -> float:
	var slots: float = float(_sequence.size()) + _LOCO_SHARE
	return (size.x - (_slot * slots + _GAP * (slots - 1.0))) / 2.0 + _drive


## A wagon's whole slot (the picture on top, the wagon below), lifted while it hops.
func _wagon_rect(index: int) -> Rect2:
	var x: float = _train_left() + (_slot + _GAP) * _LOCO_SHARE + (_slot + _GAP) * float(index)
	var lift: float = _lift[index] * _slot * _HOP_HEIGHT if index < _lift.size() else 0.0
	var height: float = _slot * _column_share()
	return Rect2(Vector2(x, _rail_y() - height - lift), Vector2(_slot, height))


## The picture riding in a wagon (cards are dropped on it).
func _cargo_rect(index: int) -> Rect2:
	var rect: Rect2 = _wagon_rect(index)
	var side: float = _slot * _CARGO
	return Rect2(Vector2(rect.get_center().x - side / 2.0, rect.position.y), Vector2(side, side))


## The bottom of the wheels.
func _rail_y() -> float:
	return size.y * 0.5 + _slot * _column_share() * 0.5


## Draws the painted part of `tex` `width` wide, its bottom middle on `bottom`, with its `wheels`
## turned as far as the train has driven.
func _draw_trimmed(tex: Texture2D, bottom: Vector2, width: float, wheels: Array[Vector3], tint: Color = Color.WHITE) -> void:
	var region: Rect2 = Art.used_region(tex)
	var drawn: Vector2 = Vector2(width, width * region.size.y / region.size.x)
	var box: Rect2 = Rect2(bottom - Vector2(drawn.x / 2.0, drawn.y), drawn)
	draw_texture_rect_region(tex, box, region, tint)
	if _wheel_tex == null:
		return
	var scale_by: float = width / region.size.x
	for wheel: Vector3 in wheels:
		var at: Vector2 = box.position + (Vector2(wheel.x, wheel.y) * tex.get_width() - region.position) * scale_by
		var radius: float = wheel.z * tex.get_width() * scale_by
		draw_set_transform(at, _drive / radius)
		draw_texture_rect(_wheel_tex, Rect2(-radius, -radius, radius * 2.0, radius * 2.0), false, tint)
	draw_set_transform_matrix(Transform2D.IDENTITY)


## Puffs trailing from the chimney: they rise as the train drives, and rest when it stands.
func _draw_steam(from: Vector2) -> void:
	if _steam_tex == null:
		return
	for k: int in _PUFFS:
		var age: float = fposmod(-_drive / (_slot * 2.5) + (float(k) + 0.35) / float(_PUFFS), 1.0)
		var at: Vector2 = from + Vector2(age * 0.35, -age * 0.4) * _slot
		Art.draw_fit(self, _steam_tex, at, _slot * (0.16 + age * 0.3), Color(1, 1, 1, 0.9 * (1.0 - age)))


func _draw() -> void:
	_draw_track()
	if _sequence.is_empty():
		return
	var loco_width: float = _slot * _LOCO_SHARE
	var bottom: Vector2 = Vector2(_train_left() + loco_width / 2.0, _rail_y())
	if _loco == null:
		Art.draw_fit(self, AvatarView.texture_for(_LOCO_CODE), bottom - Vector2(0, loco_width / 2.0), loco_width)
	else:
		var region: Rect2 = Art.used_region(_loco)
		var height: float = loco_width * region.size.y / region.size.x
		_draw_steam(bottom + Vector2((_CHIMNEY.x - 0.5) * loco_width, (_CHIMNEY.y - 1.0) * height))
		_draw_trimmed(_loco, bottom, loco_width, _LOCO_WHEELS)
	for i: int in _sequence.size():
		_draw_wagon(i)


## The track, from one edge of the screen to the other (the play field has margins), train or not.
func _draw_track() -> void:
	var top: float = _rail_y() - _slot * 0.02
	var from: float = -get_global_rect().position.x
	var width: float = get_viewport_rect().size.x
	var rail_h: float = _slot * 0.07
	var plank: Vector2 = Vector2(_slot * 0.2, _slot * 0.13)
	draw_rect(Rect2(from, top + rail_h, width, plank.y * 1.25), _BED)
	var wood: StyleBoxFlat = StyleBoxFlat.new()
	wood.bg_color = _SLEEPER
	wood.set_corner_radius_all(int(plank.y * 0.35))
	wood.border_color = _SLEEPER_EDGE
	wood.border_width_bottom = maxi(2, int(plank.y * 0.25))
	var x: float = from + plank.x * 0.3
	while x < from + width:
		draw_style_box(wood, Rect2(Vector2(x, top + rail_h * 0.6), plank))
		x += plank.x * 1.9
	draw_rect(Rect2(from, top, width, rail_h), _RAIL)
	draw_rect(Rect2(from, top, width, rail_h * 0.35), _RAIL_SHINE)


func _draw_wagon(index: int) -> void:
	var rect: Rect2 = _wagon_rect(index)
	var cargo: Rect2 = _cargo_rect(index)
	var is_gap: bool = index == _gap and not _filled
	var glow: float = _glow[index] if _glow.size() > index else 0.0
	if glow > 0.0:
		draw_circle(cargo.get_center(), cargo.size.x * 0.75, Color(GLOW_COLOR, 0.8 * glow))
	# The picture first, so the wagon's front hides its bottom: it rides inside the wagon.
	if is_gap:
		var card: StyleBoxFlat = StyleBoxFlat.new()
		card.set_corner_radius_all(int(cargo.size.x * 0.16))
		card.bg_color = _GAP_FILL
		card.border_color = accent
		card.set_border_width_all(maxi(3, int(cargo.size.x * 0.035)))
		draw_style_box(card, cargo)
	else:
		var shown: Rect2 = Rect2(cargo.position, Vector2(cargo.size.x, cargo.size.y * (1.0 - _CARGO_SINK * 0.6)))
		SortItemView.draw_item(self, _sequence[index], shown.grow(-cargo.size.x * 0.04))
	if _wagon_tex != null:
		_draw_trimmed(_wagon_tex, Vector2(rect.get_center().x, rect.end.y), _slot * 1.06, _WAGON_WHEELS, Color(1, 1, 1, 0.6 if is_gap else 1.0))
	else:
		var body: Rect2 = Rect2(Vector2(rect.position.x, rect.end.y - _slot * _wagon_aspect()), Vector2(_slot, _slot * _wagon_aspect() * 0.75))
		var style: StyleBoxFlat = StyleBoxFlat.new()
		style.set_corner_radius_all(int(_slot * 0.1))
		style.bg_color = _WAGON_COLORS[index % _WAGON_COLORS.size()]
		draw_style_box(style, body)
		var wheel_r: float = _slot * 0.1
		for side: float in [0.27, 0.73]:
			var wheel: Vector2 = Vector2(rect.position.x + _slot * side, rect.end.y - wheel_r)
			draw_circle(wheel, wheel_r, Color(0.2, 0.2, 0.24))
			draw_circle(wheel, wheel_r * 0.4, Color(0.6, 0.6, 0.66))
	if is_gap:
		# A flat "?" in the area colour, drawn twice a hair apart so it reads bold.
		var mark_box: Rect2 = Rect2(cargo.position, Vector2(cargo.size.x, cargo.size.y * (1.0 - _CARGO_SINK)))
		var font: Font = get_theme_default_font()
		var font_size: int = int(mark_box.size.y * 0.7)
		var glyph: Vector2 = font.get_string_size("?", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
		var at: Vector2 = mark_box.get_center() + Vector2(-glyph.x / 2.0, font.get_ascent(font_size) - glyph.y / 2.0)
		for nudge: float in [0.0, maxf(1.0, font_size * 0.04)]:
			draw_string(font, at + Vector2(nudge, 0), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, accent)
