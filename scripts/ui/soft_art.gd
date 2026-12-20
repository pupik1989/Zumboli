class_name SoftArt
extends RefCounted
## Soft, still copies of the painted game backgrounds (the calm storybook look): small, blurred, less
## colourful and lifted toward cream, so the setting stays quiet behind the play pieces. Each copy
## is made once per picture and kept: drawn stretched with linear filtering, the small size is the
## blur. Space keeps its night (night = true): dimmed and a little greyer, with no cream.
## Draw with Art.draw_cover(canvas, SoftArt.background(path, size), size).

## The copy's longer side, in pixels.
const SIDE: float = 192.0
## The blur: the picture is shrunk to this longer side, then smoothly enlarged to SIDE. Both steps
## are the engine's own resizing (fast); only the tiny copy is toned pixel by pixel.
const BLUR_SIDE: float = 40.0
const DAY_SATURATION: float = 0.55
const DAY_CREAM: float = 0.45
const NIGHT_SATURATION: float = 0.7
const NIGHT_BRIGHTNESS: float = 0.85

static var _cache: Dictionary[String, Texture2D] = {}


## Forgets every soft copy (they are made again when next asked for).
static func clear_cache() -> void:
	_cache.clear()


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
	if image.is_compressed():
		return null  # can't be read here: the caller draws its fallback
	image.convert(Image.FORMAT_RGBA8)
	var aspect: float = float(image.get_width()) / float(image.get_height())
	image.generate_mipmaps()  # so the big shrink averages every pixel, not a speckled few
	image.resize(_fit(BLUR_SIDE, aspect).x, _fit(BLUR_SIDE, aspect).y, Image.INTERPOLATE_TRILINEAR)
	image.clear_mipmaps()
	_tone(image, night)
	image.resize(_fit(SIDE, aspect).x, _fit(SIDE, aspect).y, Image.INTERPOLATE_CUBIC)
	var soft: ImageTexture = ImageTexture.create_from_image(image)
	_cache[key] = soft
	return soft


## A size with `side` as its longer side and the shape `aspect` (width / height).
static func _fit(side: float, aspect: float) -> Vector2i:
	if aspect >= 1.0:
		return Vector2i(roundi(side), maxi(1, roundi(side / aspect)))
	return Vector2i(maxi(1, roundi(side * aspect)), roundi(side))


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
