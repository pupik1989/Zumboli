class_name StopGoLight
extends Control
## A big, friendly light with a face. Green = tap, red = don't tap.
## Sleepy lights start dim with closed eyes and only become a "go" light once the game wakes them.
## Emits `tapped` when touched; the game decides what happens next (cheer, decline, yawn, leave).
## Painted art (assets/art/stopgo/, F-10…F-18), or shapes drawn in code if a picture is missing.

signal tapped(light: StopGoLight)

enum Kind { GO, STOP, SLEEPY }

const GO_COLOR: Color = Color(0.25, 0.82, 0.42)
const STOP_COLOR: Color = Color(0.94, 0.3, 0.3)
const SLEEPY_COLOR: Color = Color(0.3, 0.5, 0.38)
const _FACE: Color = Color(0.12, 0.14, 0.2)
const _POP_TIME: float = 0.25
## The light's round body is this part of its picture's width (the rest is glow and margin).
const _ART_BODY: float = 0.702
## How long the "just woke up" stretch shows before the happy face.
const _WAKING_TIME: float = 0.5
const _SOUND_BODY: Color = Color(0.93, 0.9, 1.0)
const _BELL: String = "1f514"
const _DRUM: String = "1f941"
const _SLEEPING_FACE: String = "1f634"
## Freeze Animals: each animal's painted picture (awake; "<id>s_<name>_asleep" is the sleeping one)
## and its Twemoji fallback.
const ANIMALS: Array[Array] = [["F-30_puppy", "1f436"], ["F-31_kitten", "1f431"], ["F-32_bunny", "1f430"],
	["F-33_bear_cub", "1f43b"], ["F-34_panda_cub", "1f43c"], ["F-35_koala", "1f428"], ["F-36_fox_cub", "1f98a"],
	["F-37_lion_cub", "1f981"], ["F-38_tiger_cub", "1f42f"], ["F-39_monkey", "1f435"], ["F-40_frog", "1f438"],
	["F-41_piglet", "1f437"], ["F-42_calf", "1f42e"], ["F-43_hamster", "1f439"], ["F-44_mouse", "1f42d"]]
## Opposite Day: the "silly day" badge in the light's corner.
const _SILLY_BADGE: String = "F-55_silly_day"

## Frames a second of an animated reaction face (the cheer's bounce).
const _FACE_FPS: float = 12.0
## How long a cheering light stays, laughing, before it floats away.
const _CHEER_HOLD: float = 0.3
var kind: Kind = Kind.GO
## Red is drawn as an octagon (stop-sign shape) instead of a circle.
var shape_cue: bool = true
var asleep: bool = false
## Time.get_ticks_msec() when the light appeared / woke up, for reaction times.
var shown_ms: int = 0
var woke_ms: int = 0

## How it looks: a StopAndGoConfig.Rule (0 = the usual lights).
var look: int = 0
## Which of ANIMALS this light shows (look ANIMALS).
var animal: int = 0

## The picture drawn on the light in the forms (see look_icon), or null.
var _icon: Texture2D
var _badge: Texture2D
var _alive: bool = true
var _time: float = 0.0
## A reaction face (cheering, wobble, yawning, waking) shown instead of the light's usual one.
var _face: String = ""
## The reaction face's animation frames (only the cheer has them; empty: the single picture), and
## how long it has shown.
var _face_frames: Array[Texture2D] = []
var _face_time: float = 0.0


func _init() -> void:
	# Placed by `position`, often before it is in the tree; a right-to-left (Hebrew) layout would
	# mirror that against a parent with no width yet, off the screen. The games are left to right.
	layout_direction = Control.LAYOUT_DIRECTION_LTR
	mouse_filter = Control.MOUSE_FILTER_STOP


