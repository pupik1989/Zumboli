class_name SortBasket
extends Control
## Where one category's cards go: a spot on the ground (the calm storybook look). A cream circle with
## a ring in the game's area colour, the category's sign picture inside, and a soft oval shadow
## under it. Drawn in code, no basket pictures. A card that is sorted here flies to the middle and
## shrinks into it (SortItemView.fly_to); the spot gives a small squash (accept()).
## Tapping the spot sends the current card there (an easier alternative to dragging).
## (Still called SortBasket: it took the baskets' place in the game and its tests.)

signal pressed(basket: SortBasket)

## Ring thickness and the sign picture's square, as parts of the circle's width.
const _RING: float = 0.05
const _SIGN: float = 0.62
## The shadow: its size (parts of the width), gap below the circle, and darkness.
const _SHADOW_W: float = 0.85
const _SHADOW_H: float = 0.1
const _SHADOW_ALPHA: float = 0.14
## The control's height as a part of its width: the circle, then room for the shadow.
const _HEIGHT: float = 1.12

var category: SortCategory
## Position of this spot's category in the current set (matches SortItemView.category_index).
var index: int = 0
## The game's area colour, for the ring.
var ring_color: Color = AppTheme.INK
## The hint glow around the spot (0 = none), faded in and out by wiggle().
var glow: float = 0.0:
	set(value):
		glow = value
		queue_redraw()


func _init() -> void:
	# Placed by `position`, often before it is in the tree; a right-to-left (Hebrew) layout would
	# mirror that against a parent with no width yet, off the screen. The games are left to right.
	layout_direction = Control.LAYOUT_DIRECTION_LTR
	mouse_filter = Control.MOUSE_FILTER_STOP


func setup(sort_category: SortCategory, basket_index: int, width: float, color: Color = AppTheme.INK) -> void:
	category = sort_category
	index = basket_index
	ring_color = color
	custom_minimum_size = Vector2(width, width * _HEIGHT)
	size = custom_minimum_size
	pivot_offset = spot_rect().get_center()
	queue_redraw()


## The circle (local).
func spot_rect() -> Rect2:
	return Rect2(0, 0, size.x, size.x)


## Where a card should land: the middle of the circle (global).
func drop_point() -> Vector2:
	return get_global_rect().position + spot_rect().get_center()


## "This one!": a happy hop while the spot is named.
func highlight() -> void:
	var tween: Tween = create_tween()
	tween.tween_property(self, "scale", Vector2(1.12, 1.12), 0.15)
	tween.tween_property(self, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## A gentle hint, "maybe here?": a soft glow pulses around the spot.
func wiggle() -> void:
	var tween: Tween = create_tween()
	tween.tween_property(self, "glow", 1.0, 0.2)
	tween.tween_property(self, "glow", 0.6, 0.3)
	tween.tween_property(self, "glow", 1.0, 0.3)
	tween.tween_property(self, "glow", 0.0, 0.4)


## A card landed: a small happy squash.
func accept() -> void:
	var tween: Tween = create_tween()
	tween.tween_property(self, "scale", Vector2(1.08, 0.92), 0.1)
	tween.tween_property(self, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _gui_input(event: InputEvent) -> void:
	var mouse_event: InputEventMouseButton = event as InputEventMouseButton
	if mouse_event != null and mouse_event.pressed and mouse_event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		pressed.emit(self)


func _draw() -> void:
	var w: float = size.x
	var circle: Rect2 = spot_rect()
	var center: Vector2 = circle.get_center()
	var r: float = w / 2.0
	# The shadow on the ground, just under the circle.
	var shadow_center: Vector2 = Vector2(center.x, w + (size.y - w) * 0.5)
	_draw_oval(shadow_center, Vector2(w * _SHADOW_W, w * _SHADOW_H) / 2.0, Color(0, 0, 0, _SHADOW_ALPHA))
	if glow > 0.0:
		var halo: Color = AppTheme.GLOW
		for k: int in 3:
			halo.a = glow * (0.5 - 0.15 * k)
			draw_circle(center, r + w * (0.04 + 0.04 * k), halo, false, w * 0.05, true)
	var ring: float = w * _RING
	draw_circle(center, r - ring / 2.0, AppTheme.CREAM, true, -1.0, true)
	draw_circle(center, r - ring / 2.0, ring_color, false, ring, true)
	if category != null:
		var inner: float = w * _SIGN
		SortItemView.draw_item(self, category.sign, Rect2(center - Vector2(inner, inner) / 2.0, Vector2(inner, inner)))


func _draw_oval(center: Vector2, radii: Vector2, color: Color) -> void:
	var points: PackedVector2Array = PackedVector2Array()
	for i: int in 32:
		var a: float = TAU * float(i) / 32.0
		points.append(center + Vector2(cos(a) * radii.x, sin(a) * radii.y))
	draw_colored_polygon(points, color)
