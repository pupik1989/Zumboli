class_name BigKisi
extends Control
## Kisi, big, playing along in Animal Sorting: it stands on the grass, each card comes out of its
## belly pocket, and it reacts to what the child does. While the child thinks it only blinks and
## follows the card with its eyes; the big moves (a jump, a puzzled tilt) come after an answer. A wrong
## try gets a puzzled face, never a sad one. A tap tickles it. Nothing here is scored.
##
## The painted picture (kisi_big_standing.png) has its pupils, eyelids and puzzled mouth drawn over it
## in code; the happy jump shows the painted cheering picture. Where the screen has no room for it
## (see fit()), the game keeps the small AreaBuddy instead.

const _STANDING: String = "res://assets/art/guide/kisi_big_standing.png"
const _CHEERING: String = "res://assets/art/guide/kisi_big_cheering.png"

## Its size: a share of the field's width, and the smallest and biggest worth showing.
const _SHARE: float = 0.88
const MIN_SIDE: float = 300.0
const _MAX_SIDE: float = 620.0
## In the picture (shares of its side): the top of the horns, the feet, and the card in front of the
## pocket (its top edge and its size).
const _TOP: float = 0.1
const _FEET: float = 0.872
const _CARD_TOP: float = 0.49
const _CARD_SIDE: float = 0.37
## The body without the empty edge of the picture: what a tap can tickle.
const _BODY: Rect2 = Rect2(0.13, 0.1, 0.75, 0.77)
## The grass between its feet and the places to sort into: at least, at most, and its part of the free room.
const _MIN_GRASS: float = 20.0
const _MAX_GRASS: float = 110.0
const _GRASS_SHARE: float = 0.5

## The picture's own pixels, for what is drawn over it.
const _ART_SIDE: float = 1024.0
const _FEET_AT: Vector2 = Vector2(512, 893)
const _CHEER_FEET_AT: Vector2 = Vector2(512, 864)
const _CHEER_SCALE: float = 1.15
const _EYES: Array[Vector2] = [Vector2(389, 319), Vector2(637, 319)]
const _EYE_REACH: Vector2 = Vector2(17, 20)
const _SKIN: Color = Color("#a776d8")
const _LID: Color = Color("#a072d2")
const _LINE: Color = Color("#3a1d5e")
const _PUPIL: Color = Color("#1d1028")

const _EYE_SPEED: float = 9.0
const _BLINK_SECONDS: float = 0.13
const _BLINK_EVERY: Vector2 = Vector2(2.8, 5.0)
## Jump height as a part of its side.
const _JUMP: float = 0.1
const _CHEER_SECONDS: float = 1.1
const _PUZZLED_SECONDS: float = 1.2
const _LEAN_SECONDS: float = 1.5
const _LEAN: float = 0.11

enum Mood { CALM, HAPPY, PUZZLED }

var mood: Mood = Mood.CALM
## What its eyes follow (the card on screen); it looks ahead when that is gone.
var watching: Control = null
## Where the pupils are: -1..1 each way.
var gaze: Vector2 = Vector2.ZERO

var _standing: Texture2D = Art.texture(_STANDING)
var _cheering: Texture2D = Art.texture(_CHEERING)
var _bounce: Bounce = Bounce.new()
var _mood_left: float = 0.0
## A place it looks at for a moment instead of the card (global), e.g. the hint.
var _glance: Vector2 = Vector2.ZERO
var _glance_left: float = 0.0
var _tilt: float = 0.0
var _tilt_tween: Tween = null
var _blink_in: float = 2.0
var _blink_left: float = 0.0


func _init() -> void:
	name = "BigKisi"
	layout_direction = Control.LAYOUT_DIRECTION_LTR
	mouse_filter = Control.MOUSE_FILTER_STOP
	hide()


