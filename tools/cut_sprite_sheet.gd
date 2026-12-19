extends SceneTree
## Cuts a 2x2 sprite sheet painted on a flat green (#00FF00) or magenta (#FF00FF) background into four
## animation frames, with the background keyed out, all lined up on one anchor point and sized so the
## first frame sits exactly where the single original picture did (so code that draws the original
## can draw the frames in its place).
##
## The frames are found as the four biggest separate shapes on the sheet (the painter does not always
## keep each inside its quarter); loose bits (a steam puff, sparkles, joy lines) join the nearest one.
##
## Usage:
##   Godot --headless -s tools/cut_sprite_sheet.gd -- <sheet.png> <original.png> <out_prefix> <anchor> [green|magenta]
## anchor: "top" (middle of the top edge: a flame hanging from a nozzle), "bottom" (middle of the base:
## anything standing or rolling), "box" (the middle of the outline's base: something long, like a
## train, whose base is not centred), "center" (the middle of the solid pixels: a puff). Add
## "-fixed" (e.g. "bottom-fixed") to place every frame by the first frame's anchor, measured from
## its quarter of the sheet, keeping movement painted into the frames (a jump) instead of lining it
## away.
## Writes <out_prefix>_f1.png … _f4.png the same shape as the original, longest side 640.

const OUT_SIDE: int = 640
## The band of rows (in source pixels) used to find the middle of a top or bottom edge.
const EDGE_BAND: int = 40
## Shapes are found on the sheet shrunk this many times (fast enough in GDScript).
const SHRINK: int = 4
## Magenta sheets: how far (pixels) from the background a purple-grey fringe is cleared.
const HALO_REACH: int = 12


func _init() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if args.size() < 4:
		print("usage: -- <sheet> <original> <out_prefix> <top|bottom|box|center>[-fixed] [green|magenta]")
		quit(1)
		return
	var magenta: bool = args.size() > 4 and args[4] == "magenta"
	var sheet: Image = Image.load_from_file(args[0])
	sheet.convert(Image.FORMAT_RGBA8)
	var original: Image = Image.load_from_file(args[1])
	original.convert(Image.FORMAT_RGBA8)
	var mode: String = args[3].trim_suffix("-fixed")
	var fixed: bool = args[3].ends_with("-fixed")

	_key(sheet, magenta)
	if magenta:
		_clear_halo(sheet)
	var frames: Array[Image] = _split(sheet)
	if frames.size() != 4:
		print("ERROR: found %d frames, not 4" % frames.size())
		quit(1)
		return

	var scale_out: float = float(OUT_SIDE) / maxf(original.get_width(), original.get_height())
	var out_size: Vector2i = Vector2i((Vector2(original.get_size()) * scale_out).round())
	var orig_box: Rect2i = _solid_box(original)
	var orig_anchor: Vector2 = _anchor(original, orig_box, mode) * scale_out

	var frame_scale: float = 0.0
	var first_anchor: Vector2 = Vector2.ZERO
	for i: int in 4:
		var img: Image = frames[i]
		var box: Rect2i = _solid_box(img)
		if i == 0:
			# Frame 1 takes the original's size: the mean of the width and height ratios.
			frame_scale = (float(orig_box.size.x) / box.size.x + float(orig_box.size.y) / box.size.y) * 0.5 * scale_out
		var anchor: Vector2 = _anchor(img, box, mode)
		if i == 0:
			first_anchor = anchor
		elif fixed:
			anchor = first_anchor
		var scaled_size: Vector2i = Vector2i((Vector2(img.get_size()) * frame_scale).round())
		img.resize(scaled_size.x, scaled_size.y, Image.INTERPOLATE_LANCZOS)
		var out: Image = Image.create(out_size.x, out_size.y, false, Image.FORMAT_RGBA8)
		out.fill(Color(0, 0, 0, 0))
		var at: Vector2i = Vector2i((orig_anchor - anchor * frame_scale).round())
		out.blend_rect(img, Rect2i(Vector2i.ZERO, scaled_size), at)
		var path: String = "%s_f%d.png" % [args[2], i + 1]
		out.save_png(path)
		print("frame %d: box %s anchor %s -> %s" % [i + 1, box, anchor, path])
	quit()


