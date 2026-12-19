extends SceneTree
## Builds the painter input for one path-page join (see docs/art/art-asset-list.md, S-…).
## Run: UPPER=… UPPER_FLIP=0/1 LOWER=… LOWER_FLIP=0 OUT=… godot --headless --path . --script res://tools/build_seam_input.gd
## The input for one join: UPPER page's bottom strip on top, LOWER page's top strip below,
## a rough band between (cross-fade + the path in the centre) for the painter to repaint.
## Env: UPPER, UPPER_FLIP (0/1), LOWER, LOWER_FLIP, OUT.

const S: float = 0.36

func _initialize() -> void:
	var upper: Image = Image.load_from_file(OS.get_environment("UPPER"))
	var lower: Image = Image.load_from_file(OS.get_environment("LOWER"))
	upper.convert(Image.FORMAT_RGB8)
	lower.convert(Image.FORMAT_RGB8)
	if OS.get_environment("UPPER_FLIP") == "1":
		upper.flip_x()
	if OS.get_environment("LOWER_FLIP") == "1":
		lower.flip_x()
	var w: int = upper.get_width()
	var h: int = upper.get_height()
	var s: int = int(h * S)
	var out: Image = Image.create(w, h, false, Image.FORMAT_RGB8)
	out.blit_rect(upper, Rect2i(0, h - s, w, s), Vector2i(0, 0))
	out.blit_rect(lower, Rect2i(0, 0, w, s), Vector2i(0, h - s))
	var path_top: Color = upper.get_pixel(w / 2, h - 4)
	var path_bottom: Color = lower.get_pixel(w / 2, 4)
	var half_path: float = w * 0.06
	for y: int in range(s, h - s):
		var t: float = float(y - s) / float(h - 2 * s)
		for x: int in w:
			var a: Color = upper.get_pixel(x, h - 1 - (y - s) % 40)
			var b: Color = lower.get_pixel(x, (y - s) % 40)
			var c: Color = a.lerp(b, t).lerp(Color(0.6, 0.6, 0.6), 0.35)
			if absf(x - w * 0.5) < half_path:
				c = path_top.lerp(path_bottom, t)
			out.set_pixel(x, y, c)
	out.save_png(OS.get_environment("OUT"))
	quit(0)
