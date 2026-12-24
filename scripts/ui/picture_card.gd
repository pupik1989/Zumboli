class_name PictureCard
extends Control
## A big, tappable picture card for the round games: a Twemoji picture (or anything drawn by a
## Callable) on a soft rounded card. It can be face down (a plain back with a star), glow as a hint,
## wobble for "not this one", pop for "yes", and fade away. Emits `pressed` when touched while
## `tappable`. Pictures are loaded before drawing (a texture first loaded in _draw shows blank).

signal pressed(card: PictureCard)
## A `draggable` card was let go, with its middle at `at` (global); the game decides what happens next.
signal dropped(card: PictureCard, at: Vector2)

const _FACE: Color = Color(1, 1, 1, 0.92)
const _BACK: Color = Color(0.4, 0.5, 0.95)
const _BACK_LINE: Color = Color(1, 1, 1, 0.5)
const _GLOW: Color = Color(1.0, 0.9, 0.4)
const _PAD: float = 0.14
## A spot's height as a part of its circle's width: the circle, then room for its shadow.
const _SPOT_HEIGHT: float = 1.12

## Free for the game's own use (e.g. a pair id or a cell index).
var value: Variant = null
var texture: Texture2D
## Draws the picture instead of `texture`: func(canvas: CanvasItem, rect: Rect2).
var painter: Callable
var face_up: bool = true:
	set(v):
		face_up = v
		queue_redraw()
var tappable: bool = true
## The card follows the finger (Switch Sort's card); see `dropped` and go_home().
var draggable: bool = false:
	set(v):
		draggable = v
		if not v:
			_dragging = false
## Shows a soft glowing ring (a hint).
var glowing: bool = false:
	set(v):
		glowing = v
		queue_redraw()
## Draws the picture flipped left to right (Odd One Out's hardest level).
var mirrored: bool = false
## The empty edge around the picture, as a part of the card's shorter side.
var pad: float = _PAD
## Card colour behind the picture.
var face_color: Color = _FACE
## Shows the painted empty card (a dashed outline: a picture is missing here) instead of a picture.
var empty_slot: bool = false:
	set(value):
		empty_slot = value
		queue_redraw()
var tint: Color = Color.WHITE
## A spot on the ground (the calm storybook look, Switch Sort's places to sort into): a cream circle
## with a ring in `ring_color`, the picture inside and a soft oval shadow under it; a hint glows
## around the circle. See spot_rect().
var spot: bool = false:
	set(value):
		spot = value
		queue_redraw()
var ring_color: Color = AppTheme.INK
## With a colour: an outline around the card (an empty place, in the area's colour).
var outline: Color = Color.TRANSPARENT
## A soft shadow under the card, as if it lay a little above the page (the calm storybook look).
var lifted: bool = false

var _alive: bool = true
var _dragging: bool = false
## Where the card was held, from its corner (in the parent's coordinates).
var _grab_offset: Vector2 = Vector2.ZERO
## Where the card rested before it was dragged (in the parent's coordinates).
var _home: Vector2 = Vector2.ZERO
var _going_home: Tween


func _init() -> void:
	layout_direction = Control.LAYOUT_DIRECTION_LTR
	mouse_filter = Control.MOUSE_FILTER_STOP


## A card of `card_size` px showing a Twemoji code (or nothing, with a painter set later).
func setup(code: String, card_size: Vector2) -> PictureCard:
	if not code.is_empty():
		texture = PicturePool.texture(code)
	custom_minimum_size = card_size
	size = card_size
	pivot_offset = card_size / 2.0
	return self


func is_alive() -> bool:
	return _alive


## Turns the card over with a little squash (face up or face down).
func flip(up: bool) -> void:
	var tween: Tween = create_tween()
	tween.tween_property(self, "scale:x", 0.0, 0.12)
	tween.tween_callback(func() -> void: face_up = up)
	tween.tween_property(self, "scale:x", 1.0, 0.12)
	await tween.finished


## "Yes!": a happy bounce.
func pop() -> void:
	var tween: Tween = create_tween()
	tween.tween_property(self, "scale", Vector2(1.15, 1.15), 0.1)
	tween.tween_property(self, "scale", Vector2.ONE, 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## "Not this one": a small wobble, no punishment.
func wobble() -> void:
	var tween: Tween = create_tween()
	tween.tween_property(self, "rotation", 0.18, 0.07)
	tween.tween_property(self, "rotation", -0.18, 0.1)
	tween.tween_property(self, "rotation", 0.0, 0.07)


## Appears with a pop (after `delay` seconds).
func appear(delay: float = 0.0) -> void:
	modulate.a = 0.0
	scale = Vector2(0.6, 0.6)
	var tween: Tween = create_tween().set_parallel()
	tween.tween_property(self, "modulate:a", 1.0, 0.2).set_delay(delay)
	tween.tween_property(self, "scale", Vector2.ONE, 0.25).set_delay(delay).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Fades away and frees itself.
func vanish() -> void:
	_alive = false
	tappable = false
	draggable = false
	var tween: Tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.25)
	tween.tween_callback(queue_free)


