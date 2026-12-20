class_name SoftArt
extends RefCounted
## Soft, still copies of the painted game backgrounds (the calm storybook look): small, blurred, less
## colourful and lifted toward cream, so the setting stays quiet behind the play pieces. Each copy
## is made once per picture and kept: drawn stretched with linear filtering, the small size is the
## blur. Space keeps its night (night = true): dimmed and a little greyer, with no cream.
## Draw with Art.draw_cover(canvas, SoftArt.background(path, size), size).

## The copy's longer side, in pixels.
const SIDE: float = 192.0
## Box blur radius on the small copy, in its pixels.
const BLUR: int = 2
const DAY_SATURATION: float = 0.55
const DAY_CREAM: float = 0.45
const NIGHT_SATURATION: float = 0.7
const NIGHT_BRIGHTNESS: float = 0.85

static var _cache: Dictionary[String, Texture2D] = {}


## The soft copy of the background at `path` for an `area` (its wide picture when the area is wider
## than tall, like Art.background), or null when the picture is missing.
static func background(path: String, area: Vector2, night: bool = false) -> Texture2D:
	var source: Texture2D = Art.background(path, area)
	if source == null:
		return null
	var key: String = "%s|%s" % [source.resource_path if not source.resource_path.is_empty() else str(source.get_rid()), night]
	if _cache.has(key):
		return _cache[key]
	var stored: Image = source.get_image()
	if stored == null:
		return null
	# A copy: on some renderers (headless) get_image() hands back the texture's own image.
	var image: Image = stored.duplicate() as Image
	if image.is_compressed():
		image.decompress()
	image.convert(Image.FORMAT_RGBA8)
	var fit: float = SIDE / maxf(float(image.get_width()), float(image.get_height()))
	image.resize(maxi(1, roundi(image.get_width() * fit)), maxi(1, roundi(image.get_height() * fit)), Image.INTERPOLATE_BILINEAR)
	_blur(image)
	_tone(image, night)
	var soft: ImageTexture = ImageTexture.create_from_image(image)
	_cache[key] = soft
	return soft


## Two passes of a separable box blur (across, then down).
static func _blur(image: Image) -> void:
	var w: int = image.get_width()
	var h: int = image.get_height()
	for vertical: bool in [false, true]:
		var copy: Image = image.duplicate() as Image
		for y: int in h:
			for x: int in w:
				var sum: Color = Color(0, 0, 0, 0)
				var n: int = 0
				for d: int in range(-BLUR, BLUR + 1):
					var sx: int = x if vertical else clampi(x + d, 0, w - 1)
					var sy: int = clampi(y + d, 0, h - 1) if vertical else y
					sum += copy.get_pixel(sx, sy)
					n += 1
				image.set_pixel(x, y, sum / float(n))


static func _tone(image: Image, night: bool) -> void:
	for y: int in image.get_height():
		for x: int in image.get_width():
			var c: Color = image.get_pixel(x, y)
			var grey: float = c.get_luminance()
			var s: float = NIGHT_SATURATION if night else DAY_SATURATION
			var toned: Color = Color(lerpf(grey, c.r, s), lerpf(grey, c.g, s), lerpf(grey, c.b, s), c.a)
			if night:
				toned = Color(toned.r * NIGHT_BRIGHTNESS, toned.g * NIGHT_BRIGHTNESS, toned.b * NIGHT_BRIGHTNESS, toned.a)
			else:
				toned = toned.lerp(AppTheme.CREAM, DAY_CREAM)
				toned.a = c.a
			image.set_pixel(x, y, toned)
