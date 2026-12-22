class_name PathPieces
extends RefCounted
## What stands beside and over the Adventure path's trail, drawn the same on the child's painted path
## (PathView) and on the parent's small one (SmallPath): visitors, land signs, treasures, the start
## flag and the mist at the far end. It knows no layout: the caller says where the stops are.
## Drawn from the painted art in assets/art/path/ (docs/art/art-asset-list.md group D).

## Where the blank board sits on the sign picture (0..1 of its size).
const _SIGN_BOARD_CENTER: Vector2 = Vector2(0.5, 0.4)
const _SIGN_WIDTH: float = 260.0


## Draws everything beside the trail onto `canvas` (under the stops): `stops` are the places of stop
## `first` and the ones after it, `width` the path's width, `scale` how big things are (1 = the
## child's path), and `time` moves them.
static func draw_beside_trail(canvas: CanvasItem, path: Adventure, first: int, stops: PackedVector2Array,
		width: float, scale: float, time: float) -> void:
	_draw_visitors(canvas, first, stops, width, scale, time)
	_draw_land_signs(canvas, first, stops, width, scale)
	for i: int in stops.size():
		if Adventure.is_treasure(first + i):
			_draw_treasure(canvas, first + i, path.stop_state(first + i), stops[i], width, scale, time)
	if first == 0:
		draw_art(canvas, "D-24_start_flag", stops[0] + Vector2(0, 120.0 * scale), 100.0 * scale)


## Soft mist over the far end of the trail, from the `last_stop` shown up (over the stops): the path
## goes on, but what is there is a surprise.
static func draw_mist(canvas: CanvasItem, last_stop: Vector2, width: float, scale: float) -> void:
	# The picture is thick at the top and fades out at the bottom.
	var bottom: float = last_stop.y + PathScenery.STOP_SPACING * scale * 1.2
	var height: float = maxf(bottom, width * 0.4)
	canvas.draw_texture_rect(Art.path_art("D-80_mist"), Rect2(Vector2(0, bottom - height), Vector2(width, height)), false)


## The painted picture `id`, fitted in a square of `picture_size`.
static func draw_art(canvas: CanvasItem, id: String, center: Vector2, picture_size: float, alpha: float = 1.0) -> void:
	Art.draw_fit(canvas, Art.path_art(id), center, picture_size, Color(1, 1, 1, alpha))


## A game's picture (GameCatalog "icon"), fitted in a square of `picture_size`.
static func draw_icon(canvas: CanvasItem, code: String, center: Vector2, picture_size: float, alpha: float = 1.0) -> void:
	Art.draw_fit(canvas, AvatarView.texture_for(code), center, picture_size, Color(1, 1, 1, alpha))


