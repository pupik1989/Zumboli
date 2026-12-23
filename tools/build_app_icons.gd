extends SceneTree
## Builds assets/app/ (icons and splash) from assets/art/app/. Run from the project root:
##   Godot --headless --script tools/build_app_icons.gd -- "$PWD/assets/art/app" "$PWD/assets/app" 320 320
## Sources: the painted star (A-01), its background (A-02), the one-colour star
## (A-03) and the splash star (A-05).
func _init() -> void:
	var a: PackedStringArray = OS.get_cmdline_user_args()
	var art: String = a[0]
	var out: String = a[1]
	var star: Image = _solid(Image.load_from_file(art + "/A-01_icon_star.png"))
	var bg: Image = Image.load_from_file(art + "/A-02_icon_background.png")
	var mono: Image = _solid(Image.load_from_file(art + "/A-03_icon_mono.png"))
	var splash: Image = _solid(_trim_rim(Image.load_from_file(art + "/A-05_splash.png")))
	# Legacy icon: background with the star filling about 78%.
	var icon: Image = bg.duplicate() as Image
	icon.convert(Image.FORMAT_RGBA8)
	icon.resize(192, 192, Image.INTERPOLATE_LANCZOS)
	_place(icon, star, 150)
	icon.save_png(out + "/icon_192.png")
	# iPad and iPhone: one big square picture without transparency (Apple's rule); iOS rounds the corners
	# and makes the small sizes. Its folder has a .gdignore, so it is never packed into the app.
	var ios: Image = bg.duplicate() as Image
	ios.convert(Image.FORMAT_RGBA8)
	ios.resize(1024, 1024, Image.INTERPOLATE_LANCZOS)
	_place(ios, star, 1120)
	ios.convert(Image.FORMAT_RGB8)
	DirAccess.make_dir_recursive_absolute(out + "/ios")
	ios.save_png(out + "/ios/icon_1024.png")
	# Adaptive icon: the launcher may cut it to a circle, so the star stays inside the middle 60%.
	var fg: Image = Image.create(432, 432, false, Image.FORMAT_RGBA8)
	_place(fg, star, 250)
	fg.save_png(out + "/icon_foreground_432.png")
	var back: Image = bg.duplicate() as Image
	back.convert(Image.FORMAT_RGBA8)
	back.resize(432, 432, Image.INTERPOLATE_LANCZOS)
	back.save_png(out + "/icon_background_432.png")
	var mono_out: Image = Image.create(432, 432, false, Image.FORMAT_RGBA8)
	_place(mono_out, mono, 250)
	mono_out.save_png(out + "/icon_monochrome_432.png")
	var side: int = int(a[2])
	var splash_out: Image = Image.create(side, side, false, Image.FORMAT_RGBA8)
	# A soft warm glow behind the star (the painted glow was lost with the checkerboard).
	var centre: Vector2 = Vector2(side, side) / 2.0
	for y: int in side:
		for x: int in side:
			var d: float = Vector2(x + 0.5, y + 0.5).distance_to(centre) / (side * 0.5)
			if d < 1.0:
				var k: float = pow(1.0 - d, 2.2)
				splash_out.set_pixel(x, y, Color(1.0, 0.86, 0.45, 0.75 * k))
	_place(splash_out, splash, int(side * 0.62))
	splash_out.save_png(out + "/splash_star.png")
	quit()

## The picture cut to its visible part.
func _solid(img: Image) -> Image:
	img.convert(Image.FORMAT_RGBA8)
	return img.get_region(img.get_used_rect())

## Pastes `pic` scaled to fit `box` px, centred on `dst`.
func _place(dst: Image, pic: Image, box: int) -> void:
	var p: Image = pic.duplicate() as Image
	var k: float = float(box) / maxf(p.get_width(), p.get_height())
	p.resize(int(p.get_width() * k), int(p.get_height() * k), Image.INTERPOLATE_LANCZOS)
	var at: Vector2i = (dst.get_size() - p.get_size()) / 2
	dst.blend_rect(p, Rect2i(Vector2i.ZERO, p.get_size()), at)


## Clears the pale-yellow band outside the star's orange outline (the painted glow turned solid
## when the checkerboard was removed): every pale pixel reachable from the transparent outside.
func _trim_rim(img: Image) -> Image:
	img.convert(Image.FORMAT_RGBA8)
	var w: int = img.get_width()
	var h: int = img.get_height()
	var seen: PackedByteArray = PackedByteArray()
	seen.resize(w * h)
	var queue: PackedInt32Array = PackedInt32Array()
	for i: int in w * h:
		if img.get_pixel(i % w, i / w).a < 0.05:
			seen[i] = 1
			queue.append(i)
	var head: int = 0
	while head < queue.size():
		var p: int = queue[head]
		head += 1
		var x: int = p % w
		var y: int = p / w
		for q: int in [p - 1 if x > 0 else -1, p + 1 if x < w - 1 else -1, p - w if y > 0 else -1, p + w if y < h - 1 else -1]:
			if q < 0 or seen[q] == 1:
				continue
			var c: Color = img.get_pixel(q % w, q / w)
			if c.s < 0.7 and c.v > 0.85:
				seen[q] = 1
				img.set_pixel(q % w, q / w, Color(0, 0, 0, 0))
				queue.append(q)
	return img
