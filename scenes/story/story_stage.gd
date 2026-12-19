class_name StoryStage
extends Control
## One story scene, drawn and animated in code: a painted background ("cover", with a slow camera),
## layered characters that come in and then move gently, and drifting particles.
## Missing art: the scene's tint gradient, and each character's emoji (StoryCatalog).

## How long a layer takes to come in (after its own delay).
const ENTER_SECONDS: float = 0.65
const _PARTICLES: int = 30
const _CAMERA_SECONDS: float = 15.0
const _SHADOW: Color = Color(0, 0, 0, 0.16)

var _time: float = 0.0
var _background: Texture2D
var _tint: Array[Color] = [Color(0.75, 0.88, 0.96), Color(0.7, 0.85, 0.62)]
var _fx: String = ""
var _avatar_code: String = ""
## Each: {"tex", "at", "size", "enter", "idle", "delay", "flip", "avatar"}; or, to sit on a place in the
## painting, "spot" (0..1 of the background picture) and "span" (its width, as a share of the picture's).
## "shadow" overrides whether a ground shadow is drawn.
var _layers: Array[Dictionary] = []
## Each: {"pos" (0..1), "speed", "phase", "size", "color"}.
var _particles: Array[Dictionary] = []


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true


func setup(story_id: String, index: int, avatar_code: String) -> void:
	var scene: Dictionary = StoryCatalog.scene(story_id, index)
	_avatar_code = avatar_code
	_background = Art.texture(StoryCatalog.art(story_id, str(scene.get("bg", ""))))
	var tint: Array = scene.get("tint", [])
	if tint.size() == 2:
		_tint = [tint[0], tint[1]]
	_fx = str(scene.get("fx", ""))
	_layers.clear()
	for raw: Dictionary in scene.get("layers", []):
		var layer: Dictionary = raw.duplicate()
		layer["avatar"] = bool(raw.get("avatar", false))
		layer["tex"] = _layer_texture(story_id, raw, avatar_code)
		_layers.append(layer)
	_make_particles()
	_time = 0.0
	queue_redraw()


func has_background() -> bool:
	return _background != null


## The picture each layer draws (its art, else its emoji; the child's picture for the avatar).
func layer_textures() -> Array[Texture2D]:
	var textures: Array[Texture2D] = []
	for layer: Dictionary in _layers:
		textures.append(layer["tex"])
	return textures


## True once every layer has come in.
## Where the background picture is drawn now (it covers the stage and moves with the slow camera).
## Without art: the whole stage.
func background_rect() -> Rect2:
	if _background == null:
		return Rect2(Vector2.ZERO, size)
	var camera: float = clampf(_time / _CAMERA_SECONDS, 0.0, 1.0)
	var tex_size: Vector2 = _background.get_size()
	var drawn: Vector2 = tex_size * maxf(size.x / tex_size.x, size.y / tex_size.y) * lerpf(1.0, 1.06, camera)
	var drift: float = lerpf(-0.01, 0.01, camera) * size.x
	return Rect2((size - drawn) / 2.0 + Vector2(drift, 0), drawn)


## Layer index's resting centre on the stage.
func layer_base(index: int) -> Vector2:
	return _base_and_side(_layers[index])[0]


## Layer index's picture size (the side of its square).
func layer_side(index: int) -> float:
	return _base_and_side(_layers[index])[1]


func _base_and_side(layer: Dictionary) -> Array:
	if layer.has("spot"):
		var art: Rect2 = background_rect()
		var spot: Vector2 = layer["spot"]
		return [art.position + spot * art.size, float(layer.get("span", 0.3)) * art.size.x]
	var at: Vector2 = layer.get("at", Vector2(0.5, 0.5))
	return [Vector2(at.x * size.x, at.y * size.y), float(layer.get("size", 0.25)) * minf(size.x, size.y)]


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


static func _layer_texture(story_id: String, layer: Dictionary, avatar_code: String) -> Texture2D:
	if layer.get("avatar", false):
		return AvatarView.texture_for(avatar_code)
	var tex: Texture2D = Art.texture(StoryCatalog.art(story_id, str(layer.get("art", ""))))
	if tex == null:
		tex = AvatarView.texture_for(str(layer.get("emoji", "")))
	return tex


