class_name DemoPointer
extends Control
## A friendly finger that shows the child where to tap during the demo: the painted hand (I-01
## pointing, I-02 tapping, I-03 "not this one"), or a hand drawn in code without the pictures.

const _TIP: Vector2 = Vector2(23, 4)
const _MOVE_TIME: float = 0.35
const _PRESS_TIME: float = 0.12
const _SKIN: Color = Color(1.0, 0.86, 0.72)
const _OUTLINE: Color = Color(0.35, 0.22, 0.15)
enum Pose { POINT, TAP, NO }
## Per pose: its picture and where its fingertip is (share of the picture's size).
const _POSES: Dictionary[int, Array] = {
	Pose.POINT: ["I-01_finger_point", Vector2(0.16, 0.14)],
	Pose.TAP: ["I-02_finger_tap", Vector2(0.18, 0.22)],
	Pose.NO: ["I-03_finger_no", Vector2(0.3, 0.12)],
}
## The painted hand's size on screen.
const _ART_SIZE: float = 150.0

var _pose: Pose = Pose.POINT


func _init() -> void:
	# Placed by `position`, often before it is in the tree; a right-to-left (Hebrew) layout would
	# mirror that against a parent with no width yet, off the screen. The games are left to right.
	layout_direction = Control.LAYOUT_DIRECTION_LTR
	custom_minimum_size = Vector2(90, 120)
	size = custom_minimum_size
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 10
	hide()


## Glides the fingertip to `target` (in the parent's coordinates), then does a small "press".
func tap_at(target: Vector2) -> void:
	var tween: Tween = _glide_to(target)
	tween.tween_callback(_set_pose.bind(Pose.TAP))
	tween.tween_property(self, "scale", Vector2(0.85, 0.85), _PRESS_TIME)
	tween.tween_property(self, "scale", Vector2.ONE, _PRESS_TIME)
	tween.tween_callback(_set_pose.bind(Pose.POINT))
	await tween.finished


## Glides the fingertip next to `target` without pressing.
func point_at(target: Vector2, seconds: float = _MOVE_TIME) -> void:
	await _glide_to(target, seconds).finished


## Glides the fingertip to `target` carrying `carried` along with it (a drag), keeping their offset.
func drag_to(target: Vector2, carried: Control) -> void:
	var tween: Tween = _glide_to(target)
	var shift: Vector2 = (target - _TIP) - position
	tween.parallel().tween_property(carried, "global_position", carried.global_position + shift, _MOVE_TIME) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await tween.finished


## A small side-to-side "no" wiggle.
func shake() -> void:
	var start: Vector2 = position
	_set_pose(Pose.NO)
	var tween: Tween = create_tween()
	for i: int in 2:
		tween.tween_property(self, "position", start + Vector2(-14, 0), 0.08)
		tween.tween_property(self, "position", start + Vector2(14, 0), 0.08)
	tween.tween_property(self, "position", start, 0.08)
	tween.tween_callback(_set_pose.bind(Pose.POINT))
	await tween.finished


func _glide_to(target: Vector2, seconds: float = _MOVE_TIME) -> Tween:
	var goal: Vector2 = target - _TIP
	if not visible:
		position = goal + Vector2(60, 160)
		pivot_offset = _TIP
		show()
	var tween: Tween = create_tween()
	tween.tween_property(self, "position", goal, seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	return tween


func _set_pose(pose: Pose) -> void:
	_pose = pose
	queue_redraw()


func _draw() -> void:
	var pose: Array = _POSES[_pose]
	var art: Texture2D = Art.ui_art(str(pose[0]))
	if art != null:
		# Drawn so that this pose's fingertip is on _TIP (the point that glides to the target).
		var tip: Vector2 = pose[1]
		draw_texture_rect(art, Rect2(_TIP - tip * _ART_SIZE, Vector2(_ART_SIZE, _ART_SIZE)), false)
		return
	# Palm.
	var palm: Rect2 = Rect2(Vector2(10, 52), Vector2(70, 62))
	_draw_rounded(palm, 22, _SKIN, _OUTLINE)
	# Pointing finger; its tip is _TIP.
	var finger: Rect2 = Rect2(Vector2(10, 0), Vector2(26, 70))
	_draw_rounded(finger, 13, _SKIN, _OUTLINE)
	# Folded fingers.
	for i: int in 3:
		var knuckle: Rect2 = Rect2(Vector2(36 + float(i) * 15.0, 48), Vector2(17, 26))
		_draw_rounded(knuckle, 8, _SKIN, _OUTLINE)


func _draw_rounded(rect: Rect2, radius: int, fill: Color, outline: Color) -> void:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = outline
	box.set_border_width_all(3)
	box.set_corner_radius_all(radius)
	draw_style_box(box, rect)
