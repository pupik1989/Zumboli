class_name GardenView
extends Control
## Garden Row's screen: Googi, the child's friendly opponent, and the garden (a square of soil patches
## with flowers and mushrooms). On a tall screen Googi stands above the garden, on a wide one beside
## it. Garden pictures from res://assets/art/garden_row/ when made, else Twemoji and drawn soil;
## Googi's from assets/art/guide/ (HintGuide). The game's code still calls the opponent "fox"
## (GardenFox, GardenBoard.FOX): only the picture and the words changed.

signal cell_tapped(cell: Vector2i)

const _ART_DIR: String = "res://assets/art/garden_row/"
## The hint glow around the patch that blocks a row.
const GLOW_COLOR: Color = AppTheme.GLOW
## Googi's animation for each of the opponent's moods, and its still picture without them.
const _GOOGI_CLIPS: Dictionary[String, String] = {"idle": MonsterClips.WAITING, "wave": MonsterClips.WAITING, "think": MonsterClips.PUZZLED, "cheer": MonsterClips.HAPPY}
const _GOOGI_MOODS: Dictionary[String, String] = {"idle": "pointing", "wave": "pointing", "think": "thinking", "cheer": "cheering"}

var board: GardenBoard
## The patch that glows as a hint, or (-1, -1).
var glow: Vector2i = Vector2i(-1, -1)
## The winning row, drawn with a ring.
var winning: Array[Vector2i] = []
## "idle", "think", "cheer" or "wave".
var fox_mood: String = "idle":
	set(mood):
		fox_mood = mood
		if _clips != null:
			_clips.play(_GOOGI_CLIPS.get(mood, MonsterClips.WAITING))
var interactive: bool = true

var _time: float = 0.0
## Each planted patch's planting time, for its little grow.
var _planted_at: Dictionary[Vector2i, float] = {}
var _flower: Texture2D
var _mushroom: Texture2D
var _patch: Texture2D
var _board_art: Texture2D
var _buddy: Dictionary[String, Texture2D] = {}
var _clips: MonsterClips = MonsterClips.of("googi")


func _init() -> void:
	layout_direction = Control.LAYOUT_DIRECTION_LTR
	_flower = _art("GR-flower", "1f33b")
	_mushroom = _art("GR-mushroom", "1f344")
	_patch = Art.texture(_ART_DIR + "GR-patch.png")
	_board_art = Art.texture(_ART_DIR + "GR-board.png")
	for mood: String in _GOOGI_MOODS:
		_buddy[mood] = Art.texture("res://assets/art/guide/googi_%s.png" % _GOOGI_MOODS[mood])


## Googi's picture for one of the opponent's moods ("idle", "think", "cheer", "wave"); null without it.
func buddy_texture(mood: String) -> Texture2D:
	return _buddy.get(mood, _buddy.get("idle"))


static func _art(name: String, emoji: String) -> Texture2D:
	var tex: Texture2D = Art.texture(_ART_DIR + name + ".png")
	return tex if tex != null else AvatarView.texture_for(emoji)


func _process(delta: float) -> void:
	_time += delta
	if _clips != null and is_visible_in_tree():
		_clips.step(delta)
	queue_redraw()


## Marks a patch as just planted (it grows in).
func planted(cell: Vector2i) -> void:
	_planted_at[cell] = _time


func _portrait() -> bool:
	return size.y >= size.x


## The garden's square, in this control's own coordinates.
func board_rect() -> Rect2:
	if _portrait():
		var fox_h: float = size.y * 0.2
		var side: float = minf(size.x * 0.94, size.y - fox_h - 12.0)
		return Rect2(Vector2((size.x - side) / 2.0, fox_h + (size.y - fox_h - side) / 2.0), Vector2(side, side))
	var fox_w: float = size.x * 0.22
	var side_w: float = minf(size.y * 0.96, size.x - fox_w * 2.0)
	return Rect2(Vector2((size.x - side_w) / 2.0, (size.y - side_w) / 2.0), Vector2(side_w, side_w))


func fox_rect() -> Rect2:
	var garden: Rect2 = board_rect()
	if _portrait():
		var h: float = garden.position.y - 6.0
		return Rect2(Vector2((size.x - h) / 2.0, 0.0), Vector2(h, h))
	var w: float = minf(garden.position.x - 12.0, size.y * 0.5)
	return Rect2(Vector2((garden.position.x - w) / 2.0, (size.y - w) / 2.0), Vector2(w, w))


