"""Traces the road painted on each Adventure path page and writes scenes/path/path_roads.gd.

The child's picture walks along these roads from stone to stone (PathLayout builds its trail from
them). For each pair of pads next to each other the road is found as the cheapest way through the
road-coloured part of the picture, keeping to its middle, then smoothed.

Pages on _LAYOUT_A share one hand-checked road (PathRoads.ROAD_A, kept in the output file), and
pages whose road colour is too close to the land around it (HAND) have roads read off the pictures
by hand.

Needs: pip install pillow numpy scipy scikit-image
Run from the project root: python3 tools/trace_path_roads.py
Check the result by eye: python3 tools/trace_path_roads.py check.png also draws every traced page
with its road into check.png.
"""
import re
import sys
import numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import gaussian_filter, gaussian_filter1d, distance_transform_edt, binary_opening, binary_closing
from skimage.graph import route_through_array

VIEW = "scenes/path/path_layout.gd"
ART = "assets/art/path/"
OUT = "scenes/path/path_roads.gd"
# Pages whose road colour is too close to the sand or snow around it to trace: their roads were read
# off the pictures by hand (bottom edge, pads, top edge).
HAND = {
	"D-122_page_beach_c": [(0.30, 1.0), (0.27, 0.94), (0.26, 0.87), (0.25, 0.80), (0.24, 0.73),
		(0.24, 0.66), (0.30, 0.60), (0.38, 0.55), (0.43, 0.515), (0.47, 0.48), (0.56, 0.45),
		(0.64, 0.41), (0.70, 0.375), (0.76, 0.34), (0.73, 0.27), (0.69, 0.22), (0.68, 0.17),
		(0.70, 0.12), (0.65, 0.05), (0.56, 0.0)],
	"D-123_page_beach_d": [(0.42, 1.0), (0.42, 0.94), (0.42, 0.88), (0.36, 0.81), (0.29, 0.76),
		(0.22, 0.70), (0.29, 0.63), (0.36, 0.58), (0.42, 0.52), (0.36, 0.45), (0.30, 0.40),
		(0.24, 0.33), (0.32, 0.26), (0.41, 0.21), (0.47, 0.18), (0.52, 0.14), (0.50, 0.06),
		(0.50, 0.0)],
	"D-124_page_snow_c": [(0.40, 1.0), (0.33, 0.93), (0.27, 0.86), (0.40, 0.80), (0.52, 0.76),
		(0.62, 0.73), (0.73, 0.70), (0.60, 0.65), (0.47, 0.60), (0.37, 0.56), (0.27, 0.52),
		(0.38, 0.47), (0.50, 0.42), (0.62, 0.38), (0.73, 0.34), (0.60, 0.28), (0.50, 0.22),
		(0.42, 0.18), (0.36, 0.14), (0.42, 0.06), (0.46, 0.0)],
}
W, H = 324, 576
# Points kept per stretch: below the first pad, between each two pads, above the last one.
KEEP = [4, 8, 8, 8, 8, 4]

ROAD_A = """const ROAD_A: Array[Vector2] = [
	Vector2(0.50, 1.0), Vector2(0.497, 0.94),
	Vector2(0.4954, 0.8767),
	Vector2(0.50, 0.84), Vector2(0.545, 0.815), Vector2(0.59, 0.795), Vector2(0.612, 0.77),
	Vector2(0.60, 0.74), Vector2(0.565, 0.715), Vector2(0.54, 0.69),
	Vector2(0.5463, 0.6372),
	Vector2(0.55, 0.60), Vector2(0.575, 0.565), Vector2(0.59, 0.53), Vector2(0.585, 0.505),
	Vector2(0.555, 0.475), Vector2(0.525, 0.45), Vector2(0.49, 0.425),
	Vector2(0.4730, 0.3928),
	Vector2(0.49, 0.345), Vector2(0.525, 0.32), Vector2(0.567, 0.30), Vector2(0.585, 0.275),
	Vector2(0.5910, 0.2387),
	Vector2(0.60, 0.205), Vector2(0.60, 0.18), Vector2(0.585, 0.155), Vector2(0.555, 0.13),
	Vector2(0.51, 0.11),
	Vector2(0.4946, 0.0868),
	Vector2(0.50, 0.05), Vector2(0.505, 0.0)]"""


def read_pages():
	source = open(VIEW).read()
	layouts = {}
	for match in re.finditer(r"const (_LAYOUT_[A-G]): Array\[Vector3\] = \[(.*?)\]\n", source, re.S):
		pads = re.findall(r"Vector3\(([\d.]+), ([\d.]+), ([\d.]+)\)", match.group(2))
		layouts[match.group(1)] = [(float(x), float(y), float(r)) for x, y, r in pads]
	pages = re.findall(r'\{"id": "(D-1\d\d_page_\w+)".*?"pads": (_LAYOUT_[A-G])', source)
	return [(page, layouts[layout]) for page, layout in pages if layout != "_LAYOUT_A" and page not in HAND]


