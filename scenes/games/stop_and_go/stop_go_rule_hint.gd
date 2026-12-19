class_name StopGoRuleHint
extends Control
## Shows the rules as pictures, for children who can't read yet:
## green light ✓, red light (octagon or circle) ✗, and on sleepy levels: sleepy light → awake light ✓.
## In Hebrew the row reads right to left: positions are mirrored (the pictures themselves are not).

const _TICK: Color = Color(0.35, 0.85, 0.45)
const _CROSS: Color = Color(0.75, 0.75, 0.8)
const _ARROW: Color = Color(1, 1, 1, 0.7)
const _LIGHT_RADIUS: float = 30.0

var _shape_cue: bool = true
var _sleepy: bool = false
var _rtl: bool = false
## A StopAndGoConfig.Rule: which pictures the hint shows.
var _look: int = 0
## The form's "tap" and "don't tap" pictures, loaded in set_rules (never in _draw).
var _go_icon: Texture2D
var _stop_icon: Texture2D


func _init() -> void:
	custom_minimum_size = Vector2(0, 100)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func set_rules(shape_cue: bool, sleepy: bool, look: int = 0) -> void:
	_shape_cue = shape_cue
	_sleepy = sleepy
	_look = look
	var animal: int = 0  # the puppy
	# The hint always shows the bell and drum pictures, even on levels without them.
	var cue: bool = shape_cue or look == StopAndGoConfig.Rule.SOUNDS
	_go_icon = StopGoLight.look_icon(look, true, cue, animal)
	_stop_icon = StopGoLight.look_icon(look, false, cue, animal)
	queue_redraw()


func _draw() -> void:
	_rtl = Loc.is_rtl()
	var cy: float = size.y / 2.0
	var slots: Array[float] = [0.3, 0.7]
	if _sleepy:
		slots = [0.17, 0.47, 0.8]
	var go: Vector2 = Vector2(size.x * slots[0], cy)
	var stop: Vector2 = Vector2(size.x * slots[1], cy)
	if _look != StopAndGoConfig.Rule.LIGHTS:
		_draw_look_pair(_at(go - Vector2(30, 0)), _at(stop - Vector2(30, 0)))
		_draw_tick(_at(go + Vector2(38, 0)))
		_draw_cross(_at(stop + Vector2(38, 0)))
		return
	StopGoLight.draw_light(self, _at(go - Vector2(30, 0)), _LIGHT_RADIUS, StopGoLight.GO_COLOR, false, true, false)
	_draw_tick(_at(go + Vector2(38, 0)))
	StopGoLight.draw_light(self, _at(stop - Vector2(30, 0)), _LIGHT_RADIUS, StopGoLight.STOP_COLOR, _shape_cue, true, true)
	_draw_cross(_at(stop + Vector2(38, 0)))
	if _sleepy:
		var sleepy: Vector2 = Vector2(size.x * slots[2], cy)
		StopGoLight.draw_light(self, _at(sleepy - Vector2(78, 0)), _LIGHT_RADIUS * 0.85, StopGoLight.SLEEPY_COLOR, false, false, false)
		_draw_arrow(_at(sleepy - Vector2(38, 0)))
		StopGoLight.draw_light(self, _at(sleepy + Vector2(4, 0)), _LIGHT_RADIUS * 0.85, StopGoLight.GO_COLOR, false, true, false)
		_draw_tick(_at(sleepy + Vector2(62, 0)))


## The "tap" and "don't tap" pictures of a form (the hint always shows the bell and drum pictures).
func _draw_look_pair(go: Vector2, stop: Vector2) -> void:
	match _look:
		StopAndGoConfig.Rule.OPPOSITE:
			StopGoLight.draw_light(self, go, _LIGHT_RADIUS, StopGoLight.STOP_COLOR, false, true, false)
			StopGoLight.draw_light(self, stop, _LIGHT_RADIUS, StopGoLight.GO_COLOR, false, true, false)
		StopAndGoConfig.Rule.SOUNDS:
			StopGoLight.draw_sound(self, go, _LIGHT_RADIUS, _go_icon)
			StopGoLight.draw_sound(self, stop, _LIGHT_RADIUS, _stop_icon)
		StopAndGoConfig.Rule.ANIMALS:
			StopGoLight.draw_animal(self, go, _LIGHT_RADIUS, _go_icon, false, false)
			StopGoLight.draw_animal(self, stop, _LIGHT_RADIUS, _stop_icon, true, not _shape_cue)


## A left-to-right position, mirrored across the hint when the app reads right to left.
func _at(point: Vector2) -> Vector2:
	return Vector2(size.x - point.x, point.y) if _rtl else point


func _draw_tick(at: Vector2) -> void:
	if RuleHint.draw_badge(self, at, true, 44.0):
		return
	draw_circle(at, 22.0, Color(_TICK, 0.25))
	draw_polyline(PackedVector2Array([at + Vector2(-11, 0), at + Vector2(-3, 9), at + Vector2(12, -9)]), _TICK, 6.0)


func _draw_cross(at: Vector2) -> void:
	if RuleHint.draw_badge(self, at, false, 44.0):
		return
	draw_circle(at, 22.0, Color(_CROSS, 0.2))
	draw_line(at + Vector2(-9, -9), at + Vector2(9, 9), _CROSS, 6.0)
	draw_line(at + Vector2(9, -9), at + Vector2(-9, 9), _CROSS, 6.0)


## "then": a small arrow between the sleepy light and the awake one.
## Points left in a right-to-left layout.
func _draw_arrow(at: Vector2) -> void:
	var dir: float = -1.0 if _rtl else 1.0
	draw_line(at + Vector2(-8, 0), at + Vector2(8, 0), _ARROW, 4.0)
	draw_polyline(PackedVector2Array([at + Vector2(2 * dir, -6), at + Vector2(9 * dir, 0), at + Vector2(2 * dir, 6)]), _ARROW, 4.0)
