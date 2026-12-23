extends RoundGame
## Garden Row (thinking ahead): take turns with Googi, the friendly monster, planting in a little
## garden (the code still calls the opponent "fox": GardenFox, GardenBoard.FOX); whoever makes a row
## first wins (across, down or slanting). The child plants flowers, Googi mushrooms.
## One game is one trial; who starts takes turns, beginning with the child. A draw counts as right
## (the child kept the fox from a row). The fox stays beatable (GardenFox.MISS_CHANCE).
## When the fox could make a row next, the patch that blocks it glows: at once on levels 1-3, after
## a few quiet seconds above.
## Level fields: "side" (the garden is side x side), "row" (how many make a row), "skill" (GardenFox).

const _THINK_SECONDS: float = 0.8
const _HINT_DELAY: float = 4.0
const _END_SECONDS: float = 1.8

## How long the fox waves hello when a game starts.
const _HELLO_SECONDS: float = 2.0
var wins: int = 0
var draws: int = 0
var losses: int = 0
var blocks: int = 0

var _board: GardenBoard
var _view: GardenView
var _fox: GardenFox = GardenFox.new()
var _skill: int = 1
var _child_turn: bool = false
var _games: int = 0
var _token: int = 0
var _moves: int = 0
var _game_start_ms: int = 0



## Googi is the other player here.
func _has_buddy() -> bool:
	return false


## The garden being played (for tests).
func board() -> GardenBoard:
	return _board


func is_child_turn() -> bool:
	return _child_turn and is_playing()


## The garden's square on screen (global coordinates).
func board_rect() -> Rect2:
	if _view == null:
		return Rect2()
	var local: Rect2 = _view.board_rect()
	return Rect2(_view.get_global_rect().position + local.position, local.size)


## A tap on a patch (the same path as a real tap).
func tap(cell: Vector2i) -> void:
	_on_cell(cell)


func _rule_text() -> String:
	return Loc.t("Plant flowers in a row before Googi does!")


func _start_session() -> void:
	wins = 0
	draws = 0
	losses = 0
	blocks = 0
	_games = 0
	await super._start_session()


## The fox waves hello at the start of a game (for _HELLO_SECONDS), then stands still while the
## child plays; a move by either side ends the wave sooner.
func _wave_hello(token: int) -> void:
	_view.fox_mood = "wave"
	await _wait(_HELLO_SECONDS)
	if token == _token and _view.fox_mood == "wave" and _moves == 0:
		_view.fox_mood = "idle"


func _begin_trial(params: Dictionary) -> void:
	_build(int(params.get("side", 3)), int(params.get("row", 3)), true)
	_skill = int(params.get("skill", 1))
	_game_start_ms = Time.get_ticks_msec()
	var child_first: bool = _games % 2 == 0
	_games += 1
	_token += 1
	_moves = 0
	_wave_hello(_token)
	if child_first:
		_child_turn = true
		prompt_label.text = Loc.t("Your turn!")
		_offer_hint.call_deferred(_token, _moves)
	else:
		_child_turn = false
		prompt_label.text = Loc.t("Googi goes first.")
		_fox_turn.call_deferred(_token)


func _build(side: int, row: int, interactive: bool) -> void:
	_clear_field()
	_board = GardenBoard.new(side, row)
	_view = GardenView.new()
	_view.board = _board
	_view.interactive = interactive
	_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_view.mouse_filter = Control.MOUSE_FILTER_STOP if interactive else Control.MOUSE_FILTER_IGNORE
	_view.cell_tapped.connect(_on_cell)
	field.add_child(_view)
	_view.size = field.size


func _cancel_trial() -> void:
	_token += 1
	_child_turn = false
	super._cancel_trial()


func _on_cell(cell: Vector2i) -> void:
	if not is_child_turn() or _board == null or _board.at(cell) != GardenBoard.EMPTY or not _board.inside(cell):
		return
	_guide_leave()
	var threats: Array[Vector2i] = _board.winning_moves(GardenBoard.FOX)
	# A winning move is never a missed block.
	var wins: Array[Vector2i] = _board.winning_moves(GardenBoard.CHILD)
	_board.place(cell, GardenBoard.CHILD)
	_view.planted(cell)
	_view.glow = Vector2i(-1, -1)
	_play_note(_moves % 5)
	_moves += 1
	if threats.has(cell):
		blocks += 1
		if _board.winner() == GardenBoard.EMPTY:
			prompt_label.text = Loc.t("Good block!")
	elif not threats.is_empty() and not wins.has(cell):
		_count_error("missedBlock")
	if _game_over():
		return
	_child_turn = false
	_fox_turn(_token)


