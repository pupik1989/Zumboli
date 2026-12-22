extends Control
## Painted outer space (E-01, the Adventure path's space land, with the moon's edge painted along the bottom),
## soft and still (SoftArt, night: dimmed, no cream), and a few small, slowly twinkling
## dots. Purely decorative. Without the picture, only the dots on dark blue.

const _SPACE: Color = Color(0.05, 0.07, 0.18)
const _DOT_COUNT: int = 70

var _dots: Array[Vector3] = []  # x and y as 0..1, z = twinkle phase
var _time: float = 0.0
var _sky: Texture2D


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i: int in _DOT_COUNT:
		_dots.append(Vector3(randf(), randf(), randf() * TAU))


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	_sky = SoftArt.background(Art.SPACE_DIR + "E-01_night_sky.png", size, true)
	if not Art.draw_cover(self, _sky, size):
		draw_rect(Rect2(Vector2.ZERO, size), _SPACE)
	var dot_alpha: float = 0.5 if _sky != null else 1.0
	for dot: Vector3 in _dots:
		var alpha: float = (0.25 + 0.25 * sin(_time * 1.2 + dot.z)) * dot_alpha
		draw_circle(Vector2(dot.x * size.x, dot.y * size.y), 2.5, Color(1, 1, 1, alpha))