## Now-and-then visitors over the path, by land: a bird flying across (meadow, forest), leaves
## drifting down (forest), a fish leaping (beach), a shooting star (space). Each stop has its own
## timing, so they never all move at once.
static func _draw_visitors(canvas: CanvasItem, first: int, stops: PackedVector2Array, width: float, scale: float, time: float) -> void:
	var spacing: float = PathScenery.STOP_SPACING * scale
	for i: int in stops.size():
		var step: int = first + i
		var land: String = str(PathScenery.land_at(step)["name"])
		var base: Vector2 = stops[i]
		var t: float = time + float(step) * 2.7
		if (land == "Meadow" or land == "Forest") and step % 2 == 0:
			var cycle: float = fmod(t, 11.0) / 4.5
			if cycle < 1.0:
				var at: Vector2 = Vector2(lerpf(-0.1, 1.1, cycle) * width, base.y - spacing * 0.35 + sin(t * 3.0) * 10.0 * scale)
				var flap: float = 0.75 + 0.25 * sin(t * 14.0)
				canvas.draw_set_transform(at, sin(t * 3.0) * 0.08, Vector2(1.0, flap))
				Art.draw_fit(canvas, Art.path_art("D-90_bird"), Vector2.ZERO, 70.0 * scale)
				canvas.draw_set_transform_matrix(Transform2D.IDENTITY)
		if land == "Forest":
			for k: int in 2:
				var fall: float = fmod(t * 0.12 + float(k) * 0.5, 1.0)
				var x: float = width * (0.15 + 0.7 * fmod(float(step) * 0.37 + float(k) * 0.45, 1.0)) + sin(fall * 9.0) * 26.0 * scale
				var at: Vector2 = Vector2(x, base.y - spacing * 0.5 + fall * spacing)
				canvas.draw_set_transform(at, fall * 7.0 + k, Vector2.ONE)
				Art.draw_fit(canvas, Art.path_art("D-91_leaf"), Vector2.ZERO, 40.0 * scale, Color(1, 1, 1, sin(fall * PI)))
				canvas.draw_set_transform_matrix(Transform2D.IDENTITY)
		if land == "Beach":
			var jump: float = fmod(t, 6.0) / 1.2
			if jump < 1.0:
				var side: float = -1.0 if step % 2 == 0 else 1.0
				var x: float = clampf(base.x + side * 190.0 * scale, 50.0 * scale, width - 50.0 * scale)
				var at: Vector2 = Vector2(x + (jump - 0.5) * 80.0 * scale, base.y + spacing * 0.25 - sin(jump * PI) * 90.0 * scale)
				canvas.draw_set_transform(at, (jump - 0.5) * 1.6, Vector2(side * -1.0, 1.0))
				Art.draw_fit(canvas, Art.path_art("D-92_fish_jump"), Vector2.ZERO, 70.0 * scale)
				canvas.draw_set_transform_matrix(Transform2D.IDENTITY)
		if land == "Space":
			var streak: float = fmod(t, 8.0) / 1.4
			if streak < 1.0:
				var start: Vector2 = Vector2(width * 0.85, base.y - spacing * 0.45)
				var at: Vector2 = start + Vector2(-0.6 * width, 0.3 * spacing) * streak
				canvas.draw_set_transform(at, -0.45, Vector2.ONE)
				Art.draw_fit(canvas, Art.path_art("D-93_shooting_star"), Vector2.ZERO, 150.0 * scale,
					Color(1, 1, 1, sin(streak * PI)))
				canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


## A wooden sign with the land's picture where a land starts.
static func _draw_land_signs(canvas: CanvasItem, first: int, stops: PackedVector2Array, width: float, scale: float) -> void:
	var sign_tex: Texture2D = Art.path_art("D-40_sign")
	for i: int in stops.size():
		var step: int = first + i
		if step % PathScenery.LAND_LENGTH != 0:
			continue
		var land: Dictionary = PathScenery.land_at(step)
		var point: Vector2 = stops[i]
		var side: float = -1.0 if point.x > width * 0.5 else 1.0
		var center: Vector2 = point + Vector2(side * 190.0 * scale, -70.0 * scale)
		Art.draw_anchored(canvas, sign_tex, center, _SIGN_BOARD_CENTER, _SIGN_WIDTH * scale)
		# Only the land's picture on the sign (no name: the children can't read yet).
		var icon: String = str(land["icon"])
		var picture: Texture2D = Art.path_art(icon) if not icon.is_empty() else AvatarView.texture_for(str(land["icon_code"]))
		Art.draw_fit(canvas, picture, center, 84.0 * scale)


static func _draw_treasure(canvas: CanvasItem, step: int, state: Adventure.StopState, point: Vector2, width: float, scale: float, time: float) -> void:
	var side: float = 1.0 if point.x < width * 0.5 else -1.0
	var center: Vector2 = point + Vector2(side * 135.0 * scale, 10.0 * scale)
	match state:
		Adventure.StopState.PLAYED, Adventure.StopState.SKIPPED:
			# Found: open and glowing, with a few sparkles going round.
			draw_art(canvas, "D-31_treasure_open", center, 112.0 * scale)
			for i: int in 3:
				var angle: float = time * 0.8 + i * TAU / 3.0
				draw_art(canvas, "D-32_sparkle", center + Vector2(cos(angle), sin(angle)) * 66.0 * scale, 40.0 * scale)
		Adventure.StopState.CURRENT, Adventure.StopState.COMING_UP, Adventure.StopState.LOCKED:
			var bob: float = sin(time * 2.0 + step) * 5.0 * scale
			var alpha: float = 0.6 if state == Adventure.StopState.LOCKED else 1.0
			draw_art(canvas, "D-30_treasure_closed", center + Vector2(0, bob), 112.0 * scale, alpha)
