class_name Confetti
extends Control
## A one-shot, gentle burst of drawn confetti that falls for a couple of seconds and then removes
## itself. Purely decorative: it never takes input and never makes a sound.

const _PIECES: int = 60
const _LIFETIME: float = 2.6
const _DEFAULT_COLORS: Array[Color] = [
	Color(1.0, 0.82, 0.25), Color(0.4, 0.7, 1.0), Color(0.45, 0.85, 0.5), Color(1.0, 0.6, 0.3), Color(0.8, 0.55, 1.0)]

## The painted confetti sheet (I-09): eight pieces side by side are cut from it.
const _SHEET: String = "I-09_confetti"

var _pieces: Array[Dictionary] = []
var _sheet: Texture2D
var _cuts: Array[Rect2] = []
var _time: float = 0.0


## Adds a burst over the whole of parent (on top of its other children).
static func burst(parent: Control, colors: Array[Color] = []) -> Confetti:
	var confetti: Confetti = Confetti.new()
	confetti.set_anchors_preset(Control.PRESET_FULL_RECT)
	confetti.mouse_filter = Control.MOUSE_FILTER_IGNORE
	confetti._setup(colors if not colors.is_empty() else _DEFAULT_COLORS)
	parent.add_child(confetti)
	return confetti


func _setup(colors: Array[Color]) -> void:
	_sheet = Art.ui_art(_SHEET)
	if _sheet != null:
		_cuts = _find_pieces(_sheet)
	for i: int in _PIECES:
		_pieces.append({
			"x": randf(), "y": randf_range(-0.35, -0.02),
			"vx": randf_range(-0.04, 0.04), "vy": randf_range(0.28, 0.5),
			"spin": randf_range(-6.0, 6.0), "angle": randf() * TAU,
			"size": randf_range(10.0, 18.0), "color": colors[i % colors.size()]})


func _process(delta: float) -> void:
	_time += delta
	if _time >= _LIFETIME:
		queue_free()
		return
	for piece: Dictionary in _pieces:
		piece["x"] = float(piece["x"]) + float(piece["vx"]) * delta
		piece["y"] = float(piece["y"]) + float(piece["vy"]) * delta
		piece["angle"] = float(piece["angle"]) + float(piece["spin"]) * delta
	queue_redraw()


func _draw() -> void:
	var fade: float = clampf((_LIFETIME - _time) / 0.6, 0.0, 1.0)
	for piece: Dictionary in _pieces:
		var center: Vector2 = Vector2(float(piece["x"]) * size.x, float(piece["y"]) * size.y)
		var s: float = float(piece["size"])
		var color: Color = piece["color"]
		color.a = fade
		if not _cuts.is_empty():
			var cut: Rect2 = _cuts[_pieces.find(piece) % _cuts.size()]
			var k: float = s * 2.0 / maxf(cut.size.x, cut.size.y)
			draw_set_transform(center, float(piece["angle"]), Vector2.ONE)
			draw_texture_rect_region(_sheet, Rect2(-cut.size * k / 2.0, cut.size * k), cut, Color(1, 1, 1, fade))
			continue
		draw_set_transform(center, float(piece["angle"]), Vector2(1.0, 0.55))
		draw_rect(Rect2(-s / 2.0, -s / 2.0, s, s), color)
	draw_set_transform(Vector2.ZERO)


## The separate pieces on the confetti sheet: each patch of painted pixels, found once per sheet.
static var _cut_cache: Dictionary[Texture2D, Array] = {}


static func _find_pieces(sheet: Texture2D) -> Array[Rect2]:
	if _cut_cache.has(sheet):
		var cached: Array[Rect2] = []
		cached.assign(_cut_cache[sheet])
		return cached
	var out: Array[Rect2] = []
	var image: Image = sheet.get_image()
	if image != null:
		# Work on a small copy: each piece is a separate blob of visible pixels.
		var small: Image = image.duplicate() as Image
		var step: int = 8
		small.resize(image.get_width() / step, image.get_height() / step, Image.INTERPOLATE_NEAREST)
		var w: int = small.get_width()
		var h: int = small.get_height()
		var seen: PackedByteArray = PackedByteArray()
		seen.resize(w * h)
		for start: int in w * h:
			if seen[start] == 1 or small.get_pixel(start % w, start / w).a < 0.3:
				continue
			var box: Rect2i = Rect2i(start % w, start / w, 1, 1)
			var stack: Array[int] = [start]
			seen[start] = 1
			while not stack.is_empty():
				var p: int = stack.pop_back()
				var x: int = p % w
				var y: int = p / w
				box = box.expand(Vector2i(x, y)).expand(Vector2i(x + 1, y + 1))
				for q: int in [p - 1 if x > 0 else -1, p + 1 if x < w - 1 else -1, p - w if y > 0 else -1, p + w if y < h - 1 else -1]:
					if q >= 0 and seen[q] == 0 and small.get_pixel(q % w, q / w).a >= 0.3:
						seen[q] = 1
						stack.append(q)
			if box.size.x * box.size.y >= 4:
				out.append(Rect2(Vector2(box.position * step), Vector2(box.size * step)))
	_cut_cache[sheet] = out
	return out