## Turns the flat background see-through (soft at the edges) and takes its colour out of the edges.
func _key(img: Image, magenta: bool) -> void:
	for y: int in img.get_height():
		for x: int in img.get_width():
			var c: Color = img.get_pixel(x, y)
			var spill: float = (minf(c.r, c.b) - c.g) if magenta else (c.g - maxf(c.r, c.b))
			var a: float = clampf(1.0 - (spill - 0.15) / 0.35, 0.0, 1.0)
			if a < 1.0 and spill > 0.0:
				if magenta:
					c.r -= spill
					c.b -= spill
				else:
					c.g -= spill
			c.a = a
			img.set_pixel(x, y, c)


## On magenta sheets a soft glow mixed with the background turns purple-grey and survives the key:
## clear bluish, washed-out pixels near the background (warm and green edges stay).
func _clear_halo(img: Image) -> void:
	var w: int = img.get_width()
	var h: int = img.get_height()
	var clear: Array[Vector2i] = []
	for y: int in h:
		for x: int in w:
			var c: Color = img.get_pixel(x, y)
			if c.a <= 0.0 or c.b < c.g - 0.03 or maxf(c.r, maxf(c.g, c.b)) - minf(c.r, minf(c.g, c.b)) > 0.4:
				continue
			var near: bool = false
			for dy: int in range(-HALO_REACH, HALO_REACH + 1, 3):
				for dx: int in range(-HALO_REACH, HALO_REACH + 1, 3):
					var p: Vector2i = Vector2i(clampi(x + dx, 0, w - 1), clampi(y + dy, 0, h - 1))
					if img.get_pixel(p.x, p.y).a < 0.1:
						near = true
						break
				if near:
					break
			if near:
				clear.append(Vector2i(x, y))
	for p: Vector2i in clear:
		var c: Color = img.get_pixel(p.x, p.y)
		c.a = 0.0
		img.set_pixel(p.x, p.y, c)