func setup(light_kind: Kind, cue: bool, light_size: float, light_look: int = 0, animal_index: int = 0) -> void:
	kind = light_kind
	shape_cue = cue
	look = light_look
	animal = animal_index
	# Pictures are loaded here, never in _draw (a texture first loaded while drawing shows blank).
	_icon = look_icon(look, kind == Kind.GO, shape_cue, animal)
	if look == StopAndGoConfig.Rule.OPPOSITE:
		_badge = Art.stopgo_art(_SILLY_BADGE)
	asleep = light_kind == Kind.SLEEPY
	custom_minimum_size = Vector2(light_size, light_size)
	size = custom_minimum_size
	pivot_offset = size / 2.0
	shown_ms = Time.get_ticks_msec()
	woke_ms = shown_ms
	modulate.a = 0.0
	scale = Vector2(0.6, 0.6)
	var tween: Tween = create_tween().set_parallel()
	tween.tween_property(self, "modulate:a", 1.0, _POP_TIME)
	tween.tween_property(self, "scale", Vector2.ONE, _POP_TIME).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func is_alive() -> bool:
	return _alive


## True while tapping this light is the right thing to do.
func is_go() -> bool:
	return kind == Kind.GO or (kind == Kind.SLEEPY and not asleep)


## The sleepy light opens its eyes and turns bright green: now it may be tapped.
func wake() -> void:
	if not asleep:
		return
	asleep = false
	woke_ms = Time.get_ticks_msec()
	_set_face("F-17_waking")
	var tween: Tween = create_tween()
	tween.tween_property(self, "scale", Vector2(1.15, 1.15), 0.12)
	tween.tween_property(self, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_interval(maxf(0.0, _WAKING_TIME - 0.3))
	tween.tween_callback(_set_face.bind(""))


## Well done! A happy bounce, a moment to laugh (its cheer frames play), then it floats up and
## fades: about 0.9 s in all, gone before the next light (the gap is at least 0.9 s).
func cheer() -> void:
	_finish()
	_set_face("F-11_green_cheering")
	var tween: Tween = create_tween()
	tween.tween_property(self, "scale", Vector2(1.2, 1.2), 0.12)
	tween.tween_property(self, "scale", Vector2(0.95, 0.95), 0.1)
	tween.tween_interval(_CHEER_HOLD)
	tween.set_parallel()
	tween.tween_property(self, "position:y", position.y - 60.0, 0.35)
	tween.tween_property(self, "modulate:a", 0.0, 0.35)
	tween.chain().tween_callback(queue_free)


## Not this one: a little wobble, then it fades. No punishment.
func decline() -> void:
	_finish()
	if kind == Kind.STOP:
		_set_face("F-14_red_wobble")
	var tween: Tween = create_tween()
	tween.tween_property(self, "rotation", 0.25, 0.08)
	tween.tween_property(self, "rotation", -0.25, 0.12)
	tween.tween_property(self, "rotation", 0.0, 0.08)
	tween.tween_property(self, "modulate:a", 0.0, 0.4)
	tween.tween_callback(queue_free)


## Woken too early: it gives a sleepy yawn (shrinks a little) and drifts off.
func yawn() -> void:
	_finish()
	_set_face("F-18_yawning")
	var tween: Tween = create_tween()
	tween.tween_property(self, "scale", Vector2(1.06, 0.92), 0.25)
	tween.set_parallel()
	tween.tween_property(self, "scale", Vector2(0.7, 0.7), 0.5)
	tween.tween_property(self, "modulate:a", 0.0, 0.5)
	tween.chain().tween_callback(queue_free)


## Its time is up (nobody tapped): it fades away quietly. A missed green light (`missed`) first gives a
## little bounce ("this one wanted a tap!"), so the child sees what was missed. The whole thing takes
## 0.65 s, which fits the shortest gap before the next light.
func leave(missed: bool = false) -> void:
	_finish()
	var tween: Tween = create_tween()
	if missed:
		tween.tween_property(self, "scale", Vector2(1.18, 1.18), 0.15).set_trans(Tween.TRANS_SINE)
		tween.tween_property(self, "scale", Vector2.ONE, 0.15).set_trans(Tween.TRANS_SINE)
		tween.tween_property(self, "modulate:a", 0.0, 0.35)
	else:
		tween.tween_property(self, "modulate:a", 0.0, 0.4)
	tween.tween_callback(queue_free)


## Removes the light at once without a fuss (used when the demo interrupts play).
func vanish() -> void:
	_finish()
	var tween: Tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.2)
	tween.tween_callback(queue_free)


func _finish() -> void:
	_alive = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	if not _face_frames.is_empty():
		_face_time += delta
		queue_redraw()
	if asleep and _alive:
		# Slow "breathing" while asleep. Calm and irregular-looking, never a countdown.
		_time += delta
		queue_redraw()


