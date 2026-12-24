class_name HoldButton
extends Control
## The parent gate: a small button that only opens after being held down for `hold_seconds`.
## A ring fills while it's held (this is a parent control, not a child timer); letting go early
## resets it. Children rarely hold an unlabelled-looking button that long by accident.
## The finger hides the button, so a bigger ring fills next to it too (HoldBubble).
## The parent-and-child badge (C-30) sits inside the ring when the picture is there.
## Calm storybook look: a flat cream pill with a thin soft ink edge and ink words.

signal held

@export var hold_seconds: float = 3.0
@export var text: String = "Parents"

const SKIN_COLOR: Color = AppTheme.CREAM
const TEXT_COLOR: Color = AppTheme.INK
const FILL_COLOR: Color = AppTheme.GOLD

var _holding: bool = false
var _progress: float = 0.0
var _bubble: HoldBubble


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(190, 72)
	_bubble = HoldBubble.new()
	add_child(_bubble)


func progress() -> float:
	return _progress


## The parent-and-child picture, or null.
static func badge() -> Texture2D:
	return Art.texture("res://assets/art/menu/C-30_parent_gate.png")


func _gui_input(event: InputEvent) -> void:
	var button: InputEventMouseButton = event as InputEventMouseButton
	if button != null and button.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		if button.pressed:
			_holding = true
			_bubble.show_by(get_global_rect(), get_viewport_rect().size)
		else:
			_let_go()


func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_EXIT and _holding:
		_let_go()


func _let_go() -> void:
	_holding = false
	_progress = 0.0
	_bubble.hide()
	queue_redraw()


func _process(delta: float) -> void:
	if not _holding:
		return
	_progress = minf(1.0, _progress + delta / hold_seconds)
	_bubble.progress = _progress
	queue_redraw()
	if _progress >= 1.0:
		_let_go()
		held.emit()


func _draw() -> void:
	var rect: Rect2 = Rect2(Vector2.ZERO, size)
	# A flat cream pill with a thin, soft ink edge.
	var pill: StyleBoxFlat = StyleBoxFlat.new()
	pill.bg_color = SKIN_COLOR
	pill.set_corner_radius_all(int(size.y / 2.0))
	pill.set_border_width_all(2)
	pill.border_color = Color(TEXT_COLOR, 0.18)
	pill.anti_aliasing = true
	draw_style_box(pill, rect)
	# In a right-to-left layout the ring sits on the right and the word before it.
	var rtl: bool = is_layout_rtl()
	var ring_center: Vector2 = Vector2(size.x - size.y / 2.0 if rtl else size.y / 2.0, size.y / 2.0)
	var ring_r: float = size.y * 0.28
	var picture: Texture2D = badge()
	if picture != null:
		# The parent-and-child badge sits inside the ring.
		ring_r = size.y * 0.4
		Art.draw_fit(self, picture, ring_center, ring_r * 2.0 * 0.95)
	draw_arc(ring_center, ring_r, 0.0, TAU, 32, Color(TEXT_COLOR, 0.25), 4.0)
	if _progress > 0.0:
		draw_arc(ring_center, ring_r, -PI / 2.0, -PI / 2.0 + TAU * _progress, 32, FILL_COLOR, 6.0)
	var font: Font = get_theme_default_font()
	var font_size: int = roundi(26 * AppFont.text_scale)
	var baseline: float = (size.y + font.get_ascent(font_size) - font.get_descent(font_size)) / 2.0
	var word: String = Loc.t(text)
	var text_x: float = size.y * 0.95
	if rtl:
		text_x = size.x - size.y * 0.95 - font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	draw_string(font, Vector2(text_x, baseline), word, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color(TEXT_COLOR, 0.8))
