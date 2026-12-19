class_name SpaceStar
extends Control
## A big, gently drifting star. Blue stars are targets; red (or purple) stars are distractors.
## Yellow stars are conditional: a target only while the rocket glows (decided when the star appears).
## Emits `tapped` when touched and `expired` when its lifetime runs out. The game decides what
## happens next by calling collect() or decline(). Painted art (assets/art/space/), or shapes
## drawn in code if a picture is missing.

signal tapped(star: SpaceStar)
signal expired(star: SpaceStar)

const TARGET_COLOR: Color = Color(0.3, 0.62, 1.0)
const DISTRACTOR_COLOR: Color = Color(0.95, 0.3, 0.3)
const SIMILAR_DISTRACTOR_COLOR: Color = Color(0.62, 0.42, 0.98)
const YELLOW_COLOR: Color = Color(1.0, 0.84, 0.2)
const _FADE_TIME: float = 0.25
## Painted stars fill a little less of their picture than the drawn star, so they get a bigger box.
const _ART_BOX: float = 1.1

var is_target: bool = true
var is_yellow: bool = false
## A purple distractor (looks more like a blue target than a red one does).
var is_similar: bool = false
## Time.get_ticks_msec() when the star appeared, for reaction times.
var spawned_ms: int = 0

var _color: Color = TARGET_COLOR
var _lifetime: float = 3.0
var _age: float = 0.0
var _alive: bool = true
var _velocity: Vector2 = Vector2.ZERO
var _spin: float = 0.0
var _texture: Texture2D = null
## Set by collect() / decline(): a sparkle burst or a little grey puff is drawn with the star.
var _caught: bool = false
var _declined: bool = false
## Set by show_missed(): a target nobody tapped glows and pulses before it fades.
var _missed: bool = false


func _init() -> void:
	# Placed by `position`, often before it is in the tree; a right-to-left (Hebrew) layout would
	# mirror that against a parent with no width yet, off the screen. The games are left to right.
	layout_direction = Control.LAYOUT_DIRECTION_LTR
	mouse_filter = Control.MOUSE_FILTER_STOP


func setup(target: bool, similar: bool, lifetime: float, star_size: float, yellow: bool = false) -> void:
	is_target = target
	is_yellow = yellow
	is_similar = similar and not target and not yellow
	if yellow:
		_color = YELLOW_COLOR
	else:
		_color = TARGET_COLOR if target else (SIMILAR_DISTRACTOR_COLOR if similar else DISTRACTOR_COLOR)
	_texture = Art.space_art(art_id(target, similar, yellow))
	_lifetime = lifetime
	custom_minimum_size = Vector2(star_size, star_size)
	size = custom_minimum_size
	pivot_offset = size / 2.0
	_velocity = Vector2(randf_range(-18.0, 18.0), randf_range(8.0, 24.0))
	_spin = randf_range(-0.35, 0.35)
	spawned_ms = Time.get_ticks_msec()
	modulate.a = 0.0
	scale = Vector2(0.6, 0.6)
	var tween: Tween = create_tween().set_parallel()
	tween.tween_property(self, "modulate:a", 1.0, _FADE_TIME)
	tween.tween_property(self, "scale", Vector2.ONE, _FADE_TIME).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func is_alive() -> bool:
	return _alive


## The picture of a kind of star.
static func art_id(target: bool, similar: bool, yellow: bool) -> String:
	if yellow:
		return "E-06_star_yellow"
	if target:
		return "E-03_star_blue"
	return "E-05_star_purple" if similar else "E-04_star_red"


## Caught! Grows, sparkles and fades out.
func collect() -> void:
	_finish()
	_caught = true
	queue_redraw()
	var tween: Tween = create_tween().set_parallel()
	tween.tween_property(self, "scale", Vector2(1.5, 1.5), 0.3)
	tween.tween_property(self, "modulate:a", 0.0, 0.3)
	tween.chain().tween_callback(queue_free)


## Not this one: a little wobble, then it floats away. No punishment.
func decline() -> void:
	_finish()
	_declined = true
	queue_redraw()
	var tween: Tween = create_tween()
	tween.tween_property(self, "rotation", rotation + 0.3, 0.08)
	tween.tween_property(self, "rotation", rotation - 0.3, 0.12)
	tween.tween_property(self, "rotation", rotation, 0.08)
	tween.tween_property(self, "modulate:a", 0.0, 0.4)
	tween.tween_callback(queue_free)


## A target nobody tapped: called by the game from `expired`, before the star fades. Instead of just
## fading, it glows softly and pulses twice ("this one!"), so the child sees what to tap. Not a punishment.
func show_missed() -> void:
	_missed = true
	queue_redraw()


## Removes the star quietly (used when the demo interrupts play).
func vanish() -> void:
	_finish()
	var tween: Tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.2)
	tween.tween_callback(queue_free)


func _finish() -> void:
	_alive = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	position += _velocity * delta
	rotation += _spin * delta
	if not _alive:
		return
	_age += delta
	if _age >= _lifetime:
		_finish()
		expired.emit(self)  # the game may call show_missed() here
		var tween: Tween = create_tween()
		if _missed:
			for i: int in 2:
				tween.tween_property(self, "scale", Vector2(1.25, 1.25), 0.22).set_trans(Tween.TRANS_SINE)
				tween.tween_property(self, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_SINE)
		tween.tween_property(self, "modulate:a", 0.0, 0.5)
		tween.tween_callback(queue_free)


func _gui_input(event: InputEvent) -> void:
	var mouse_event: InputEventMouseButton = event as InputEventMouseButton
	if _alive and mouse_event != null and mouse_event.pressed and mouse_event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		tapped.emit(self)


func _draw() -> void:
	var center: Vector2 = size / 2.0
	var box: float = minf(size.x, size.y)
	if _caught:
		Art.draw_fit(self, Art.space_art("E-07_caught_sparkle"), center, box * 1.2)
	if _missed:
		draw_circle(center, box * 0.6, Color(1, 1, 1, 0.22))
		draw_circle(center, box * 0.48, Color(_color, 0.3))
	if _texture != null:
		Art.draw_fit(self, _texture, center, box * _ART_BOX)
		if _declined:
			Art.draw_fit(self, Art.space_art("E-08_declined_puff"), center + Vector2(0, box * 0.3), box * 0.7,
				Color(0.85, 0.86, 0.92, 0.9))
		return
	var outer: float = box * 0.45
	# Soft glow.
	draw_circle(center, outer * 0.95, Color(_color, 0.18))
	draw_colored_polygon(star_points(center, outer, outer * 0.48), _color)
	# Small highlight so it looks friendly and shiny.
	draw_circle(center + Vector2(-outer * 0.15, -outer * 0.15), outer * 0.12, Color(1, 1, 1, 0.55))


static func star_points(center: Vector2, outer: float, inner: float) -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	for i: int in 10:
		var angle: float = -PI / 2.0 + TAU * float(i) / 10.0
		var radius: float = outer if i % 2 == 0 else inner
		points.append(center + Vector2(cos(angle), sin(angle)) * radius)
	return points