func _gui_input(event: InputEvent) -> void:
	var mouse_event: InputEventMouseButton = event as InputEventMouseButton
	if _alive and mouse_event != null and mouse_event.pressed and mouse_event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		tapped.emit(self)


func _draw() -> void:
	var center: Vector2 = size / 2.0
	var radius: float = minf(size.x, size.y) * 0.42
	if asleep:
		radius *= 1.0 + 0.03 * sin(_time * 2.2)
	var color: Color = GO_COLOR
	if kind == Kind.STOP:
		color = STOP_COLOR
	elif asleep:
		color = SLEEPY_COLOR
	if look != StopAndGoConfig.Rule.LIGHTS:
		_draw_look(center, radius)
		return
	var face: Texture2D = Art.stopgo_art(_face) if not _face.is_empty() else null
	if face != null:
		face = Art.frame_of(_face_frames, int(_face_time * _FACE_FPS), face)
		Art.draw_fit(self, face, center, radius * 2.0 / _ART_BODY)
	else:
		draw_light(self, center, radius, color, kind == Kind.STOP and shape_cue, not asleep, kind == Kind.STOP)
	if asleep:
		_draw_zzz(center + Vector2(radius * 0.7, -radius * 0.85), radius)


## The forms' looks: swapped colours, a bell or drum, an animal.
func _draw_look(center: Vector2, radius: float) -> void:
	match look:
		StopAndGoConfig.Rule.OPPOSITE:
			draw_light(self, center, radius, STOP_COLOR if kind == Kind.GO else GO_COLOR, false, true, false)
			if _badge != null:
				Art.draw_fit(self, _badge, center + Vector2(radius * 0.85, -radius * 0.85), radius * 0.75)
		StopAndGoConfig.Rule.SOUNDS:
			draw_sound(self, center, radius, _icon)
		StopAndGoConfig.Rule.ANIMALS:
			draw_animal(self, center, radius, _icon, kind == Kind.STOP, kind == Kind.STOP and not shape_cue)
			if kind == Kind.STOP and not shape_cue:
				_draw_zzz(center + Vector2(radius * 0.7, -radius * 0.85), radius)


## The picture on a form's light: a bell or drum (Sound Stop, with the picture cue), the animal awake
## or asleep (Freeze Animals; asleep with the picture cue). Null for the plain lights.
static func look_icon(light_look: int, go: bool, cue: bool, animal_index: int) -> Texture2D:
	match light_look:
		StopAndGoConfig.Rule.SOUNDS:
			if not cue:
				return null
			var instrument: Texture2D = Art.stopgo_art("F-50_bell" if go else "F-51_drum")
			return instrument if instrument != null else AvatarView.texture_for(_BELL if go else _DRUM)
		StopAndGoConfig.Rule.ANIMALS:
			return animal_texture(animal_index, not go and cue)
	return null


## Freeze Animals: animal `index` (of ANIMALS) awake or asleep; Twemoji without the painting.
static func animal_texture(index: int, sleeping: bool) -> Texture2D:
	var entry: Array = ANIMALS[posmod(index, ANIMALS.size())]
	var id: String = str(entry[0])
	if sleeping:
		id = id.substr(0, 4) + "s" + id.substr(4) + "_asleep"
	var art: Texture2D = Art.stopgo_art(id)
	if art != null:
		return art
	return AvatarView.texture_for(_SLEEPING_FACE if sleeping else str(entry[1]))


## A soft round "speaker" light with a bell or drum `icon` on it, or sound waves without one.
static func draw_sound(canvas: CanvasItem, center: Vector2, radius: float, icon: Texture2D) -> void:
	canvas.draw_circle(center, radius * 1.12, Color(_SOUND_BODY, 0.25))
	canvas.draw_circle(center, radius, _SOUND_BODY)
	if icon == null:
		for i: int in 3:
			canvas.draw_arc(center, radius * (0.25 + 0.2 * float(i)), -0.6, 0.6, 12, Color(0.55, 0.5, 0.8, 0.8), maxf(2.0, radius * 0.06), true)
		return
	Art.draw_fit(canvas, icon, center, radius * 1.45)


