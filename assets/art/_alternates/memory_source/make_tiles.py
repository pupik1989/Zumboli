"""Builds the 12 Memory tile pictures from the 6 painted normal tiles.
Normal: cleaned alpha, cropped to the tile, centred so the tile fills 85% of a 1024 square.
Lit: the same tile brightened, the raised shape glowing white, a soft halo of the tile colour."""
import sys
import numpy as np
from PIL import Image, ImageFilter
from scipy import ndimage

SRC, OUT = sys.argv[1], sys.argv[2]
SIZE, FILL = 1024, 0.85
GROW, SHADOW = 0.035, 6
TILES = [
	("H-01_red_circle", "Glossy Red Embossed Button Tile"),
	("H-02_blue_square", "Glossy Blue Raised Tile Icon"),
	("H-03_yellow_triangle", "Glossy Yellow Triangle Tile"),
	("H-04_green_diamond", "Glossy Green Diamond Button"),
	("H-05_purple_star", "Glossy Lavender Star Icon"),
	("H-06_orange_hexagon", "Glossy Orange Tile with Raised Peach Hexagon"),
]


def clean_normal(path):
	rgba = np.array(Image.open(path).convert("RGBA")).astype(np.float32)
	alpha = rgba[..., 3]
	solid = alpha > 128
	labels, count = ndimage.label(solid)
	sizes = ndimage.sum(solid, labels, range(1, count + 1))
	tile = labels == (int(np.argmax(sizes)) + 1)
	tile = ndimage.binary_fill_holes(tile)
	# keep the soft antialiased rim next to the tile, drop loose specks further out
	near = ndimage.binary_dilation(tile, iterations=3)
	new_alpha = np.where(tile, 255.0, np.where(near, alpha, 0.0))
	rgba[..., 3] = new_alpha
	ys, xs = np.nonzero(tile)
	box = (xs.min(), ys.min(), xs.max() + 1, ys.max() + 1)
	img = Image.fromarray(rgba.astype(np.uint8), "RGBA").crop(box)
	mask = Image.fromarray((tile * 255).astype(np.uint8)).crop(box)
	return img, mask


def place(img):
	"""Scales the cropped tile so its larger side is FILL of SIZE and centres it."""
	w, h = img.size
	k = SIZE * FILL / max(w, h)
	img = img.resize((round(w * k), round(h * k)), Image.LANCZOS)
	canvas = Image.new(img.mode, (SIZE, SIZE), (0, 0, 0, 0) if img.mode == "RGBA" else 0)
	canvas.paste(img, ((SIZE - img.width) // 2, (SIZE - img.height) // 2))
	return canvas


def shape_mask(rgb, tile, convex):
	"""The raised shape: the lighter blob in the middle of the tile."""
	ys, xs = np.nonzero(tile)
	cy, cx = int(ys.mean()), int(xs.mean())
	h = ys.max() - ys.min()
	ring = tile & ~ndimage.binary_erosion(tile, iterations=int(h * 0.06))
	inner = ndimage.binary_erosion(tile, iterations=int(h * 0.06)) & ~ndimage.binary_erosion(tile, iterations=int(h * 0.1))
	body = np.median(rgb[inner], axis=0)
	lum = rgb.mean(axis=2)
	dist = np.linalg.norm(rgb - body, axis=2)
	cand = tile & (lum > body.mean() + 8) & (dist > 28)
	cand = ndimage.binary_opening(cand, iterations=2)
	labels, count = ndimage.label(cand)
	best, best_score = 0, -1
	for i in range(1, count + 1):
		comp = labels == i
		area = comp.sum()
		my, mx = np.argwhere(comp).mean(axis=0)
		d = np.hypot(my - cy, mx - cx) / h
		if d < 0.2 and area > best_score:
			best, best_score = i, area
	core = labels == best
	core = ndimage.binary_fill_holes(ndimage.binary_closing(core, iterations=6))
	# grow into the shape's own bevel: pixels near the core that still differ from the body
	# colour and are not the darker drop shadow under the shape
	grow_zone = ndimage.binary_dilation(core, iterations=int(h * GROW))
	bevel = tile & grow_zone & (dist > 14) & (lum > body.mean() - SHADOW)
	shape = core | bevel
	labels, count = ndimage.label(shape)
	shape = labels == labels[tuple(np.argwhere(core)[len(np.argwhere(core)) // 2])]
	shape = ndimage.binary_fill_holes(ndimage.binary_closing(shape, iterations=4))
	shape = ndimage.binary_opening(shape, iterations=3)
	if convex:
		shape = hull(shape)
	return shape, body


def hull(mask):
	"""The filled convex outline of `mask` (clean edges for the shapes with no inward corners)."""
	from scipy.spatial import ConvexHull
	from PIL import ImageDraw
	points = np.argwhere(mask)[:, ::-1]
	outline = points[ConvexHull(points).vertices]
	canvas = Image.new("L", (mask.shape[1], mask.shape[0]), 0)
	ImageDraw.Draw(canvas).polygon([tuple(p) for p in outline], fill=255)
	return np.array(canvas) > 127


for out_id, src in TILES:
	img, mask = clean_normal(f"{SRC}/{src}.png")
	normal = place(img)
	tile = np.array(place(mask.convert("L"))) > 127
	normal.save(f"{OUT}/{out_id}_normal.png")

	arr = np.array(normal).astype(np.float32)
	rgb, alpha = arr[..., :3], arr[..., 3]
	shape, body = shape_mask(rgb, tile, "star" not in out_id)

	# brighter, livelier tile body
	lit = rgb * 1.12 + 22.0
	# the shape turns glowing white (a little of its shading kept so it still looks raised)
	soft_shape = np.array(Image.fromarray((shape * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(3))) / 255.0
	white = 255.0 - (255.0 - rgb.mean(axis=2, keepdims=True)) * 0.12
	lit = lit * (1 - soft_shape[..., None]) + white * soft_shape[..., None]
	# a white inner glow spilling just past the shape edge
	spill = np.array(Image.fromarray((shape * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(18))) / 255.0
	spill = np.clip(spill - soft_shape, 0, 1) * 0.55
	lit = lit * (1 - spill[..., None]) + 255.0 * spill[..., None]
	lit = np.clip(lit, 0, 255)

	# halo of the tile colour around the tile, fading out before the picture's edge
	halo_colour = np.clip(body * 1.15 + 30, 0, 255)
	halo = np.array(Image.fromarray((tile * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(26))) / 255.0
	halo = np.clip(halo * 1.6, 0, 1) * 0.85
	out_alpha = np.maximum(alpha / 255.0, halo)
	tile_a = alpha[..., None] / 255.0
	colour = (lit * tile_a + halo_colour * halo[..., None] * (1 - tile_a)) / np.maximum(out_alpha[..., None], 1e-4)
	out = np.dstack([np.clip(colour, 0, 255), out_alpha * 255]).astype(np.uint8)
	Image.fromarray(out, "RGBA").save(f"{OUT}/{out_id}_lit.png")
	print(out_id, "shape px", int(shape.sum()), "body", body.astype(int))
