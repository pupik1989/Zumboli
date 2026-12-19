class_name GardenFox
extends RefCounted
## The friendly fox's moves in Garden Row. Its skill grows with the level:
## 1 plays at random, 2 also takes a row it can make, 3 also blocks the child's row, 4 also makes two
## threats at once, 5 also looks two moves ahead (it avoids moves that let the child make two threats).
## At every skill it misses a key move (a row to make or block, two threats) 1 time in 5, so the
## child can always win.

const MISS_CHANCE: float = 0.2
## How often it looks for two threats at once (skill 4, skill 5): a strong move, so not every time.
const _BUILD_CHANCE: float = 0.6
const _FORK_CHANCE: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.45, 0.6]
const _SKILL_FOR_LEVEL: Array[int] = [1, 2, 3, 3, 4, 4, 5]


static func skill_for(level: int) -> int:
	return _SKILL_FOR_LEVEL[clampi(level, 1, _SKILL_FOR_LEVEL.size()) - 1]


func choose(board: GardenBoard, skill: int, rng: RandomNumberGenerator) -> Vector2i:
	var free: Array[Vector2i] = board.free_cells()
	if free.is_empty():
		return Vector2i(-1, -1)
	if skill <= 1:
		return free[rng.randi() % free.size()]
	# Each key move (a row to make, a row to block, two threats) is missed now and then: the
	# missed patch is then left alone, so the slip is real.
	var missed: Array[Vector2i] = []
	var own_wins: Array[Vector2i] = board.winning_moves(GardenBoard.FOX)
	if not own_wins.is_empty():
		if rng.randf() >= MISS_CHANCE:
			return own_wins[rng.randi() % own_wins.size()]
		missed.append_array(own_wins)
	if skill >= 3:
		var blocks: Array[Vector2i] = board.winning_moves(GardenBoard.CHILD)
		if not blocks.is_empty():
			if rng.randf() >= MISS_CHANCE:
				return blocks[rng.randi() % blocks.size()]
			missed.append_array(blocks)
	var choices: Array[Vector2i] = []
	for cell: Vector2i in free:
		if not missed.has(cell):
			choices.append(cell)
	if choices.is_empty():
		choices = free
	if skill >= 4 and missed.is_empty():
		var forks: Array[Vector2i] = _forks(board, GardenBoard.FOX, choices)
		if not forks.is_empty() and rng.randf() < _FORK_CHANCE[mini(skill, 5)]:
			return forks[rng.randi() % forks.size()]
	if skill >= 5 and missed.is_empty():
		# Leave the child no move that makes two threats at once.
		var safe: Array[Vector2i] = []
		for cell: Vector2i in choices:
			var after: GardenBoard = board.copy()
			after.place(cell, GardenBoard.FOX)
			if after.winning_moves(GardenBoard.FOX).is_empty() and not _forks(after, GardenBoard.CHILD, after.free_cells()).is_empty():
				continue
			safe.append(cell)
		if not safe.is_empty():
			choices = safe
	# Below skill 4 it plants anywhere; from 4 it usually builds on its own plants.
	if skill < 4 or rng.randf() >= _BUILD_CHANCE:
		return choices[rng.randi() % choices.size()]
	return _nicest(board, choices, rng)


## Cells after which `who` would have two or more rows to make.
func _forks(board: GardenBoard, who: int, cells: Array[Vector2i]) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for cell: Vector2i in cells:
		var after: GardenBoard = board.copy()
		after.place(cell, who)
		if after.winning_moves(who).size() >= 2:
			out.append(cell)
	return out


## The centre if free, else a cell next to the fox's own plants, else any.
func _nicest(board: GardenBoard, cells: Array[Vector2i], rng: RandomNumberGenerator) -> Vector2i:
	var middle: Vector2i = Vector2i(board.side / 2, board.side / 2)
	if cells.has(middle):
		return middle
	var near: Array[Vector2i] = []
	for cell: Vector2i in cells:
		for dy: int in range(-1, 2):
			for dx: int in range(-1, 2):
				if board.at(cell + Vector2i(dx, dy)) == GardenBoard.FOX and board.inside(cell + Vector2i(dx, dy)):
					near.append(cell)
	if not near.is_empty():
		return near[rng.randi() % near.size()]
	return cells[rng.randi() % cells.size()]