## Where it stands in a field of `area` above `floor_y` (the top of the places to sort into): a square
## as big as fits, its feet on the grass just above them. Zero-sized when there is no room.
static func fit(area: Vector2, floor_y: float) -> Rect2:
	var side: float = minf(minf(area.x * _SHARE, _MAX_SIDE), (floor_y - _MIN_GRASS) / (_FEET - _TOP))
	if side < MIN_SIDE:
		return Rect2()
	var spare: float = floor_y - side * (_FEET - _TOP)
	var feet_y: float = floor_y - clampf(spare * _GRASS_SHARE, _MIN_GRASS, _MAX_GRASS)
	return Rect2((area.x - side) / 2.0, feet_y - side * _FEET, side, side)


## Where the card rests for a Kisi standing at `rect`: a square in front of the pocket, under the mouth.
static func card_rect(rect: Rect2) -> Rect2:
	var side: float = rect.size.x * _CARD_SIDE
	return Rect2(rect.get_center().x - side / 2.0, rect.position.y + rect.size.y * _CARD_TOP, side, side)


## False without its picture (the game then keeps the small buddy).
static func has_art() -> bool:
	return Art.texture(_STANDING) != null


func stand_at(rect: Rect2) -> void:
	size = rect.size
	position = rect.position
	show()
	queue_redraw()


## A right answer: arms up and a jump.
func cheer() -> void:
	_set_mood(Mood.HAPPY, _CHEER_SECONDS)
	_glance_left = 0.0
	_bounce.launch()


## A wrong try: a puzzled face and a slow tilt, looking at `at` (global), the place that was chosen.
func wonder(at: Vector2) -> void:
	_set_mood(Mood.PUZZLED, _PUZZLED_SECONDS)
	_look(at, _PUZZLED_SECONDS)
	_lean(-_LEAN, _PUZZLED_SECONDS)


## The hint: looks at `at` (global), the right place, and leans toward it.
func show_place(at: Vector2) -> void:
	_set_mood(Mood.CALM, 0.0)
	_look(at, _LEAN_SECONDS)
	_lean(signf(at.x - get_global_rect().get_center().x) * _LEAN, _LEAN_SECONDS)


## Back to standing and watching (a new card is out).
func calm() -> void:
	_set_mood(Mood.CALM, 0.0)
	_glance_left = 0.0


## A tap: a wobble and a blink.
func tickle() -> void:
	if mood != Mood.CALM or not _bounce.is_resting():
		return
	_blink_left = _BLINK_SECONDS * 2.0
	if _tilt_tween != null:
		_tilt_tween.kill()
	_tilt_tween = create_tween()
	for angle: float in [0.06, -0.06, 0.04, 0.0]:
		_tilt_tween.tween_property(self, "_tilt", angle, 0.1).set_trans(Tween.TRANS_SINE)


func _set_mood(next: Mood, seconds: float) -> void:
	mood = next
	_mood_left = seconds
	queue_redraw()


func _look(at: Vector2, seconds: float) -> void:
	_glance = at
	_glance_left = seconds


func _lean(angle: float, seconds: float) -> void:
	if _tilt_tween != null:
		_tilt_tween.kill()
	_tilt_tween = create_tween()
	_tilt_tween.tween_property(self, "_tilt", angle, 0.25).set_trans(Tween.TRANS_SINE)
	_tilt_tween.tween_interval(maxf(0.0, seconds - 0.6))
	_tilt_tween.tween_property(self, "_tilt", 0.0, 0.35).set_trans(Tween.TRANS_SINE)


func _has_point(point: Vector2) -> bool:
	return Rect2(_BODY.position * size, _BODY.size * size).has_point(point)


func _gui_input(event: InputEvent) -> void:
	var button: InputEventMouseButton = event as InputEventMouseButton
	if button != null and button.pressed and button.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		tickle()


## Redrawn only when something about it changed: most of the time it stands still.
func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	var before: Array = [gaze, _tilt, _blink_left > 0.0, mood]
	var moving: bool = not _bounce.is_resting()
	_bounce.step(delta)
	_glance_left = maxf(0.0, _glance_left - delta)
	if mood != Mood.CALM:
		_mood_left -= delta
		if _mood_left <= 0.0:
			_set_mood(Mood.CALM, 0.0)
	_blink_left = maxf(0.0, _blink_left - delta)
	_blink_in -= delta
	if _blink_in <= 0.0:
		_blink_in = randf_range(_BLINK_EVERY.x, _BLINK_EVERY.y)
		_blink_left = _BLINK_SECONDS
	gaze = gaze.move_toward(_gaze_target(), _EYE_SPEED * delta)
	if moving or before != [gaze, _tilt, _blink_left > 0.0, mood] or _tilt_running():
		queue_redraw()


