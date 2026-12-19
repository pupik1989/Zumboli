extends RefCounted
## Garden Row's rules: rows on the board, and the fox's skill steps (it stays beatable).

var failures: Array[String] = []


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func _board(side: int, row: int, child: Array, fox: Array) -> GardenBoard:
	var board: GardenBoard = GardenBoard.new(side, row)
	for cell: Vector2i in child:
		board.place(cell, GardenBoard.CHILD)
	for cell: Vector2i in fox:
		board.place(cell, GardenBoard.FOX)
	return board


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


func test_rows_found() -> void:
	check(_board(3, 3, [Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)], []).winner() == GardenBoard.CHILD, "across")
	check(_board(3, 3, [Vector2i(2, 0), Vector2i(2, 1), Vector2i(2, 2)], []).winner() == GardenBoard.CHILD, "down")
	check(_board(3, 3, [Vector2i(0, 0), Vector2i(1, 1), Vector2i(2, 2)], []).winner() == GardenBoard.CHILD, "slant")
	check(_board(3, 3, [Vector2i(2, 0), Vector2i(1, 1), Vector2i(0, 2)], []).winner() == GardenBoard.CHILD, "other slant")
	check(_board(5, 4, [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0)], []).winner() == GardenBoard.EMPTY, "3 is not a row of 4")
	check(_board(5, 4, [Vector2i(1, 1), Vector2i(2, 2), Vector2i(3, 3), Vector2i(4, 4)], []).winner() == GardenBoard.CHILD, "4 slant on 5x5")


func test_place_rejects_taken_and_outside() -> void:
	var board: GardenBoard = GardenBoard.new(3, 3)
	check(board.place(Vector2i(1, 1), GardenBoard.CHILD), "first place works")
	check(not board.place(Vector2i(1, 1), GardenBoard.FOX), "taken cell refused")
	check(not board.place(Vector2i(5, 0), GardenBoard.FOX), "outside refused")
	check(board.at(Vector2i(1, 1)) == GardenBoard.CHILD, "cell keeps the child")


func test_full_board_draw() -> void:
	# C F C / C F F / F C C: no row.
	var board: GardenBoard = _board(3, 3,
		[Vector2i(0, 0), Vector2i(2, 0), Vector2i(0, 1), Vector2i(1, 2), Vector2i(2, 2)],
		[Vector2i(1, 0), Vector2i(1, 1), Vector2i(2, 1), Vector2i(0, 2)])
	check(board.is_full(), "full")
	check(board.winner() == GardenBoard.EMPTY, "no winner")
	check(board.free_cells().is_empty(), "no free cells")


func test_winning_moves() -> void:
	var board: GardenBoard = _board(3, 3, [], [Vector2i(0, 0), Vector2i(1, 0)])
	check(board.winning_moves(GardenBoard.FOX) == [Vector2i(2, 0)], "fox's winning move")
	check(board.winning_moves(GardenBoard.CHILD).is_empty(), "child has none")


func test_fox_takes_win() -> void:
	var hits: int = 0
	for i: int in 100:
		var board: GardenBoard = _board(3, 3, [Vector2i(0, 2), Vector2i(2, 2)], [Vector2i(0, 0), Vector2i(1, 0)])
		if GardenFox.new().choose(board, 2, _rng(i)) == Vector2i(2, 0):
			hits += 1
	check(hits >= 70, "skill 2 takes the win (%d/100)" % hits)


func test_fox_blocks() -> void:
	var hits: int = 0
	for i: int in 100:
		var board: GardenBoard = _board(3, 3, [Vector2i(0, 0), Vector2i(0, 1)], [Vector2i(2, 2)])
		if GardenFox.new().choose(board, 3, _rng(i)) == Vector2i(0, 2):
			hits += 1
	check(hits >= 70, "skill 3 blocks (%d/100)" % hits)


func test_fox_skill1_never_blocks_on_purpose() -> void:
	var hits: int = 0
	for i: int in 100:
		var board: GardenBoard = _board(3, 3, [Vector2i(0, 0), Vector2i(0, 1)], [Vector2i(2, 2)])
		if GardenFox.new().choose(board, 1, _rng(i)) == Vector2i(0, 2):
			hits += 1
	check(hits < 40, "skill 1 blocks only by chance (%d/100)" % hits)


func test_fox_move_is_free() -> void:
	for skill: int in range(1, 6):
		for i: int in 20:
			var board: GardenBoard = _board(4, 3, [Vector2i(1, 1), Vector2i(2, 2)], [Vector2i(0, 0)])
			var cell: Vector2i = GardenFox.new().choose(board, skill, _rng(i))
			check(board.at(cell) == GardenBoard.EMPTY and board.free_cells().has(cell), "skill %d picks a free cell" % skill)


## A plain child: takes a win, blocks, else plays at random.
func _child_move(board: GardenBoard, rng: RandomNumberGenerator) -> Vector2i:
	var wins: Array[Vector2i] = board.winning_moves(GardenBoard.CHILD)
	if not wins.is_empty():
		return wins[0]
	var blocks: Array[Vector2i] = board.winning_moves(GardenBoard.FOX)
	if not blocks.is_empty():
		return blocks[0]
	var free: Array[Vector2i] = board.free_cells()
	return free[rng.randi() % free.size()]


func test_fox_beatable() -> void:
	var good: int = 0
	var fox: GardenFox = GardenFox.new()
	for game: int in 200:
		var rng: RandomNumberGenerator = _rng(game)
		var board: GardenBoard = GardenBoard.new(5, 4)
		var turn: int = GardenBoard.CHILD if game % 2 == 0 else GardenBoard.FOX
		while board.winner() == GardenBoard.EMPTY and not board.is_full():
			var cell: Vector2i = _child_move(board, rng) if turn == GardenBoard.CHILD else fox.choose(board, 5, rng)
			board.place(cell, turn)
			turn = GardenBoard.FOX if turn == GardenBoard.CHILD else GardenBoard.CHILD
		if board.winner() != GardenBoard.FOX:
			good += 1
	check(good >= 40, "child wins or draws at least 20%% at the top (%d/200)" % good)


func test_level_table() -> void:
	var skills: Array[int] = []
	for level: int in range(1, 8):
		skills.append(GardenFox.skill_for(level))
	check(skills == [1, 2, 3, 3, 4, 4, 5], "skill per level %s" % str(skills))
