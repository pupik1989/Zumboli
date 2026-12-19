extends Control
## Painted outer space (E-01, the Adventure path's space land, with the moon's edge painted along the bottom),
## gently alive like an Adventure page (Art.make_living, no cloud shadows), and a few small, slowly twinkling
## dots. Purely decorative. Without the picture, only the dots.

const _DOT_COUNT: int = 70

var _dots: Array[Vector3] = []  # x and y as 0..1, z = twinkle phase
var _time: float = 0.0
var _sky: Texture2D


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	Art.make_living(self)
	for i: int in _DOT_COUNT:
		_dots.append(Vector3(randf(), randf(), randf() * TAU))


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	_sky = Art.background(Art.SPACE_DIR + "E-01_night_sky.png", size)
	Art.draw_cover(self, _sky, size, Art.living_tint(false))
	var dot_alpha: float = 0.5 if _sky != null else 1.0
	for dot: Vector3 in _dots:
		var alpha: float = (0.25 + 0.25 * sin(_time * 1.2 + dot.z)) * dot_alpha
		# Through the living shader the colour's green is the cloud switch: keep it off.
		draw_circle(Vector2(dot.x * size.x, dot.y * size.y), 2.5, Color(1, 0, 0.4, alpha) if _sky != null else Color(1, 1, 1, alpha))
