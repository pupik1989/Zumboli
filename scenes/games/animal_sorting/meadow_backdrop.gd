extends Control
## Sunny farm meadow behind Animal Sorting (G-01), gently alive like an Adventure page (Art.make_living:
## only slow, small motion, so the cards and baskets stay the things to look at), or a sky gradient
## and two grassy hills drawn in code without the picture. The baskets stand on the hills. No sun or other round
## shapes: in the colour and shape sets they would look like one more card.

const _SKY_TOP: Color = Color(0.36, 0.55, 0.78)
const _SKY_BOTTOM: Color = Color(0.62, 0.76, 0.88)
const _HILL_BACK: Color = Color(0.36, 0.6, 0.36)
const _HILL_FRONT: Color = Color(0.29, 0.52, 0.3)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)
	Art.make_living(self)


func _draw() -> void:
	if Art.draw_cover(self, Art.background(Art.SORTING_DIR + "G-01_meadow.png", size), size, Art.living_tint(true, 0.0, false)):  # sky and hills: no water, no glitter
		return
	material = null  # the drawn sky and hills stay still
	var corners: PackedVector2Array = PackedVector2Array([Vector2.ZERO, Vector2(size.x, 0), size, Vector2(0, size.y)])
	draw_polygon(corners, PackedColorArray([_SKY_TOP, _SKY_TOP, _SKY_BOTTOM, _SKY_BOTTOM]))
	_draw_hill(size.y * 0.62, 70.0, 0.0, _HILL_BACK)
	_draw_hill(size.y * 0.7, 50.0, 1.7, _HILL_FRONT)


func _draw_hill(top: float, height: float, phase: float, color: Color) -> void:
	var points: PackedVector2Array = PackedVector2Array()
	var steps: int = 32
	for i: int in steps + 1:
		var x: float = size.x * float(i) / steps
		points.append(Vector2(x, top + sin(float(i) / steps * PI * 1.6 + phase) * height * 0.5))
	points.append(size)
	points.append(Vector2(0, size.y))
	draw_colored_polygon(points, color)
