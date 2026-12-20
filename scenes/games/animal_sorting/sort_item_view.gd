class_name SortItemView
extends Control
## One picture card the child drags onto a spot: a plain cream card (`cream`, the calm storybook look;
## otherwise the painted frame, as Pattern Train still uses) with the item's painted picture (assets/art/sorting/, found by the item's name, see art_for()), else its
## Twemoji texture or a shape drawn in code.
## Emits `dropped` with the card's centre (global) when let go; the game decides what happens next
## (shrink into a spot, or bounce back home). Draws itself, no scene needed.

signal dropped(view: SortItemView, at: Vector2)

## True: a plain cream card (Animal Sorting, the calm storybook look). False: the painted frame
## (G-05), as Pattern Train's answer cards keep until that game's own pass.
var cream: bool = false

const _CARD: Color = Color(1, 1, 1, 0.12)
const _PAD: float = 0.12
## Painted pictures leave a margin around the subject, so they get a slightly bigger box.
const _ART_BOX: float = 1.12
## Sign pictures that are not cards (the other signs reuse the card art).
const _SIGN_ART: Dictionary[String, String] = {
	"tree": "G-17_sign_land", "wave": "G-18_sign_sea", "cloud": "G-19_sign_flying",
	"red": "G-20_sign_red", "blue": "G-21_sign_blue", "yellow": "G-22_sign_yellow", "green": "G-23_sign_green",
	"circle": "G-24_sign_circles", "square": "G-25_sign_squares", "triangle": "G-26_sign_triangles", "star": "G-27_sign_stars",
}
const _SHAPE_NAMES: Dictionary[int, String] = {
	SortItem.Shape.CIRCLE: "circle", SortItem.Shape.SQUARE: "square",
	SortItem.Shape.TRIANGLE: "triangle", SortItem.Shape.STAR: "star",
}

var item: SortItem
## Index of the basket (category) this item belongs in.
var category_index: int = 0
## Time.get_ticks_msec() when the card appeared, for reaction times.
var shown_ms: int = 0
## Where the card rests (in the parent's coordinates); it returns here after a wrong or empty drop.
var home: Vector2 = Vector2.ZERO

var _alive: bool = true
var _dragging: bool = false
var _grab_offset: Vector2 = Vector2.ZERO


func _init() -> void:
	# Placed by `position`, often before it is in the tree; a right-to-left (Hebrew) layout would
	# mirror that against a parent with no width yet, off the screen. The games are left to right.
	layout_direction = Control.LAYOUT_DIRECTION_LTR
	mouse_filter = Control.MOUSE_FILTER_STOP