## Dropped in the open: the card glides back to where it was picked up.
func go_home() -> void:
	_going_home = create_tween()
	_going_home.tween_property(self, "position", _home, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _gui_input(event: InputEvent) -> void:
	if _alive and draggable:
		_drag_input(event)
		return
	var press: InputEventMouseButton = event as InputEventMouseButton
	if _alive and tappable and press != null and press.pressed and press.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		pressed.emit(self)


func _drag_input(event: InputEvent) -> void:
	var button: InputEventMouseButton = event as InputEventMouseButton
	if button != null and button.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		if button.pressed:
			if _going_home != null and _going_home.is_running():
				_going_home.kill()  # caught on its way: home stays where it was
			else:
				_home = position
			_dragging = true
			_grab_offset = get_transform() * button.position - position
			z_index = 5
		elif _dragging:
			_dragging = false
			z_index = 0
			dropped.emit(self, get_global_rect().get_center())
		return
	var motion: InputEventMouseMotion = event as InputEventMouseMotion
	if _dragging and motion != null:
		accept_event()
		position = get_transform() * motion.position - _grab_offset


## The spot's circle (local): as wide as fits with room for its shadow below, at the top, centred.
func spot_rect() -> Rect2:
	var d: float = minf(size.x, size.y / _SPOT_HEIGHT)
	return Rect2((size.x - d) / 2.0, 0.0, d, d)


func _draw() -> void:
	if spot and face_up:
		_draw_spot()
		return
	var rect: Rect2 = Rect2(Vector2.ZERO, size)
	var radius: int = int(minf(size.x, size.y) * 0.16)
	if glowing:
		var glow: StyleBoxFlat = StyleBoxFlat.new()
		glow.bg_color = Color(_GLOW, 0.55)
		glow.set_corner_radius_all(radius + 8)
		draw_style_box(glow, rect.grow(8))
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.set_corner_radius_all(radius)
	if not face_up:
		if Art.draw_panel(self, Art.ui_art("L-10_card_back"), rect):
			return
		box.bg_color = _BACK
		draw_style_box(box, rect)
		_draw_star(rect.get_center(), minf(size.x, size.y) * 0.22)
		return
	if empty_slot and Art.draw_panel(self, Art.ui_art("L-11_empty_card"), rect):
		return
	box.bg_color = face_color
	if lifted:
		box.shadow_color = Color(0, 0, 0, 0.12)
		box.shadow_size = int(minf(size.x, size.y) * 0.06)
		box.shadow_offset = Vector2(0, 6)
		box.anti_aliasing = true
	if outline.a > 0.0:
		box.border_color = outline
		box.set_border_width_all(maxi(3, int(minf(size.x, size.y) * 0.035)))
	draw_style_box(box, rect)
	var inner: Rect2 = rect.grow(-minf(size.x, size.y) * pad)
	if painter.is_valid():
		painter.call(self, inner)
	elif texture != null:
		if mirrored:
			draw_set_transform(Vector2(size.x, 0), 0.0, Vector2(-1, 1))
		draw_texture_rect(texture, inner, false, tint)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_spot() -> void:
	var circle: Rect2 = spot_rect()
	var d: float = circle.size.x
	var center: Vector2 = circle.get_center()
	var shadow: PackedVector2Array = PackedVector2Array()
	var below: Vector2 = Vector2(center.x, d + (minf(size.y, d * _SPOT_HEIGHT) - d) * 0.5)
	for i: int in 32:
		var a: float = TAU * float(i) / 32.0
		shadow.append(below + Vector2(cos(a) * d * 0.42, sin(a) * d * 0.05))
	draw_colored_polygon(shadow, Color(0, 0, 0, 0.14))
	if glowing:
		var halo: Color = AppTheme.GLOW
		for k: int in 3:
			halo.a = 0.5 - 0.15 * k
			draw_circle(center, d * (0.53 + 0.035 * k), halo, false, d * 0.04, true)
	var ring: float = d * 0.05
	draw_circle(center, d / 2.0 - ring / 2.0, AppTheme.CREAM, true, -1.0, true)
	draw_circle(center, d / 2.0 - ring / 2.0, ring_color, false, ring, true)
	var inner: float = d * 0.62
	var picture: Rect2 = Rect2(center - Vector2(inner, inner) / 2.0, Vector2(inner, inner))
	if painter.is_valid():
		painter.call(self, picture)
	elif texture != null:
		draw_texture_rect(texture, picture, false, tint)


func _draw_star(center: Vector2, r: float) -> void:
	var points: PackedVector2Array = PackedVector2Array()
	for i: int in 10:
		var angle: float = -PI / 2.0 + TAU * float(i) / 10.0
		points.append(center + Vector2(cos(angle), sin(angle)) * (r if i % 2 == 0 else r * 0.45))
	draw_colored_polygon(points, _BACK_LINE)
