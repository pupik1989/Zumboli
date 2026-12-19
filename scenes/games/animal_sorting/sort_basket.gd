class_name SortBasket
extends Control
## A basket for one category, with the category's sign picture above it. Painted art (G-02 back,
## G-03 front, G-04 sign board, G-06 hint sparkles), or shapes drawn in code without it. The front of
## the basket is a child drawn above the cards, so a card that flies in drops inside the basket.
## Tapping the basket sends the current card there (an easier alternative to dragging).

signal pressed(basket: SortBasket)

const _WICKER: Color = Color(0.78, 0.55, 0.3)
const _WICKER_DARK: Color = Color(0.6, 0.4, 0.2)
const _RIM: Color = Color(0.88, 0.66, 0.38)
const _SIGN_BACK: Color = Color(1, 1, 1, 0.9)
## The basket pictures (back and front share one canvas): the woven part's centre (0..1 of the
## picture) and its width as a part of the picture's width.
const _BASKET_CENTER: Vector2 = Vector2(0.4945, 0.546)
const _BASKET_PART: float = 0.856
## The sign board picture: the middle of its round board and the board's radius (part of the width).
const _BOARD_CENTER: Vector2 = Vector2(0.49, 0.403)
const _BOARD_RADIUS: float = 0.42

var category: SortCategory
## Position of this basket's category in the current set (matches SortItemView.category_index).
var index: int = 0

var _front: Control
## Hint sparkles around the basket (0 = none), faded in and out by wiggle().
var _sparkle: float = 0.0:
	set(value):
		_sparkle = value
		queue_redraw()


func _init() -> void:
	# Placed by `position`, often before it is in the tree; a right-to-left (Hebrew) layout would
	# mirror that against a parent with no width yet, off the screen. The games are left to right.
	layout_direction = Control.LAYOUT_DIRECTION_LTR
	mouse_filter = Control.MOUSE_FILTER_STOP
	_front = Control.new()
	_front.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_front.z_index = 1
	_front.draw.connect(_draw_front)
	add_child(_front)


func setup(sort_category: SortCategory, basket_index: int, width: float) -> void:
	category = sort_category
	index = basket_index
	custom_minimum_size = Vector2(width, width * 1.25)
	size = custom_minimum_size
	pivot_offset = Vector2(size.x / 2.0, size.y)
	_front.size = size
	queue_redraw()
	_front.queue_redraw()


## Where a card should land (global).
func drop_point() -> Vector2:
	return get_global_rect().position + Vector2(size.x / 2.0, size.y * 0.72)


## "This one!": a happy hop while the basket is named.
func highlight() -> void:
	var tween: Tween = create_tween()
	tween.tween_property(self, "scale", Vector2(1.12, 1.12), 0.15)
	tween.tween_property(self, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## A gentle hint: "maybe here?"
func wiggle() -> void:
	if Art.sorting_art("G-06_hint_sparkles") != null:
		var glow: Tween = create_tween()
		glow.tween_property(self, "_sparkle", 1.0, 0.2)
		glow.tween_interval(0.6)
		glow.tween_property(self, "_sparkle", 0.0, 0.4)
	var tween: Tween = create_tween()
	for i: int in 2:
		tween.tween_property(self, "rotation", 0.08, 0.1)
		tween.tween_property(self, "rotation", -0.08, 0.1)
	tween.tween_property(self, "rotation", 0.0, 0.1)


## A card landed: a small squash.
func accept() -> void:
	var tween: Tween = create_tween()
	tween.tween_property(self, "scale", Vector2(1.06, 0.94), 0.1)
	tween.tween_property(self, "scale", Vector2.ONE, 0.15)


func _gui_input(event: InputEvent) -> void:
	var mouse_event: InputEventMouseButton = event as InputEventMouseButton
	if mouse_event != null and mouse_event.pressed and mouse_event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		pressed.emit(self)


func _draw() -> void:
	var w: float = size.x
	var sign_r: float = w * 0.34
	var sign_center: Vector2 = Vector2(w / 2.0, sign_r + 4.0)
	var back: Texture2D = Art.sorting_art("G-02_basket_back")
	if back != null:
		_draw_art(back, sign_center, sign_r)
		return
	draw_circle(sign_center, sign_r, _SIGN_BACK)
	if category != null:
		var inner: float = sign_r * 1.35
		SortItemView.draw_item(self, category.sign, Rect2(sign_center - Vector2(inner, inner) / 2.0, Vector2(inner, inner)))
	# Basket body: a trapezoid with weave lines and a rim.
	var top: float = sign_r * 2.0 + 18.0
	var bottom: float = size.y - 4.0
	var body: PackedVector2Array = PackedVector2Array([
		Vector2(w * 0.04, top), Vector2(w * 0.96, top), Vector2(w * 0.84, bottom), Vector2(w * 0.16, bottom)])
	draw_colored_polygon(body, _WICKER)
	var rows: int = 3
	for i: int in range(1, rows + 1):
		var t: float = float(i) / float(rows + 1)
		var y: float = lerpf(top, bottom, t)
		var inset: float = lerpf(w * 0.04, w * 0.16, t)
		draw_line(Vector2(inset, y), Vector2(w - inset, y), _WICKER_DARK, 3.0)
	draw_rect(Rect2(Vector2(0, top - 10.0), Vector2(w, 16.0)), _RIM)


## Where the woven part of the basket goes: its centre and width.
func _basket_center() -> Vector2:
	var w: float = size.x
	return Vector2(w / 2.0, size.y - 4.0 - w * 0.29)


func _draw_art(back: Texture2D, sign_center: Vector2, sign_r: float) -> void:
	var w: float = size.x
	if _sparkle > 0.0:
		Art.draw_fit(self, Art.sorting_art("G-06_hint_sparkles"), Vector2(w / 2.0, size.y * 0.55), w * 1.5,
			Color(1, 1, 1, _sparkle))
	# The sign stands behind the basket: its post goes down into it.
	var board: Texture2D = Art.sorting_art("G-04_sign_board")
	if board != null:
		Art.draw_anchored(self, board, sign_center, _BOARD_CENTER, sign_r * 1.08 / _BOARD_RADIUS)
	else:
		draw_circle(sign_center, sign_r, _SIGN_BACK)
	if category != null:
		var inner: float = sign_r * 1.3
		SortItemView.draw_item(self, category.sign, Rect2(sign_center - Vector2(inner, inner) / 2.0, Vector2(inner, inner)))
	Art.draw_anchored(self, back, _basket_center(), _BASKET_CENTER, w / _BASKET_PART)


func _draw_front() -> void:
	var front: Texture2D = Art.sorting_art("G-03_basket_front")
	if front == null or Art.sorting_art("G-02_basket_back") == null:
		return
	Art.draw_anchored(_front, front, _basket_center(), _BASKET_CENTER, size.x / _BASKET_PART)