## The four frames: the four biggest shapes, each with the loose bits nearest it, in reading order
## (by the quarter its middle is in). Each comes back on a window 1.5 quarters wide, centred on its
## quarter, so frames measured from their quarter line up.
func _split(sheet: Image) -> Array[Image]:
	var small: Image = sheet.duplicate()
	var lw: int = sheet.get_width() / SHRINK
	var lh: int = sheet.get_height() / SHRINK
	small.resize(lw, lh, Image.INTERPOLATE_BILINEAR)
	var label: PackedInt32Array = PackedInt32Array()
	label.resize(lw * lh)
	label.fill(-1)
	var sizes: Array[int] = []
	var sums: Array[Vector2] = []
	for start: int in lw * lh:
		if label[start] != -1 or small.get_pixel(start % lw, start / lw).a < 0.3:
			continue
		var id: int = sizes.size()
		var stack: Array[int] = [start]
		label[start] = id
		var count: int = 0
		var sum: Vector2 = Vector2.ZERO
		while not stack.is_empty():
			var at: int = stack.pop_back()
			var ax: int = at % lw
			var ay: int = at / lw
			count += 1
			sum += Vector2(ax, ay)
			for dy: int in range(-1, 2):
				for dx: int in range(-1, 2):
					var nx: int = ax + dx
					var ny: int = ay + dy
					if nx < 0 or ny < 0 or nx >= lw or ny >= lh:
						continue
					var n: int = ny * lw + nx
					if label[n] == -1 and small.get_pixel(nx, ny).a >= 0.3:
						label[n] = id
						stack.append(n)
		sizes.append(count)
		sums.append(sum)
	var order: Array[int] = []
	for id: int in sizes.size():
		order.append(id)
	order.sort_custom(func(a: int, b: int) -> bool: return sizes[a] > sizes[b])
	if order.size() < 4:
		return [] as Array[Image]
	var mains: Array[int] = order.slice(0, 4)
	# Each shape belongs to the nearest main one (by middles); tiny specks are dropped.
	var owner: Array[int] = []
	for id: int in sizes.size():
		var mid: Vector2 = sums[id] / sizes[id]
		var best: int = -1
		var best_d: float = INF
		for m: int in 4:
			var d: float = mid.distance_to(sums[mains[m]] / sizes[mains[m]])
			if d < best_d:
				best_d = d
				best = m
		owner.append(best if sizes[id] >= 3 else -1)
	# Reading order by quarter.
	var quarter: Array[int] = []
	for m: int in 4:
		var mid: Vector2 = sums[mains[m]] / sizes[mains[m]]
		quarter.append((2 if mid.y >= lh / 2.0 else 0) + (1 if mid.x >= lw / 2.0 else 0))
	var cell: Vector2i = sheet.get_size() / 2
	var window: Vector2i = cell * 3 / 2
	var frames: Array[Image] = []
	for q: int in 4:
		var m: int = quarter.find(q)
		if m < 0:
			print("ERROR: no frame in quarter %d" % q)
			return [] as Array[Image]
		var origin: Vector2i = Vector2i(q % 2, q / 2) * cell - cell / 4
		var img: Image = Image.create(window.x, window.y, false, Image.FORMAT_RGBA8)
		img.fill(Color(0, 0, 0, 0))
		for y: int in window.y:
			var sy: int = origin.y + y
			if sy < 0 or sy >= sheet.get_height():
				continue
			for x: int in window.x:
				var sx: int = origin.x + x
				if sx < 0 or sx >= sheet.get_width():
					continue
				var c: Color = sheet.get_pixel(sx, sy)
				if c.a <= 0.0:
					continue
				if _owner_at(label, owner, sx / SHRINK, sy / SHRINK, lw, lh) == m:
					img.set_pixel(x, y, c)
		frames.append(img)
	return frames


## The frame a sheet pixel belongs to, from its shrunk square or, at soft edges, a neighbour's.
func _owner_at(label: PackedInt32Array, owner: Array[int], x: int, y: int, lw: int, lh: int) -> int:
	for r: int in 3:
		for dy: int in range(-r, r + 1):
			for dx: int in range(-r, r + 1):
				var nx: int = clampi(x + dx, 0, lw - 1)
				var ny: int = clampi(y + dy, 0, lh - 1)
				var id: int = label[ny * lw + nx]
				if id >= 0:
					return owner[id]
	return -1


func _solid_box(img: Image) -> Rect2i:
	var lo: Vector2i = img.get_size()
	var hi: Vector2i = Vector2i(-1, -1)
	for y: int in img.get_height():
		for x: int in img.get_width():
			if img.get_pixel(x, y).a > 0.5:
				lo = Vector2i(mini(lo.x, x), mini(lo.y, y))
				hi = Vector2i(maxi(hi.x, x), maxi(hi.y, y))
	return Rect2i(lo, hi - lo)


func _anchor(img: Image, box: Rect2i, mode: String) -> Vector2:
	if mode == "box":
		return Vector2(box.position.x + box.size.x * 0.5, box.end.y)
	var rows: Vector2i
	match mode:
		"top":
			rows = Vector2i(box.position.y, box.position.y + EDGE_BAND)
		"bottom":
			rows = Vector2i(box.end.y - EDGE_BAND, box.end.y + 1)
		_:
			rows = Vector2i(box.position.y, box.end.y + 1)
	var sum: Vector2 = Vector2.ZERO
	var n: int = 0
	for y: int in range(rows.x, rows.y):
		for x: int in range(box.position.x, box.end.x + 1):
			if img.get_pixel(x, y).a > 0.5:
				sum += Vector2(x, y)
				n += 1
	var mid: Vector2 = sum / maxf(n, 1)
	match mode:
		"top":
			return Vector2(mid.x, box.position.y)
		"bottom":
			return Vector2(mid.x, box.end.y)
	return mid