func _fox_turn(token: int) -> void:
	if token != _token or _board == null:
		return
	_child_turn = false
	_view.fox_mood = "think"
	await _wait(_THINK_SECONDS * _pace)
	if token != _token or not is_playing():
		return
	var cell: Vector2i = _fox.choose(_board, _skill, _rng)
	_board.place(cell, GardenBoard.FOX)
	_view.planted(cell)
	_view.fox_mood = "idle"
	_moves += 1
	if _game_over():
		return
	_child_turn = true
	prompt_label.text = Loc.t("Your turn!")
	_offer_hint(token, _moves)


## A hint when the fox could make a row next: the blocking patch glows.
func _offer_hint(token: int, move: int) -> void:
	if token != _token or not is_child_turn():
		return
	var threats: Array[Vector2i] = _board.winning_moves(GardenBoard.FOX)
	# No block hint when the child can win: it would steer them away from their own row.
	if threats.is_empty() or not _board.winning_moves(GardenBoard.CHILD).is_empty():
		return
	if _session != null and _session.level() > 3:
		await _wait(_HINT_DELAY * _pace)
		if token != _token or move != _moves or not is_child_turn():
			return
	_view.glow = threats[0]
	_count_hint_shown()
	var cell: Rect2 = _view.cell_rect(threats[0])
	_guide_point(Rect2(_view.get_global_rect().position + cell.position, cell.size))
	prompt_label.text = Loc.t("Look! Googi could make a row.")
	_say(prompt_label.text)


## Ends the game if someone made a row or the garden is full.
func _game_over() -> bool:
	var who: int = _board.winner()
	if who == GardenBoard.EMPTY and not _board.is_full():
		return false
	_child_turn = false
	_view.winning = _board.winning_cells()
	var line: String = ""
	if who == GardenBoard.CHILD:
		wins += 1
		_view.fox_mood = "cheer"
		line = "You made a row!"
	elif who == GardenBoard.FOX:
		losses += 1
		_view.fox_mood = "wave"
		line = "Good game! Googi made a row."
	else:
		draws += 1
		_view.fox_mood = "cheer"
		line = "A draw! You stopped Googi."
	prompt_label.text = Loc.t(line)
	_finish_game(_token, who != GardenBoard.FOX, float(Time.get_ticks_msec() - _game_start_ms))
	return true


func _finish_game(token: int, good: bool, rt_ms: float) -> void:
	if good:
		_play_fx(_tones.sparkle())
		Confetti.burst(self)
	await _wait(_END_SECONDS)
	if token != _token:
		return
	_answer(good, true, rt_ms)


## No extra praise after a game: the game's own line already said how it went.
func _feedback(_correct_answer: bool, _quiet: bool) -> void:
	await _wait(0.2)
	_after_trial()


func _run_demo() -> void:
	prompt_label.text = Loc.t("Plant flowers in a row before Googi does!")
	_say(Loc.t("Tap a patch to plant a flower. Then Googi plants a mushroom. Make a row of flowers first!"))
	_build(3, 3, false)
	await _wait(0.8)
	await _until_said()
	var origin: Vector2 = _view.get_global_rect().position - get_global_rect().position
	var mine: Array[Vector2i] = [Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)]
	var foxes: Array[Vector2i] = [Vector2i(0, 0), Vector2i(2, 2)]
	for i: int in mine.size():
		await _pointer.tap_at(origin + _view.cell_rect(mine[i]).get_center())
		_board.place(mine[i], GardenBoard.CHILD)
		_view.planted(mine[i])
		_play_note(i)
		if i < foxes.size():
			_view.fox_mood = "think"
			await _wait(0.7)
			_board.place(foxes[i], GardenBoard.FOX)
			_view.planted(foxes[i])
			_view.fox_mood = "idle"
			await _wait(0.3)
	_view.winning = _board.winning_cells()
	_view.fox_mood = "cheer"
	_play_fx(_tones.success_chime())
	await _wait(1.0)
	_clear_field()


func _summary_text() -> String:
	if wins > 0:
		return Loc.plural(wins, "You won 1 game!", "You won %d games!")
	return Loc.t("Let's play again!")


func _make_result() -> GameResult:
	var result: GameResult = super._make_result()
	result.extra = {"wins": wins, "draws": draws, "losses": losses, "blocks": blocks}
	return result
