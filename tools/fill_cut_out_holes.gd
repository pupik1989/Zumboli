extends SceneTree
## Fills the holes tools/cut_out_subject.swift leaves in bright spots of a subject: what the outside can't
## reach is inside it, so it gets the uncut frame's pixels back.
## Run: godot --headless --script tools/fill_cut_out_holes.gd  (env RAW: folder of the uncut frames,
## CUT: the same frames cut out, OUT: folder for the filled ones)

## A pixel at least this solid stops the outside.
const _SOLID: float = 0.99


func _init() -> void:
	for file: String in DirAccess.get_files_at(OS.get_environment("CUT")):
		if file.get_extension() != "png":
			continue
		var cut: Image = Image.load_from_file(OS.get_environment("CUT").path_join(file))
		var raw: Image = Image.load_from_file(OS.get_environment("RAW").path_join(file))
		cut.convert(Image.FORMAT_RGBA8)
		raw.convert(Image.FORMAT_RGBA8)
		var filled: int = _fill(cut, raw)
		cut.save_png(OS.get_environment("OUT").path_join(file))
		if filled > 0:
			print(file, ": filled ", filled)
	quit()


func _fill(cut: Image, raw: Image) -> int:
	var w: int = cut.get_width()
	var h: int = cut.get_height()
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
		if cut.get_pixelv(p).a >= _SOLID:
			continue
		seen[p.y * w + p.x] = 1
		for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			stack.append(p + step)
	var filled: int = 0
	for y: int in h:
		for x: int in w:
			if seen[y * w + x] == 0 and cut.get_pixel(x, y).a < 1.0:
				cut.set_pixel(x, y, Color(raw.get_pixel(x, y), 1.0))
				filled += 1
	return filled