def resample(points, count):
	points = np.array(points, float)
	along = np.r_[0, np.cumsum(np.linalg.norm(np.diff(points, axis=0), axis=1))]
	at = np.linspace(0, along[-1], count)
	return np.c_[np.interp(at, along, points[:, 0]), np.interp(at, along, points[:, 1])]


def trace(page, pads):
	picture = np.asarray(Image.open(ART + page + ".png").convert("RGB").resize((W, H))).astype(float)
	ys, xs = np.mgrid[0:H, 0:W]
	on_pad = np.zeros((H, W), bool)
	for x, y, r in pads:
		on_pad |= ((xs - x * W) / (r * W)) ** 2 + ((ys - y * H) / (r * W * 0.72)) ** 2 < 1.0
	# The road's colour: the brighter half of what lies on the straight lines between the pads.
	samples = []
	for (x0, y0, _), (x1, y1, _) in zip(pads, pads[1:]):
		for t in np.linspace(0, 1, 80):
			px, py = int((x0 + (x1 - x0) * t) * W), int((y0 + (y1 - y0) * t) * H)
			if not on_pad[py, px]:
				samples.append(picture[py, px])
	samples = np.array(samples)
	light = samples.sum(1)
	colour = np.median(samples[light >= np.median(light)], axis=0)
	road = gaussian_filter(np.linalg.norm(picture - colour, axis=2), 2) < 42
	road = binary_closing(binary_opening(road | on_pad, iterations=2), iterations=2)
	cost = np.where(road, 1.0 + 8.0 / (1.0 + distance_transform_edt(road)), 60.0)
	cost[on_pad] = 1.0
	ends = [(0.5, 1.0)] + [(x, y) for x, y, _ in pads] + [(0.5, 0.0)]
	line = []
	for k, ((x0, y0), (x1, y1)) in enumerate(zip(ends, ends[1:])):
		start = (min(H - 1, int(y0 * H)), min(W - 1, int(x0 * W)))
		end = (min(H - 1, int(y1 * H)), min(W - 1, int(x1 * W)))
		path, _ = route_through_array(cost, start, end, fully_connected=True, geometric=True)
		points = resample([(c / W, r / H) for r, c in path], KEEP[k] * 4)
		points[1:-1, 0] = gaussian_filter1d(points[:, 0], 4, mode="nearest")[1:-1]
		points[1:-1, 1] = gaussian_filter1d(points[:, 1], 4, mode="nearest")[1:-1]
		points = resample(points, KEEP[k])
		# Each stretch ends exactly on its pads (PathLayout finds the pads in the road).
		points[0] = (x0, y0)
		points[-1] = (x1, y1)
		line += list(points) if k == 0 else list(points[1:])
	return line


def main():
	roads = {page: trace(page, pads) for page, pads in read_pages()}
	roads.update(HAND)
	roads = dict(sorted(roads.items()))
	lines = [
		"class_name PathRoads",
		"extends RefCounted",
		"## The middle of the road painted on each Adventure path page, bottom edge to top edge (0..1 of",
		"## the unmirrored picture), through each pad's centre: the child walks along it from stone to",
		"## stone, not straight across the grass. Made by tools/trace_path_roads.py (traced from the",
		"## pictures; a few read off them by hand); ROAD_A is shared by all the _LAYOUT_A pages.",
		"",
		ROAD_A,
		"",
		"## Pages on the other layouts, each with its own road.",
		"const _BY_PAGE: Dictionary = {",
	]
	for page, line in roads.items():
		points = ", ".join("Vector2(%.3f, %.3f)" % (x, y) for x, y in line)
		lines.append('\t"%s": [%s],' % (page, points))
	lines += [
		"}",
		"",
		"",
		"## The road painted on page `page_id`, or none if it isn't known.",
		"static func for_page(page_id: String) -> PackedVector2Array:",
		"\treturn PackedVector2Array(_BY_PAGE.get(page_id, []))",
		"",
	]
	open(OUT, "w").write("\n".join(lines))
	print("wrote %s (%d pages)" % (OUT, len(roads)))
	if len(sys.argv) < 2:
		return
	tiles = []
	for page, line in roads.items():
		tile = Image.open(ART + page + ".png").convert("RGB").resize((216, 384))
		draw = ImageDraw.Draw(tile)
		draw.line([(x * 216, y * 384) for x, y in line], fill=(255, 0, 0), width=3)
		draw.text((4, 4), page, fill=(255, 255, 255))
		tiles.append(tile)
	sheet = Image.new("RGB", (216 * 8, 384 * ((len(tiles) + 7) // 8)))
	for i, tile in enumerate(tiles):
		sheet.paste(tile, ((i % 8) * 216, (i // 8) * 384))
	sheet.save(sys.argv[1])


if __name__ == "__main__":
	main()
