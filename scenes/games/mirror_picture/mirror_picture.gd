extends RoundGame
## Mirror Picture (symmetry, seeing space): a grid is split by a mirror line. Some squares on the
## left are coloured; colour the squares on the right so the picture is mirrored, as in a mirror.
## A right square fills in; a wrong one gives a little wobble. A picture is one trial: it counts as
## right without a wrong tap. After two wrong taps one right square glows.
## Level fields: "rows", "half" (columns on each side), "cells" (coloured squares on the left).

const _GAP: float = 10.0
## A square's rounded corners and the lip along its bottom, as parts of its side.
const _CORNER: float = 0.2
const _LIP: float = 0.07

var _cells: Array[PictureCard] = []
var _color: Color = Color.WHITE
var _rows: int = 2
var _half: int = 1
var _targets: Array[int] = []
var _left: int = 0
var _line: MirrorLine


## The mirror line down the middle of the grid: a round-ended line in the area's colour, edged in cream.
class MirrorLine extends Control:
	const WIDTH: float = 12.0
	const EDGE: float = 5.0

	var color: Color = AppTheme.INK

	func _init() -> void:
		layout_direction = Control.LAYOUT_DIRECTION_LTR
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		_bar(WIDTH + EDGE * 2.0, 0.0, AppTheme.CREAM)
		_bar(WIDTH, EDGE, color)

	func _bar(width: float, inset: float, bar_color: Color) -> void:
		var bar: StyleBoxFlat = StyleBoxFlat.new()
		bar.bg_color = bar_color
		bar.set_corner_radius_all(int(width / 2.0))
		draw_style_box(bar, Rect2((size.x - width) / 2.0, inset, width, size.y - inset * 2.0))


## A square, empty or filled, is the same flat rounded tile on a darker lip: cream when empty, the
## round's colour when filled. The card's own box is not drawn (its colour is clear).
func _tile(canvas: CanvasItem, _rect: Rect2) -> void:
	var card: PictureCard = canvas as PictureCard
	if card == null:
		return
	var tile: StyleBoxFlat = StyleBoxFlat.new()
	tile.bg_color = _color if _is_filled(card) else AppTheme.CREAM
	tile.border_color = tile.bg_color.darkened(0.25 if _is_filled(card) else 0.14)
	tile.border_width_bottom = maxi(3, roundi(card.size.x * _LIP))
	tile.set_corner_radius_all(int(card.size.x * _CORNER))
	canvas.draw_style_box(tile, Rect2(Vector2.ZERO, card.size).grow(-2.0))


static func _is_filled(card: PictureCard) -> bool:
	return bool(card.get_meta("filled", false))


func _rule_text() -> String:
	return Loc.t("Make the other side the same, like a mirror!")


func _begin_trial(params: Dictionary) -> void:
	_build(int(params["rows"]), int(params["half"]), int(params["cells"]), true)
	prompt_label.text = Loc.t("Like a mirror!")


func _build(rows: int, half: int, count: int, interactive: bool) -> void:
	_clear_field()
	_cells.clear()
	_targets.clear()
	_rows = rows
	_half = half
	var names: Array = ShapePainter.COLORS.keys()
	_color = ShapePainter.COLORS[str(names[_rng.randi() % names.size()])]
	var columns: int = half * 2
	var side: float = minf((field.size.x - _GAP * float(columns - 1) - 40.0) / float(columns), (field.size.y - _GAP * float(rows - 1)) / float(rows))
	side = minf(side, 150.0)
	var total: Vector2 = Vector2(side * columns + _GAP * (columns - 1) + 40.0, side * rows + _GAP * (rows - 1))
	var origin: Vector2 = (field.size - total) / 2.0
	var left_cells: Array = []
	for row: int in rows:
		for col: int in half:
			left_cells.append(row * columns + col)
	PicturePool.shuffle(_rng, left_cells)
	var filled: Array = left_cells.slice(0, count)
	for row: int in rows:
		for col: int in columns:
			var index: int = row * columns + col
			var x: float = origin.x + col * (side + _GAP) + (40.0 if col >= half else 0.0)
			var card: PictureCard = PictureCard.new().setup("", Vector2(side, side))
			card.position = Vector2(x, origin.y + row * (side + _GAP))
			card.value = index
			card.face_color = Color(0, 0, 0, 0)
			card.set_meta("filled", filled.has(index))
			card.painter = _tile
			card.tappable = interactive and col >= half
			card.pressed.connect(_on_cell)
			field.add_child(card)
			_cells.append(card)
	for index: Variant in filled:
		_targets.append(_mirror_of(int(index)))
	_left = _targets.size()
	_line = MirrorLine.new()
	_line.color = area_color()
	_line.size = Vector2(40.0, total.y + 30.0)
	# Halfway across the space between the two halves (one gap plus the 40 px mirror strip).
	var middle: float = origin.x + half * (side + _GAP) - _GAP + (_GAP + 40.0) / 2.0
	_line.position = Vector2(middle - _line.size.x / 2.0, origin.y - 15.0)
	field.add_child(_line)


func _mirror_of(index: int) -> int:
	var columns: int = _half * 2
	var row: int = index / columns
	var col: int = index % columns
	return row * columns + (columns - 1 - col)


func _on_cell(card: PictureCard) -> void:
	if not is_playing() or _is_filled(card):
		return
	if _targets.has(int(card.value)):
		_fill(card)
		_play_note(_targets.size() - _left)
		if _left == 0:
			_settle()
			_play_fx(_tones.success_chime())
			for cell: PictureCard in _cells:
				cell.pop()
			await _wait(0.7)
			_answer_settled()
		return
	var hint: bool = _wrong_try("notMirrored")
	card.wobble()
	_play_fx(_tones.try_again())
	if hint:
		for cell: PictureCard in _cells:
			if _targets.has(int(cell.value)) and not _is_filled(cell):
				cell.glowing = true
				_guide_point(cell.get_global_rect(), 160.0, true)
				break


func _fill(card: PictureCard) -> void:
	_guide_leave()
	card.set_meta("filled", true)
	card.glowing = false
	card.tappable = false
	card.queue_redraw()
	card.pop()
	_left -= 1


func _run_demo() -> void:
	prompt_label.text = Loc.t("Like a mirror!")
	_say(Loc.t("Colour the other side the same, like a mirror!"))
	_build(2, 2, 2, false)
	await _demo_wait(0.8)
	for target: int in _targets:
		var card: PictureCard = _cells[target]
		await _pointer.tap_at(_center_in_self(card))
		_fill(card)
		_play_note(_left)
		await _demo_wait(0.3)
	_play_fx(_tones.success_chime())
	await _demo_wait(0.8)
	_clear_field()
