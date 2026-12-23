class_name LoadingStar
extends Control
## The app's star, on the cream between two pages when the next one takes a while (Juice.change_scene):
## it turns once, smiles, yawns and stretches, over and over. A short wait never shows it, and once shown
## it stays long enough to be seen. Add it to the cream cover and it fades out with it.
## Its pictures (made in OpenArt, see docs/art/art-asset-list.md) are loaded at start-up and kept.

const SHEET: String = "res://assets/art/ui/star_loading.webp"
const FRAMES: int = 44
## Once shown, the star stays at least this long (seconds).
const MIN_SHOWN: float = 0.6

const _FPS: float = 12.0
## The sheet: square cells, this many in a row.
const _CELL: float = 320.0
const _COLUMNS: int = 7
## How big a cell is drawn.
const _SIDE: float = 200.0
## The star's own middle in its cell (the centre of the circle through its points): it turns around this.
const _MIDDLE: Vector2 = Vector2(0.507, 0.595)
const _TURN_SECONDS: float = 1.2
const _APPEAR_SECONDS: float = 0.15

## The wait before the star appears (seconds). Tests change it.
static var show_after: float = 0.3

## Something is being waited for: only then does time count towards appearing.
var waiting: bool = false

var _sheet: Texture2D
var _waited: float = 0.0
var _shown_for: float = -1.0  # below 0: not shown


## The star, not showing yet; null when its pictures are missing.
static func create() -> LoadingStar:
	var sheet: Texture2D = Art.texture(SHEET)
	if sheet == null:
		return null
	var star: LoadingStar = LoadingStar.new()
	star._sheet = sheet
	star.mouse_filter = Control.MOUSE_FILTER_IGNORE
	star.process_mode = Node.PROCESS_MODE_ALWAYS
	star.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return star


func is_shown() -> bool:
	return _shown_for >= 0.0


## Waits until a star that is showing has been seen long enough. Returns at once when it isn't.
func settle() -> void:
	while is_shown() and _shown_for < MIN_SHOWN:
		await get_tree().process_frame


func _process(delta: float) -> void:
	if is_shown():
		_shown_for += delta
	elif waiting:
		_waited += delta
		if _waited >= show_after:
			_shown_for = 0.0
	if is_shown():
		queue_redraw()


func _draw() -> void:
	if not is_shown():
		return
	var at: float = fmod(_shown_for, _TURN_SECONDS + FRAMES / _FPS)
	var frame: int = 0
	var angle: float = 0.0
	if at < _TURN_SECONDS:
		# The turn: one still picture, changing to the smiling one while the face is upside down.
		var turned: float = smoothstep(0.0, 1.0, at / _TURN_SECONDS)
		angle = TAU * turned
		frame = FRAMES - 1 if turned < 0.5 else 0
	else:
		frame = mini(int((at - _TURN_SECONDS) * _FPS), FRAMES - 1)
	var cell: Rect2 = Rect2(Vector2(frame % _COLUMNS, frame / _COLUMNS) * _CELL, Vector2(_CELL, _CELL))
	draw_set_transform(size / 2.0, angle)
	draw_texture_rect_region(_sheet, Rect2(-_MIDDLE * _SIDE, Vector2(_SIDE, _SIDE)), cell,
		Color(1, 1, 1, clampf(_shown_for / _APPEAR_SECONDS, 0.0, 1.0)))
