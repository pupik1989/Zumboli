class_name StickerView
extends Control
## One sticker (StickerBook) on screen: the treasure's picture with a white paper rim. In the sticker
## book the child drags it anywhere (`movable`); elsewhere it is only shown and taps go through it.

signal picked_up(view: StickerView)
## Let go: the book reads the middle of the sticker (`middle()`).
signal put_down(view: StickerView)

const _SHADER: String = "res://scripts/ui/sticker.gdshader"
const _LIFTED: float = 1.14
## A little turned, each its own way, as stuck on by hand.
const _TURN: float = 0.09

var n: int = 0
var movable: bool = false:
	set(value):
		movable = value
		mouse_filter = Control.MOUSE_FILTER_STOP if value else Control.MOUSE_FILTER_IGNORE

var _tex: Texture2D
var _held: bool = false
var _grab: Vector2 = Vector2.ZERO


func _init(sticker: int, side: float) -> void:
	n = sticker
	name = "Sticker%d" % sticker
	layout_direction = Control.LAYOUT_DIRECTION_LTR
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	rotation = sin(sticker * 1.9) * _TURN
	set_side(side)
	_tex = Art.texture(StickerBook.art_path(sticker))
	if _tex == null:
		return
	var painted: Rect2 = Art.used_region(_tex)
	var square: float = maxf(painted.size.x, painted.size.y)
	var paper: ShaderMaterial = ShaderMaterial.new()
	paper.shader = load(_SHADER)
	paper.set_shader_parameter("middle", painted.get_center() / _tex.get_size())
	paper.set_shader_parameter("span", Vector2.ONE * square / _tex.get_size())
	material = paper


func has_picture() -> bool:
	return _tex != null


func set_side(side: float) -> void:
	size = Vector2(side, side)
	pivot_offset = size / 2.0


## Its middle, in the parent's coordinates.
func middle() -> Vector2:
	return position + size / 2.0


func move_middle_to(at: Vector2) -> void:
	position = at - size / 2.0


func is_held() -> bool:
	return _held


## Lands on the picture from above: big, then its own size, `delay` seconds from now.
func land(delay: float = 0.0) -> void:
	scale = Vector2.ONE * 2.2
	modulate.a = 0.0
	var tween: Tween = create_tween()
	tween.tween_interval(delay)
	tween.tween_property(self, "modulate:a", 1.0, 0.12)
	tween.parallel().tween_property(self, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## The empty corners of the square aren't the sticker, so the one behind can be reached.
func _has_point(point: Vector2) -> bool:
	return point.distance_to(size / 2.0) <= size.x * 0.5


func _gui_input(event: InputEvent) -> void:
	if not movable:
		return
	var button: InputEventMouseButton = event as InputEventMouseButton
	if button != null and button.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		if button.pressed:
			_held = true
			_grab = _in_parent(button.position) - position
			_lift(true)
			picked_up.emit(self)
		elif not button.pressed and _held:
			_held = false
			_lift(false)
			put_down.emit(self)
	elif _held and event is InputEventMouseMotion:
		accept_event()
		position = _in_parent((event as InputEventMouseMotion).position) - _grab


## A touch on this (turned, lifted) sticker, in the parent's coordinates.
func _in_parent(at: Vector2) -> Vector2:
	return get_transform() * at


func _lift(up: bool) -> void:
	var tween: Tween = create_tween().set_parallel()
	tween.tween_property(self, "scale", Vector2.ONE * (_LIFTED if up else 1.0), 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "modulate:a", 1.0, 0.1)
	if material != null:
		(material as ShaderMaterial).set_shader_parameter("lift", 1.0 if up else 0.0)


func _draw() -> void:
	if _tex != null:
		draw_texture_rect(_tex, Rect2(Vector2.ZERO, size), false)