func _tilt_running() -> bool:
	return _tilt_tween != null and _tilt_tween.is_running()


func _gaze_target() -> Vector2:
	var at: Vector2 = Vector2.INF
	if _glance_left > 0.0:
		at = _glance
	elif is_instance_valid(watching) and watching.is_inside_tree():
		at = watching.get_global_rect().get_center()
	if at == Vector2.INF or size.x <= 0.0:
		return Vector2.ZERO
	var eyes: Vector2 = get_global_rect().position + size * Vector2(0.5, _EYES[0].y / _ART_SIDE)
	return ((at - eyes) / (size.x * 0.25)).limit_length(1.0)


func _draw() -> void:
	if _standing == null:
		return
	var k: float = size.x / _ART_SIDE
	# The shadow stays on the grass while it jumps, a little smaller.
	draw_set_transform(_FEET_AT * k, 0.0, Vector2(1.0, 0.1))
	draw_circle(Vector2.ZERO, size.x * 0.32 * (1.0 - 0.2 * _bounce.height), Color(0.1, 0.15, 0.05, 0.16))
	var pose: Transform2D = Transform2D(_tilt, _bounce.scale() * k, 0.0,
		_FEET_AT * k - Vector2(0.0, _bounce.height * _JUMP * size.y)).translated_local(-_FEET_AT)
	if mood == Mood.HAPPY and _cheering != null:
		draw_set_transform_matrix(pose.translated_local(_FEET_AT).scaled_local(Vector2.ONE * _CHEER_SCALE).translated_local(-_CHEER_FEET_AT))
		draw_texture_rect(_cheering, Rect2(Vector2.ZERO, Vector2.ONE * _ART_SIDE), false)
	else:
		draw_set_transform_matrix(pose)
		draw_texture_rect(_standing, Rect2(Vector2.ZERO, Vector2.ONE * _ART_SIDE), false)
		_draw_face(pose)
	draw_set_transform_matrix(Transform2D.IDENTITY)


func _draw_face(pose: Transform2D) -> void:
	for eye: Vector2 in _EYES:
		_draw_oval(pose, eye, Vector2(57, 61), Color.WHITE)
		if _blink_left > 0.0:
			_draw_oval(pose, eye, Vector2(65, 69), _LID)
			draw_set_transform_matrix(pose)
			draw_arc(eye + Vector2(0, -12), 48.0, PI * 0.2, PI * 0.8, 16, _LINE, 9.0, true)
			continue
		draw_set_transform_matrix(pose)
		var pupil: Vector2 = eye + gaze * _EYE_REACH
		draw_circle(pupil, 40.0, _PUPIL, true, -1.0, true)
		draw_circle(pupil + Vector2(-15, -18), 13.0, Color.WHITE, true, -1.0, true)
		draw_circle(pupil + Vector2(16, 19), 7.0, Color.WHITE, true, -1.0, true)
	if mood == Mood.PUZZLED:
		_draw_oval(pose, Vector2(512, 440), Vector2(106, 58), _SKIN)
		draw_set_transform_matrix(pose)
		var mouth: PackedVector2Array = PackedVector2Array()
		for i: int in 25:
			mouth.append(Vector2(464.0 + 4.0 * i, 446.0 - 13.0 * sin(TAU * i / 24.0)))
		draw_polyline(mouth, _LINE, 13.0, true)


func _draw_oval(pose: Transform2D, center: Vector2, radii: Vector2, color: Color) -> void:
	draw_set_transform_matrix(pose.translated_local(center).scaled_local(Vector2(1.0, radii.y / radii.x)))
	draw_circle(Vector2.ZERO, radii.x, color, true, -1.0, true)
