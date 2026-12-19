class_name MemoryTile
extends Control
## A big, colorful tile with a shape. Lights up when shown or tapped. Uses the painted tiles
## (H-01..H-06, normal and lit, in assets/art/memory/) when they are there, else draws its own.

signal tapped(tile: MemoryTile)

const _COLORS: Array[Color] = [
	ShapePainter.COLORS["red"],
	ShapePainter.COLORS["blue"],
	ShapePainter.COLORS["yellow"],
	ShapePainter.COLORS["green"],
	ShapePainter.COLORS["purple"],
	ShapePainter.COLORS["orange"],
	Color(0.25, 0.8, 0.8),
	Color(0.95, 0.45, 0.75),
	Color(0.6, 0.45, 0.3),
]
const _SHAPE_COUNT: int = 6
## Painted tile ids, one per tile index: "<id>_normal" and "<id>_lit" in assets/art/memory/.
const _ART_IDS: Array[String] = [
	"H-01_red_circle", "H-02_blue_square", "H-03_yellow_triangle",
	"H-04_green_diamond", "H-05_purple_star", "H-06_orange_hexagon",
]
## How much of the picture the tile itself fills (the rest is margin and the lit glow).
const _ART_FILL: float = 0.85

var index: int = 0

var _lit: bool = false
var _tween: Tween


func _init() -> void:
	custom_minimum_size = Vector2(190, 190)
	mouse_filter = Control.MOUSE_FILTER_STOP


func _ready() -> void:
	resized.connect(_update_pivot)
	_update_pivot()


func setup(tile_index: int) -> void:
	index = tile_index
	queue_redraw()


## Lights the tile for `duration` seconds with a small pop.
func flash(duration: float) -> void:
	if _tween != null:
		_tween.kill()
	_lit = true
	queue_redraw()
	_tween = create_tween()
	_tween.tween_property(self, "scale", Vector2(1.1, 1.1), 0.08)
	_tween.tween_interval(duration)
	_tween.tween_callback(_unlight)
	_tween.tween_property(self, "scale", Vector2.ONE, 0.08)


func _unlight() -> void:
	_lit = false
	queue_redraw()


func _update_pivot() -> void:
	pivot_offset = size / 2.0


func _gui_input(event: InputEvent) -> void:
	var mouse_event: InputEventMouseButton = event as InputEventMouseButton
	if mouse_event != null and mouse_event.pressed and mouse_event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		tapped.emit(self)


func _draw() -> void:
	if _draw_art():
		return
	var base: Color = _COLORS[index % _COLORS.size()]
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = base if _lit else base.darkened(0.6)
	box.set_corner_radius_all(28)
	if _lit:
		box.set_border_width_all(8)
		box.border_color = Color.WHITE
	draw_style_box(box, Rect2(Vector2.ZERO, size))

	var shape_color: Color = Color.WHITE if _lit else base.lightened(0.15)
	var center: Vector2 = size / 2.0
	var radius: float = minf(size.x, size.y) * 0.3
	match index % _SHAPE_COUNT:
		0:
			draw_circle(center, radius, shape_color)
		1:
			var half: float = radius * 0.85
			draw_rect(Rect2(center - Vector2(half, half), Vector2(half, half) * 2.0), shape_color)
		2:
			draw_colored_polygon(_regular_polygon(center, radius * 1.1, 3), shape_color)
		3:
			draw_colored_polygon(_regular_polygon(center, radius * 1.05, 4), shape_color)
		4:
			draw_colored_polygon(_star(center, radius * 1.15, radius * 0.5), shape_color)
		_:
			draw_colored_polygon(_regular_polygon(center, radius, 6), shape_color)


## Draws the painted tile for the current state; false (nothing drawn) when a picture is missing.
func _draw_art() -> bool:
	if index >= _ART_IDS.size():
		return false
	var normal: Texture2D = Art.memory_art(_ART_IDS[index] + "_normal")
	var lit: Texture2D = Art.memory_art(_ART_IDS[index] + "_lit")
	if normal == null or lit == null:
		return false
	var box: float = minf(size.x, size.y) / _ART_FILL
	Art.draw_fit(self, lit if _lit else normal, size / 2.0, box)
	return true


static func _regular_polygon(center: Vector2, radius: float, sides: int) -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	for i: int in sides:
		var angle: float = -PI / 2.0 + TAU * float(i) / float(sides)
		points.append(center + Vector2(cos(angle), sin(angle)) * radius)
	return points


static func _star(center: Vector2, outer: float, inner: float) -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	for i: int in 10:
		var angle: float = -PI / 2.0 + TAU * float(i) / 10.0
		var r: float = outer if i % 2 == 0 else inner
		points.append(center + Vector2(cos(angle), sin(angle)) * r)
	return points
