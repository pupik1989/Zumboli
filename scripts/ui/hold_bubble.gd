class_name HoldBubble
extends Control
## The big progress ring that shows next to a HoldButton while it is held: the finger covers the
## button itself, so its own small ring can't be seen. Never takes touches.

const SIZE: float = 150.0
const _GAP: float = 24.0
const _MARGIN: float = 12.0
const _RING_WIDTH: float = 14.0

var progress: float = 0.0:
	set(value):
		progress = value
		queue_redraw()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Placed on the screen, over everything, whatever container or reading direction the button has.
	top_level = true
	z_index = 100
	layout_direction = Control.LAYOUT_DIRECTION_LTR
	size = Vector2(SIZE, SIZE)
	visible = false


## Shows an empty ring next to `button` (its rectangle on a screen of `screen` size).
func show_by(button: Rect2, screen: Vector2) -> void:
	progress = 0.0
	position = place(button, screen)
	visible = true


## Above the button; near the top of the screen, beside it, towards the middle. Never below: the
## hand is there.
static func place(button: Rect2, screen: Vector2) -> Vector2:
	var at: Vector2 = Vector2(button.get_center().x - SIZE / 2.0, button.position.y - _GAP - SIZE)
	if at.y < _MARGIN:
		at.y = button.get_center().y - SIZE / 2.0
		if button.get_center().x > screen.x / 2.0:
			at.x = button.position.x - _GAP - SIZE
		else:
			at.x = button.end.x + _GAP
	return at.clamp(Vector2.ONE * _MARGIN, (screen - Vector2.ONE * (SIZE + _MARGIN)).max(Vector2.ONE * _MARGIN))


func _draw() -> void:
	var center: Vector2 = size / 2.0
	var ring_r: float = SIZE / 2.0 - _RING_WIDTH
	draw_circle(center, SIZE / 2.0, HoldButton.SKIN_COLOR, true, -1.0, true)
	draw_arc(center, SIZE / 2.0 - 1.0, 0.0, TAU, 64, Color(HoldButton.TEXT_COLOR, 0.18), 2.0, true)
	Art.draw_fit(self, HoldButton.badge(), center, ring_r * 2.0 * 0.8)
	draw_arc(center, ring_r, 0.0, TAU, 64, Color(HoldButton.TEXT_COLOR, 0.15), _RING_WIDTH, true)
	if progress > 0.0:
		draw_arc(center, ring_r, -PI / 2.0, -PI / 2.0 + TAU * progress, 64, HoldButton.FILL_COLOR, _RING_WIDTH, true)