func _make_particles() -> void:
	_particles.clear()
	if _fx.is_empty():
		return
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash(_fx)
	var colors: Array[Color] = _fx_colors()
	for i: int in _PARTICLES:
		_particles.append({
			"pos": Vector2(rng.randf(), rng.randf()),
			"speed": rng.randf_range(0.6, 1.4),
			"phase": rng.randf() * TAU,
			"size": rng.randf_range(0.6, 1.3),
			"color": colors[i % colors.size()],
		})


func _fx_colors() -> Array[Color]:
	match _fx:
		"leaves":
			return [Color(0.93, 0.55, 0.2), Color(0.95, 0.75, 0.25), Color(0.8, 0.35, 0.2)]
		"snow":
			return [Color(1, 1, 1, 0.9)]
		"bubbles":
			return [Color(1, 1, 1, 0.55)]
		"confetti":
			return [Color(0.95, 0.4, 0.45), Color(0.98, 0.8, 0.3), Color(0.4, 0.75, 0.95), Color(0.55, 0.85, 0.5),
				Color(0.8, 0.55, 0.9)]
	return [Color(1.0, 0.93, 0.6), Color(1, 1, 1)]


func _draw() -> void:
	_draw_background()
	for layer: Dictionary in _layers:
		_draw_layer(layer)
	_draw_particles()


func _draw_background() -> void:
	var camera: float = clampf(_time / _CAMERA_SECONDS, 0.0, 1.0)
	if _background != null:
		draw_texture_rect(_background, background_rect(), false)
		return
	# The stand-in: the scene's two colours, with a soft hill.
	draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(size.x, 0), size, Vector2(0, size.y)]),
		PackedColorArray([_tint[0], _tint[0], _tint[1], _tint[1]]))
	var hill: Color = _tint[1].lightened(0.12)
	hill.a = 0.55
	_draw_ellipse(Vector2(size.x * 0.5, size.y * (0.86 - 0.01 * camera)), Vector2(size.x * 0.9, size.y * 0.2), hill)


func _draw_layer(layer: Dictionary) -> void:
	var tex: Texture2D = layer["tex"]
	if tex == null:
		return
	var placed: Array = _base_and_side(layer)
	var base: Vector2 = placed[0]
	var side: float = placed[1]
	var local: float = _time - float(layer.get("delay", 0.0))
	if local < 0.0:
		return
	var e: float = clampf(local / ENTER_SECONDS, 0.0, 1.0)
	var pos: Vector2 = base
	var turn: float = 0.0
	var scale: float = 1.0
	var alpha: float = 1.0
	match str(layer.get("enter", "fade")):
		"hop_left", "hop_right":
			var from_x: float = -side if str(layer["enter"]) == "hop_left" else size.x + side
			var k: float = ease(e, -1.8)
			pos.x = lerpf(from_x, base.x, k)
			pos.y = base.y - absf(sin(k * PI * 2.0)) * side * 0.18 * (1.0 - k)
		"drop":
			pos.y = lerpf(-side, base.y, _back_out(e))
		"rise":
			pos.y = lerpf(size.y + side, base.y, ease(e, 0.4))
		"grow":
			scale = _back_out(e)
		_:
			alpha = e
	var idle: float = local - ENTER_SECONDS
	if idle > 0.0:
		match str(layer.get("idle", "none")):
			"bob":
				pos.y -= absf(sin(idle * 2.4)) * side * 0.04
			"sway":
				turn = sin(idle * 1.6) * 0.07
			"wave":
				turn = sin(idle * 3.2) * 0.06
				scale *= 1.0 + sin(idle * 6.4) * 0.015
			"twinkle":
				scale *= 1.0 + sin(idle * 3.0) * 0.05
				alpha *= 0.82 + 0.18 * sin(idle * 4.0)
	if bool(layer.get("shadow", base.y > size.y * 0.45)) and scale > 0.05:
		var ground: Vector2 = Vector2(pos.x, base.y + side * 0.46)
		var lift: float = clampf((base.y - pos.y) / side, 0.0, 1.0)
		_draw_ellipse(ground, Vector2(side * 0.62, side * 0.12) * (1.0 - lift * 0.5) * scale,
			Color(_SHADOW, _SHADOW.a * alpha))
	var flip: float = -1.0 if layer.get("flip", false) else 1.0
	draw_set_transform(pos, turn, Vector2(scale * flip, scale))
	if layer["avatar"]:
		_draw_badge(tex, side, alpha)
	else:
		Art.draw_fit(self, tex, Vector2.ZERO, side, Color(1, 1, 1, alpha))
	draw_set_transform(Vector2.ZERO)


