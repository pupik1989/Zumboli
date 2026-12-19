class_name SpaceShip
extends Control
## The child's little rocket. When a blue star is caught it glides under the star and zaps it
## with a friendly beam. On yellow-star levels it can glow gold: then yellow stars may be tapped.
## Painted art (assets/art/space/ E-10, E-11, E-12, E-07), or shapes drawn in code without it.

const _GLIDE_TIME: float = 0.2
const _BEAM_TIME: float = 0.25
const _BODY: Color = Color(0.92, 0.94, 1.0)
const _ACCENT: Color = Color(1.0, 0.45, 0.4)
const _WINDOW: Color = Color(0.35, 0.75, 1.0)
const _FLAME: Color = Color(1.0, 0.75, 0.2)
const _BEAM: Color = Color(0.55, 0.95, 1.0, 0.85)
const GLOW_COLOR: Color = Color(1.0, 0.84, 0.2)
## The rocket fills this part of its picture's height (the glowing one has room for the glow).
const _ROCKET_PART: float = 0.755
const _BEAM_WIDTH: float = 64.0

var _beam_target: Vector2 = Vector2.ZERO
var _beam_on: bool = false
var _flicker: float = 0.0
var _glowing: bool = false
var _tween: Tween
## The rocket's flame-flicker frames (empty: the single picture). The flame flickers all the time,
## a little faster while the rocket glides to a star.
var _frames: Array[Texture2D] = []


func _init() -> void:
	# Placed by `position`, often before it is in the tree; a right-to-left (Hebrew) layout would
	# mirror that against a parent with no width yet, off the screen. The games are left to right.
	layout_direction = Control.LAYOUT_DIRECTION_LTR
	custom_minimum_size = Vector2(110, 150)
	_frames = Art.frames(Art.SPACE_DIR + "E-10_rocket")
	size = custom_minimum_size
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Glides under `target` (in the parent's coordinates) and shows a short beam to it.
func zap(target: Vector2) -> void:
	if _tween != null:
		_tween.kill()
	var x: float = clampf(target.x - size.x / 2.0, 0.0, get_parent_control().size.x - size.x)
	_tween = create_tween()
	_tween.tween_property(self, "position:x", x, _GLIDE_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_tween.tween_callback(_show_beam.bind(target))
	_tween.tween_interval(_BEAM_TIME)
	_tween.tween_callback(_hide_beam)


func set_glow(on: bool) -> void:
	_glowing = on
	queue_redraw()


func is_glowing() -> bool:
	return _glowing


func _show_beam(target: Vector2) -> void:
	_beam_target = target
	_beam_on = true
	queue_redraw()


func _hide_beam() -> void:
	_beam_on = false
	queue_redraw()


func _process(delta: float) -> void:
	_flicker += delta * 12.0
	queue_redraw()


func _draw() -> void:
	var rocket: Texture2D = Art.space_art("E-10_rocket")
	if rocket != null:
		var flying: bool = _tween != null and _tween.is_running()
		rocket = Art.frame_of(_frames, int(_flicker * (1.0 if flying else 0.7)), rocket)
		_draw_art(rocket)
		return
	var w: float = size.x
	var h: float = size.y
	var nose: Vector2 = Vector2(w / 2.0, 0)
	if _beam_on:
		var local_target: Vector2 = _beam_target - position
		draw_line(nose, local_target, _BEAM, 14.0)
		draw_circle(local_target, 26.0, Color(_BEAM, 0.5))
	if _glowing:
		var pulse: float = 0.5 + 0.5 * sin(_flicker * 0.35)
		var center: Vector2 = Vector2(w / 2.0, h * 0.5)
		draw_circle(center, h * 0.62, Color(GLOW_COLOR, 0.12 + 0.1 * pulse))
		draw_circle(center, h * 0.48, Color(GLOW_COLOR, 0.2 + 0.1 * pulse))
		draw_arc(center, h * 0.62, 0.0, TAU, 48, Color(GLOW_COLOR, 0.8), 4.0)
	# Flame.
	var flame_len: float = 26.0 + sin(_flicker) * 6.0
	draw_colored_polygon(PackedVector2Array([
		Vector2(w * 0.38, h * 0.82), Vector2(w * 0.62, h * 0.82), Vector2(w / 2.0, h * 0.82 + flame_len)]), _FLAME)
	# Fins.
	draw_colored_polygon(PackedVector2Array([
		Vector2(w * 0.3, h * 0.5), Vector2(w * 0.3, h * 0.85), Vector2(0, h * 0.85)]), _ACCENT)
	draw_colored_polygon(PackedVector2Array([
		Vector2(w * 0.7, h * 0.5), Vector2(w * 0.7, h * 0.85), Vector2(w, h * 0.85)]), _ACCENT)
	# Body.
	var body: StyleBoxFlat = StyleBoxFlat.new()
	body.bg_color = _BODY
	body.corner_radius_top_left = int(w * 0.3)
	body.corner_radius_top_right = int(w * 0.3)
	body.corner_radius_bottom_left = 10
	body.corner_radius_bottom_right = 10
	draw_style_box(body, Rect2(Vector2(w * 0.25, h * 0.05), Vector2(w * 0.5, h * 0.8)))
	# Window.
	draw_circle(Vector2(w / 2.0, h * 0.36), w * 0.13, _ACCENT)
	draw_circle(Vector2(w / 2.0, h * 0.36), w * 0.1, _WINDOW)


func _draw_art(rocket: Texture2D) -> void:
	var center: Vector2 = size / 2.0
	var box: float = size.y / _ROCKET_PART
	var nose: Vector2 = Vector2(size.x / 2.0, 0)
	if _beam_on:
		var to: Vector2 = _beam_target - position
		var beam: Texture2D = Art.space_art("E-12_catch_beam")
		if beam != null:
			# The beam picture points up: turn it from the nose towards the star.
			var length: float = nose.distance_to(to)
			draw_set_transform(nose, (to - nose).angle() + PI / 2.0)
			draw_texture_rect(beam, Rect2(Vector2(-_BEAM_WIDTH / 2.0, -length), Vector2(_BEAM_WIDTH, length)), false)
			draw_set_transform(Vector2.ZERO)
		else:
			draw_line(nose, to, _BEAM, 14.0)
		Art.draw_fit(self, Art.space_art("E-07_caught_sparkle"), to, 90.0)
	Art.draw_fit(self, rocket, center, box)
	if _glowing:
		var pulse: float = 0.5 + 0.5 * sin(_flicker * 0.35)
		Art.draw_fit(self, Art.space_art("E-11_rocket_glowing"), center, box, Color(1, 1, 1, 0.7 + 0.3 * pulse))