func setup(sort_item: SortItem, category: int, item_size: float) -> void:
	item = sort_item
	category_index = category
	custom_minimum_size = Vector2(item_size, item_size)
	size = custom_minimum_size
	pivot_offset = size / 2.0
	shown_ms = Time.get_ticks_msec()
	modulate.a = 0.0
	scale = Vector2(0.6, 0.6)
	var tween: Tween = create_tween().set_parallel()
	tween.tween_property(self, "modulate:a", 1.0, 0.25)
	tween.tween_property(self, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func is_alive() -> bool:
	return _alive


func is_dragging() -> bool:
	return _dragging


## Right basket: the card flies into it (target is the basket's centre, global), shrinks and is gone.
func fly_to(target: Vector2) -> void:
	_finish()
	var tween: Tween = create_tween().set_parallel()
	tween.tween_property(self, "global_position", target - size / 2.0, 0.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tween.tween_property(self, "scale", Vector2(0.35, 0.35), 0.3)
	tween.chain().tween_property(self, "modulate:a", 0.0, 0.1)
	tween.chain().tween_callback(queue_free)


## Wrong basket (or dropped in the open): a little wobble on the way back home. No punishment.
func bounce_back(wobble: bool = true) -> void:
	_dragging = false
	scale = Vector2.ONE
	var tween: Tween = create_tween()
	tween.tween_property(self, "position", home, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if wobble:
		tween.tween_property(self, "rotation", 0.2, 0.07)
		tween.tween_property(self, "rotation", -0.2, 0.1)
		tween.tween_property(self, "rotation", 0.0, 0.07)


## Removes the card quietly (used when the demo interrupts play).
func vanish() -> void:
	_finish()
	var tween: Tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.2)
	tween.tween_callback(queue_free)


func _finish() -> void:
	_alive = false
	_dragging = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _gui_input(event: InputEvent) -> void:
	if not _alive:
		return
	var parent: Control = get_parent_control()
	var button: InputEventMouseButton = event as InputEventMouseButton
	if button != null and button.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		if button.pressed:
			_dragging = true
			_grab_offset = parent.get_local_mouse_position() - position
			z_index = 5
			scale = Vector2(1.08, 1.08)
		elif _dragging:
			_dragging = false
			z_index = 0
			scale = Vector2.ONE
			dropped.emit(self, get_global_rect().get_center())
		return
	if _dragging and event is InputEventMouseMotion:
		accept_event()
		position = parent.get_local_mouse_position() - _grab_offset


func _draw() -> void:
	var rect: Rect2 = Rect2(Vector2.ZERO, size)
	var side: float = minf(size.x, size.y)
	if cream:
		# A plain cream card with a soft shadow (the calm storybook look): no frame.
		var card: StyleBoxFlat = StyleBoxFlat.new()
		card.bg_color = AppTheme.CREAM
		card.set_corner_radius_all(int(side * 0.16))
		card.shadow_color = Color(0, 0, 0, 0.12)
		card.shadow_size = int(side * 0.06)
		card.shadow_offset = Vector2(0, 6)
		card.anti_aliasing = true
		draw_style_box(card, rect)
	else:
		var frame: Texture2D = Art.sorting_art("G-05_card_frame")
		if frame != null:
			Art.draw_fit(self, frame, size / 2.0, side * 1.08)
		else:
			draw_circle(size / 2.0, side * 0.5, _CARD)
	draw_item(self, item, rect.grow(-side * _PAD))


## The painted picture for an item: its card ("G-C-tropical-fish"), a colour and shape card
## ("G-K-red-star") or a basket sign, by the item's name. Null when there is none.
static func art_for(sort_item: SortItem) -> Texture2D:
	var item_name: String = sort_item.name.strip_edges().to_lower()
	if _SIGN_ART.has(item_name):
		return Art.sorting_art(_SIGN_ART[item_name])
	if sort_item.shape != SortItem.Shape.NONE and _SHAPE_NAMES.has(sort_item.shape):
		var words: PackedStringArray = item_name.split(" ")
		if words.size() == 2 and words[1] == _SHAPE_NAMES[sort_item.shape]:
			return Art.sorting_art("G-K-%s-%s" % [words[0], words[1]])
		return null
	return Art.sorting_art("G-C-" + item_name.replace(" ", "-"))


## Draws `sort_item` inside `rect` on `canvas` (call only from that canvas's _draw).
## Shared with the baskets so their sign pictures match the cards.
static func draw_item(canvas: CanvasItem, sort_item: SortItem, rect: Rect2) -> void:
	if sort_item == null:
		return
	var art: Texture2D = art_for(sort_item)
	if art != null:
		Art.draw_fit(canvas, art, rect.get_center(), maxf(rect.size.x, rect.size.y) * _ART_BOX)
		return
	if sort_item.texture != null:
		canvas.draw_texture_rect(sort_item.texture, rect, false)
		return
	var center: Vector2 = rect.get_center()
	var r: float = minf(rect.size.x, rect.size.y) * 0.5
	var color: Color = sort_item.color
	match sort_item.shape:
		SortItem.Shape.CIRCLE:
			canvas.draw_circle(center, r * 0.9, color)
		SortItem.Shape.SQUARE:
			canvas.draw_rect(Rect2(center - Vector2(r, r) * 0.8, Vector2(r, r) * 1.6), color)
		SortItem.Shape.TRIANGLE:
			canvas.draw_colored_polygon(PackedVector2Array([
				center + Vector2(0, -r * 0.95), center + Vector2(r * 0.95, r * 0.75), center + Vector2(-r * 0.95, r * 0.75)]), color)
		SortItem.Shape.STAR:
			var points: PackedVector2Array = PackedVector2Array()
			for i: int in 10:
				var angle: float = -PI / 2.0 + TAU * float(i) / 10.0
				var radius: float = r if i % 2 == 0 else r * 0.45
				points.append(center + Vector2(cos(angle), sin(angle)) * radius)
			canvas.draw_colored_polygon(points, color)
		_:
			canvas.draw_circle(center, r * 0.9, color)