## An animal (or sleepy face) `icon` on a soft round back; `dim` draws it darker (asleep).
static func draw_animal(canvas: CanvasItem, center: Vector2, radius: float, icon: Texture2D, sleeping: bool, dim: bool) -> void:
	canvas.draw_circle(center, radius * 1.05, Color(1, 1, 1, 0.85 if not sleeping else 0.45))
	var tint: Color = Color(0.55, 0.6, 0.75) if dim else Color.WHITE
	if icon != null:
		Art.draw_fit(canvas, icon, center, radius * 1.85, tint)


func _set_face(id: String) -> void:
	_face = id
	_face_time = 0.0
	_face_frames = Art.frames(Art.STOPGO_DIR + id) if not id.is_empty() else [] as Array[Texture2D]
	queue_redraw()


## The picture for a light: red (octagon or round), sleepy, or the happy green one.
static func art_id(color: Color, octagon: bool, eyes_open: bool) -> String:
	if octagon:
		return "F-13_red_octagon"
	if color == STOP_COLOR:
		return "F-12_red_circle"
	if not eyes_open:
		return "F-15_sleepy"
	return "F-10_green_happy"


## Draws one light with a face on `canvas` (call only from that canvas's _draw).
## Shared with the rule pictures so the hints look exactly like the game.
static func draw_light(canvas: CanvasItem, center: Vector2, radius: float, color: Color, octagon: bool, eyes_open: bool, flat_mouth: bool) -> void:
	var art: Texture2D = Art.stopgo_art(art_id(color, octagon, eyes_open))
	if art != null:
		Art.draw_fit(canvas, art, center, radius * 2.0 / _ART_BODY)
		return
	canvas.draw_circle(center, radius * 1.12, Color(color, 0.2))
	if octagon:
		canvas.draw_colored_polygon(octagon_points(center, radius * 1.04), color)
	else:
		canvas.draw_circle(center, radius, color)
	canvas.draw_circle(center + Vector2(-radius * 0.35, -radius * 0.4), radius * 0.13, Color(1, 1, 1, 0.45))
	var line: float = maxf(2.0, radius * 0.07)
	var eye_y: float = -radius * 0.12
	for side: float in [-1.0, 1.0]:
		var eye: Vector2 = center + Vector2(side * radius * 0.32, eye_y)
		if eyes_open:
			canvas.draw_circle(eye, radius * 0.1, _FACE)
		else:
			canvas.draw_arc(eye, radius * 0.12, 0.15, PI - 0.15, 10, _FACE, line)
	if flat_mouth:
		canvas.draw_line(center + Vector2(-radius * 0.2, radius * 0.35), center + Vector2(radius * 0.2, radius * 0.35), _FACE, line)
	elif eyes_open:
		canvas.draw_arc(center + Vector2(0, radius * 0.18), radius * 0.3, 0.35, PI - 0.35, 14, _FACE, line)
	else:
		canvas.draw_circle(center + Vector2(0, radius * 0.38), radius * 0.08, _FACE)


static func octagon_points(center: Vector2, radius: float) -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	for i: int in 8:
		var angle: float = PI / 8.0 + TAU * float(i) / 8.0
		points.append(center + Vector2(cos(angle), sin(angle)) * radius)
	return points


## Three little "z"s floating up beside a sleeping light, drawn as lines (no font needed).
func _draw_zzz(at: Vector2, radius: float) -> void:
	var drift: float = sin(_time * 1.5) * 4.0
	var zzz: Texture2D = Art.stopgo_art("F-16_zzz")
	if zzz != null:
		Art.draw_fit(self, zzz, at + Vector2(radius * 0.3, -radius * 0.25 + drift), radius * 1.2)
		return
	for i: int in 3:
		var s: float = radius * (0.1 + 0.04 * float(i))
		var p: Vector2 = at + Vector2(float(i) * radius * 0.34, -float(i) * radius * 0.4 + drift)
		var points: PackedVector2Array = PackedVector2Array([
			p + Vector2(-s, -s), p + Vector2(s, -s), p + Vector2(-s, s), p + Vector2(s, s)])
		draw_polyline(points, Color(1, 1, 1, 0.8), maxf(2.0, radius * 0.04))
