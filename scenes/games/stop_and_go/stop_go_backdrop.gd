extends Control
## Sunny meadow park (F-01), soft and still (SoftArt: the calm storybook look), or soft
## rolling hills drawn in code without the picture. Purely decorative: only slow, small motion, so nothing competes
## with the light for the child's attention.

const _DUSK: Color = Color(0.17, 0.25, 0.38)
const _HILL_NEAR: Color = Color(0.16, 0.3, 0.3)
const _HILL_FAR: Color = Color(0.2, 0.33, 0.4)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


func _draw() -> void:
	if Art.draw_cover(self, SoftArt.background(Art.STOPGO_DIR + "F-01_evening_park.png", size), size):
		return
	draw_rect(Rect2(Vector2.ZERO, size), _DUSK)
	_draw_hill(0.86, 0.06, 1.3, _HILL_FAR)
	_draw_hill(0.92, 0.05, 2.1, _HILL_NEAR)


func _draw_hill(base: float, height: float, waves: float, color: Color) -> void:
	var points: PackedVector2Array = PackedVector2Array()
	var steps: int = 32
	for i: int in steps + 1:
		var t: float = float(i) / float(steps)
		var y: float = size.y * (base - height * sin(t * PI * waves))
		points.append(Vector2(t * size.x, y))
	points.append(Vector2(size.x, size.y))
	points.append(Vector2(0, size.y))
	draw_colored_polygon(points, color)
