extends SceneTree
## Cuts a sprite out of a flat magenta (#FF00FF) background: magenta-ish pixels become transparent,
## and the purple-pink fringe at the edges loses its tint. Then trims to the sprite and pads it to a
## square of SIZE px.
## Run: godot --headless --script tools/key_magenta.gd  (env IN, OUT, SIZE=512)


func _init() -> void:
	var src: String = OS.get_environment("IN")
	var dst: String = OS.get_environment("OUT")
	var side: int = int(OS.get_environment("SIZE")) if not OS.get_environment("SIZE").is_empty() else 512
	var img: Image = Image.load_from_file(src)
	img.convert(Image.FORMAT_RGBA8)
	var w: int = img.get_width()
	var h: int = img.get_height()
	var used: Rect2i = Rect2i()
	var any: bool = false
	for y: int in h:
		for x: int in w:
			var c: Color = img.get_pixel(x, y)
			# How magenta a pixel is: red and blue both well above green.
			var key: float = minf(c.r, c.b) - c.g
			var alpha: float = 1.0 - clampf((key - 0.25) / 0.3, 0.0, 1.0)
			if alpha < 1.0:
				# Take the magenta out of the soft edge, so no pink halo remains.
				var spill: float = minf(c.r, c.b) - c.g
				c.r = clampf(c.r - spill * (1.0 - alpha), 0.0, 1.0)
				c.b = clampf(c.b - spill * (1.0 - alpha), 0.0, 1.0)
			c.a = alpha
			img.set_pixel(x, y, c)
			if alpha > 0.1:
				var p: Rect2i = Rect2i(x, y, 1, 1)
				used = p if not any else used.merge(p)
				any = true
	if not any:
		push_error("nothing left after keying")
		quit(1)
		return
	var cut: Image = img.get_region(used)
	var big: int = maxi(cut.get_width(), cut.get_height())
	var pad: int = int(big * 0.04)
	var square: Image = Image.create(big + pad * 2, big + pad * 2, false, Image.FORMAT_RGBA8)
	square.fill(Color(0, 0, 0, 0))
	square.blit_rect(cut, Rect2i(Vector2i.ZERO, cut.get_size()),
		Vector2i((big - cut.get_width()) / 2 + pad, (big - cut.get_height()) / 2 + pad))
	square.resize(side, side, Image.INTERPOLATE_LANCZOS)
	square.save_png(dst)
	print("saved ", dst)
	quit()
