class_name GardenBoard
extends RefCounted
## Garden Row's board: a square of soil patches, each empty or planted by the child or the fox.
## Whoever has `row` of their own in a line (across, down or slanting) has won.

const EMPTY: int = 0
const CHILD: int = 1
const FOX: int = 2
const _DIRECTIONS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(1, -1)]

var side: int = 3
var row: int = 3
var _cells: PackedByteArray = PackedByteArray()


func _init(board_side: int = 3, row_length: int = 3) -> void:
	side = maxi(1, board_side)
	row = clampi(row_length, 1, side)
	_cells.resize(side * side)


func inside(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < side and cell.y < side


func at(cell: Vector2i) -> int:
	return _cells[cell.y * side + cell.x] if inside(cell) else EMPTY


## Plants `who` in an empty patch on the board; false for a taken patch or one off the board.
func place(cell: Vector2i, who: int) -> bool:
	if not inside(cell) or at(cell) != EMPTY:
		return false
	_cells[cell.y * side + cell.x] = who
	return true


func clear(cell: Vector2i) -> void:
	if inside(cell):
		_cells[cell.y * side + cell.x] = EMPTY


func free_cells() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for y: int in side:
		for x: int in side:
			if _cells[y * side + x] == EMPTY:
				out.append(Vector2i(x, y))
	return out


func is_full() -> bool:
	return not _cells.has(EMPTY)


## Who has a row (CHILD or FOX), or EMPTY.
func winner() -> int:
	for y: int in side:
		for x: int in side:
			var who: int = _cells[y * side + x]
			if who != EMPTY and _row_from(Vector2i(x, y), who):
				return who
	return EMPTY


## The cells of the winning row, or an empty array.
func winning_cells() -> Array[Vector2i]:
	for y: int in side:
		for x: int in side:
			var start: Vector2i = Vector2i(x, y)
			var who: int = at(start)
			if who == EMPTY:
				continue
			for step: Vector2i in _DIRECTIONS:
				var cells: Array[Vector2i] = []
				for i: int in row:
					var cell: Vector2i = start + step * i
					if at(cell) != who or not inside(cell):
						break
					cells.append(cell)
				if cells.size() == row:
					return cells
	return []


## The empty patches where `who` would make a row right now. (On a board someone has already won,
## that row decides: every empty patch counts for its owner.)
func winning_moves(who: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	# Too few plants for one more to finish a row (most of the fox's looking ahead is at such boards).
	if _cells.count(who) < row - 1:
		return out
	var no_row_yet: bool = winner() == EMPTY
	for cell: Vector2i in free_cells():
		_cells[cell.y * side + cell.x] = who
		# With no row on the board, a new one must pass through this cell: no need to scan them all.
		if _row_through(cell, who) if no_row_yet else winner() == who:
			out.append(cell)
		_cells[cell.y * side + cell.x] = EMPTY
	return out


func copy() -> GardenBoard:
	var other: GardenBoard = GardenBoard.new(side, row)
	other._cells = _cells.duplicate()
	return other


func _row_from(start: Vector2i, who: int) -> bool:
	for step: Vector2i in _DIRECTIONS:
		var count: int = 0
		for i: int in row:
			var cell: Vector2i = start + step * i
			if not inside(cell) or at(cell) != who:
				break
			count += 1
		if count == row:
			return true
	return false


## Whether `who`, planted at `cell`, has a row that includes it (counting both ways along each line).
func _row_through(cell: Vector2i, who: int) -> bool:
	for step: Vector2i in _DIRECTIONS:
		var count: int = 1
		for way: int in [1, -1]:
			var x: int = cell.x + step.x * way
			var y: int = cell.y + step.y * way
			while x >= 0 and y >= 0 and x < side and y < side and _cells[y * side + x] == who:
				count += 1
				x += step.x * way
				y += step.y * way
		if count >= row:
			return true
	return false