func cell_rect(cell: Vector2i) -> Rect2:
	var garden: Rect2 = board_rect()
	# The painted bed has a thick wooden frame: plant only on the soil inside it.
	var pad: float = garden.size.x * (0.09 if _board_art != null else 0.04)
	var step: float = (garden.size.x - pad * 2.0) / float(board.side)
	return Rect2(garden.position + Vector2(pad, pad) + Vector2(cell) * step, Vector2(step, step))


func cell_at(point: Vector2) -> Vector2i:
	if board == null:
		return Vector2i(-1, -1)
	for y: int in board.side:
		for x: int in board.side:
			if cell_rect(Vector2i(x, y)).has_point(point):
				return Vector2i(x, y)
	return Vector2i(-1, -1)


func _gui_input(event: InputEvent) -> void:
	if not interactive or board == null:
		return
	var pressed: bool = (event is InputEventMouseButton and (event as InputEventMouseButton).pressed
		and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT) \
		or (event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed)
	if not pressed:
		return
	var cell: Vector2i = cell_at((event as InputEventMouseButton).position if event is InputEventMouseButton
		else (event as InputEventScreenTouch).position)
	if cell.x >= 0:
		accept_event()
		cell_tapped.emit(cell)


func _draw() -> void:
	if board == null:
		return
	var garden: Rect2 = board_rect()
	if _board_art != null:
		draw_texture_rect(_board_art, garden, false)
	else:
		draw_style_box(_rounded(Color(0.47, 0.72, 0.33), garden.size.x * 0.06), garden)
		draw_style_box(_rounded(Color(0.4, 0.64, 0.28), garden.size.x * 0.05), garden.grow(-garden.size.x * 0.015))
	for y: int in board.side:
		for x: int in board.side:
			_draw_cell(Vector2i(x, y))
	_draw_fox()


func _draw_cell(cell: Vector2i) -> void:
	var box: Rect2 = cell_rect(cell)
	var center: Vector2 = box.get_center()
	var r: float = box.size.x * 0.42
	if cell == glow:
		var pulse: float = 0.5 + 0.5 * sin(_time * 5.0)
		draw_circle(center, r * (1.14 + 0.08 * pulse), Color(GLOW_COLOR, 0.55 + 0.35 * pulse))
	if _patch != null:
		Art.draw_fit(self, _patch, center, box.size.x * 0.96)
	else:
		draw_circle(center, r, Color(0.55, 0.36, 0.2))
		draw_circle(center + Vector2(0, -r * 0.08), r * 0.86, Color(0.63, 0.43, 0.25))
	if cell == glow:
		var beat: float = 0.5 + 0.5 * sin(_time * 5.0)
		draw_arc(center, r * (0.98 + 0.06 * beat), 0.0, TAU, 40, Color(1.0, 0.82, 0.1), maxf(4.0, r * 0.16))
	if winning.has(cell):
		draw_arc(center, r * 1.02, 0.0, TAU, 40, Color(1.0, 0.85, 0.2), maxf(3.0, r * 0.12))
	var who: int = board.at(cell)
	if who == GardenBoard.EMPTY:
		return
	var grow: float = clampf((_time - float(_planted_at.get(cell, -10.0))) / 0.35, 0.0, 1.0)
	var scale: float = (1.0 + 0.15 * sin(grow * PI)) * maxf(grow, 0.05)
	if winning.has(cell):
		scale *= 1.0 + 0.06 * sin(_time * 6.0)
	Art.draw_fit(self, _flower if who == GardenBoard.CHILD else _mushroom, center, box.size.x * 0.78 * scale)


func _draw_fox() -> void:
	var box: Rect2 = fox_rect()
	if box.size.x < 8.0:
		return
	var center: Vector2 = box.get_center()
	if _clips != null:
		Art.draw_fit(self, _clips.picture, center, box.size.x)
		return
	var tex: Texture2D = buddy_texture(fox_mood)
	if tex == null:
		return
	var turn: float = 0.0
	var scale: float = 1.0
	match fox_mood:
		"think":
			turn = sin(_time * 3.0) * 0.08
			center.y -= absf(sin(_time * 4.0)) * box.size.y * 0.03
		"cheer":
			scale = 1.0 + 0.08 * absf(sin(_time * 7.0))
			center.y -= absf(sin(_time * 7.0)) * box.size.y * 0.06
		_:
			center.y -= absf(sin(_time * 1.6)) * box.size.y * 0.015
	draw_set_transform(center, turn, Vector2(scale, scale))
	Art.draw_fit(self, tex, Vector2.ZERO, box.size.x * 0.9)
	draw_set_transform(Vector2.ZERO)


static func _rounded(color: Color, radius: float) -> StyleBoxFlat:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = color
	box.set_corner_radius_all(int(radius))
	return box
