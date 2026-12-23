extends SceneTree
## Makes the start picture for a monster's animation clip: cuts the monster off its near-white
## background (and the soft grey shadow under it), then stands it on a flat key colour with room to jump.
## Run: godot --headless --script tools/build_monster_frame.gd  (env IN, OUT, KEY=ff00ff, SIDE=1024)

## The monster's height and where its feet stand, as shares of the picture.
const _HEIGHT: float = 0.56
const _FEET: float = 0.9
## A background pixel is at least this bright and at most this colourful.
const _MIN_VALUE: float = 0.72
const _MAX_SATURATION: float = 0.13


func _init() -> void:
	var img: Image = Image.load_from_file(OS.get_environment("IN"))
	img.convert(Image.FORMAT_RGBA8)
	var key: Color = Color(OS.get_environment("KEY") if OS.has_environment("KEY") else "ff00ff")
	var side: int = int(OS.get_environment("SIDE")) if OS.has_environment("SIDE") else 1024
	_clear_background(img)
	var used: Rect2i = img.get_used_rect()
	var cut: Image = img.get_region(used)
	var scale: float = side * _HEIGHT / used.size.y
	cut.resize(int(used.size.x * scale), int(used.size.y * scale), Image.INTERPOLATE_LANCZOS)
	var out: Image = Image.create(side, side, false, Image.FORMAT_RGBA8)
	out.fill(key)
	out.blend_rect(cut, Rect2i(Vector2i.ZERO, cut.get_size()),
		Vector2i((side - cut.get_width()) / 2, int(side * _FEET) - cut.get_height()))
	out.convert(Image.FORMAT_RGB8)
	out.save_png(OS.get_environment("OUT"))
	print("saved ", OS.get_environment("OUT"), " monster ", cut.get_size())
	quit()


## Clears what is reachable from the edges, so white eyes and teeth stay.
func _clear_background(img: Image) -> void:
	var w: int = img.get_width()
	var h: int = img.get_height()
	var seen: PackedByteArray = PackedByteArray()
	seen.resize(w * h)
	var stack: Array[Vector2i] = []
	for x: int in w:
		stack.append(Vector2i(x, 0))
		stack.append(Vector2i(x, h - 1))
	for y: int in h:
		stack.append(Vector2i(0, y))
		stack.append(Vector2i(w - 1, y))
	while not stack.is_empty():
		var p: Vector2i = stack.pop_back()
		if p.x < 0 or p.y < 0 or p.x >= w or p.y >= h or seen[p.y * w + p.x] == 1:
			continue
		seen[p.y * w + p.x] = 1
		var c: Color = img.get_pixelv(p)
		if c.a > 0.05 and (c.v < _MIN_VALUE or c.s > _MAX_SATURATION):
			continue
		img.set_pixelv(p, Color(0, 0, 0, 0))
		for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			stack.append(p + step)