## The child's picture as on the path: a round badge with a gold ring.
func _draw_badge(tex: Texture2D, side: float, alpha: float) -> void:
	var radius: float = side * 0.5
	draw_circle(Vector2.ZERO, radius, Color(1.0, 0.82, 0.25, alpha))
	draw_circle(Vector2.ZERO, radius * 0.9, Color(1, 1, 1, 0.95 * alpha))
	if AvatarView.has_art(_avatar_code):
		Art.draw_fit(self, tex, Vector2.ZERO, radius * 1.62, Color(1, 1, 1, alpha))
	else:
		Art.draw_fit(self, tex, Vector2.ZERO, radius * 1.25, Color(1, 1, 1, alpha))


func _draw_particles() -> void:
	var unit: float = minf(size.x, size.y) * 0.012
	for p: Dictionary in _particles:
		var start: Vector2 = p["pos"]
		var speed: float = p["speed"]
		var phase: float = p["phase"]
		var r: float = unit * float(p["size"])
		var color: Color = p["color"]
		var at: Vector2
		match _fx:
			"leaves", "snow", "confetti":
				var fall: float = fposmod(start.y + _time * 0.06 * speed, 1.1) - 0.05
				at = Vector2((start.x + sin(_time * speed + phase) * 0.03) * size.x, fall * size.y)
			"bubbles":
				var up: float = 1.05 - fposmod(start.y + _time * 0.05 * speed, 1.1)
				at = Vector2((start.x + sin(_time * 1.5 + phase) * 0.015) * size.x, up * size.y)
			_:
				at = Vector2(start.x * size.x, start.y * size.y * 0.75)
		match _fx:
			"leaves":
				draw_set_transform(at, _time * speed + phase, Vector2(1.0, 0.55))
				draw_circle(Vector2.ZERO, r * 1.4, color)
				draw_set_transform(Vector2.ZERO)
			"confetti":
				draw_set_transform(at, _time * 2.0 * speed + phase)
				draw_rect(Rect2(-r, -r * 0.5, r * 2.0, r), color)
				draw_set_transform(Vector2.ZERO)
			"bubbles":
				draw_arc(at, r * 1.6, 0.0, TAU, 20, color, maxf(1.5, r * 0.3))
			"snow":
				draw_circle(at, r * 0.9, color)
			_:
				var glow: float = 0.5 + 0.5 * sin(_time * 3.0 * speed + phase)
				_draw_sparkle(at, r * (0.8 + glow), Color(color, 0.35 + 0.6 * glow))


func _draw_sparkle(at: Vector2, r: float, color: Color) -> void:
	var points: PackedVector2Array = PackedVector2Array()
	for i: int in 8:
		var angle: float = i * PI / 4.0
		points.append(at + Vector2.from_angle(angle) * (r if i % 2 == 0 else r * 0.28))
	draw_colored_polygon(points, color)


func _draw_ellipse(center: Vector2, radii: Vector2, color: Color) -> void:
	var points: PackedVector2Array = PackedVector2Array()
	for i: int in 32:
		var angle: float = TAU * i / 32.0
		points.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
	draw_colored_polygon(points, color)


static func _back_out(t: float) -> float:
	var c: float = 1.4
	var u: float = t - 1.0
	return 1.0 + (c + 1.0) * u * u * u + c * u * u
