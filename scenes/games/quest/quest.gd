extends RoundGame
## Quest (solving step by step): a puzzle adventure through the picture stories. The child picks a
## story (QuestPicker); each round is the story's next moment: a small puzzle over that scene's
## painting (QuestPuzzles, PuzzleView: The Lost Friends hides, The Star Seeds joins stars, The
## Treehouse Village builds), and solving it plays the scene (StoryScenePlayer) and grows the
## collection. The story is saved as moved on before its scene plays, so leaving mid-scene keeps it.
## A finished story replays its moments without changing anything; "Again" (held) starts it over.
## Hints: after a wrong try or a quiet moment, then a stronger one, then the answer glows (that
## round counts as not right, but the story still moves on).
## Level fields: one row for all three kinds (see QuestPuzzles.make).

signal _story_picked(story_id: String)

const _QUIET_SECONDS: float = 8.0

var _story: String = ""
var _replay: bool = false
var _replay_next: int = 1
var _moment: int = 0
var _picker: QuestPicker
var _view: PuzzleView
var _hint: int = 0
var _solved_moments: int = 0
var _scene_playing: bool = false
var _token: int = 0
var _steps: int = 0
## The stories picked this session, in order (for the result).
var _played: Array[String] = []


# --- For tests ------------------------------------------------------------------------------------

func is_picking() -> bool:
	return _picker != null and is_instance_valid(_picker) and _picker.is_inside_tree()


func choose_story(story_id: String) -> void:
	if is_picking():
		_picker.choose(story_id)


func has_puzzle() -> bool:
	return _view != null and is_instance_valid(_view) and _view.is_inside_tree() and is_playing() and not _view.is_done()


func is_scene_playing() -> bool:
	return _scene_playing


## Closes a story scene that is playing (the ✕).
func skip_scene() -> void:
	for child: Node in get_children():
		if child is StoryScenePlayer:
			(child as StoryScenePlayer).skip()


func is_replay() -> bool:
	return _replay


func solve_current() -> void:
	if has_puzzle():
		_view.auto_solve()


## The puzzle on screen (global coordinates).
func puzzle_rect() -> Rect2:
	if _view == null or not is_instance_valid(_view):
		return Rect2()
	var local: Rect2 = _view.content_rect()
	return Rect2(_view.get_global_rect().position + local.position, local.size)


# --- The game -------------------------------------------------------------------------------------

func _rule_text() -> String:
	return Loc.t("Pick a story, then solve each puzzle to go on!")


func _start_session() -> void:
	_solved_moments = 0
	# Every session starts at the picker, so a child can change story.
	_story = ""
	_played.clear()
	await super._start_session()


func _avatar() -> String:
	return str(GameState.active_player().get("avatar", ""))


func _needs_story() -> bool:
	if _story.is_empty():
		return true
	if _replay:
		return _replay_next > StoryProgress.MOMENTS
	return StoryProgress.is_done(GameState.story(), _story)


func _begin_trial(params: Dictionary) -> void:
	_token += 1
	var token: int = _token
	if _needs_story():
		await _pick_story()
		if token != _token or not is_inside_tree():
			return
	if not _replay and not StoryProgress.is_started(GameState.story(), _story):
		_scene_playing = true
		await StoryScenePlayer.show_over(self, _story, 0, _avatar())
		_scene_playing = false
		GameState.mark_story_intro_seen(_story)
		if token != _token or not is_inside_tree():
			return
	_moment = _replay_next if _replay else StoryProgress.reached(GameState.story(), _story) + 1
	var kind: String = QuestPuzzles.kind_for(_story, _moment)
	_clear_field()
	_view = PuzzleView.new()
	field.add_child(_view)
	_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_view.setup(_story, _moment, QuestPuzzles.make(kind, params, _rng))
	_view.reveal = _moment_picture()
	_view.solved.connect(_on_solved)
	_view.wrong_try.connect(_on_wrong_try)
	_view.needs_turn.connect(func() -> void:
		prompt_label.text = Loc.t("Tap a part again to turn it.")
		_say(prompt_label.text))
	_view.stepped.connect(func() -> void:
		_steps += 1
		_guide_leave())
	_hint = 0
	_say_task()
	_quiet_hints(token)


## The picker; returns once a story is chosen.
func _pick_story() -> void:
	_clear_field()
	_picker = QuestPicker.new()
	_picker.accent = area_color()
	field.add_child(_picker)
	_picker.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_picker.setup(GameState.story())
	_picker.chosen.connect(func(id: String) -> void: _story_picked.emit(id))
	_picker.restart_asked.connect(_on_restart_asked)
	prompt_label.text = Loc.t("Pick a story!")
	var id: String = await _story_picked
	_story = id
	if not _played.has(id):
		_played.append(id)
	_replay = StoryProgress.is_done(GameState.story(), id)
	_replay_next = 1
	if is_instance_valid(_picker):
		_picker.queue_free()
	_picker = null


func _on_restart_asked(id: String) -> void:
	GameState.restart_story(str(GameState.active_player().get("playerId", "")), id)
	if is_picking():
		_picker.setup(GameState.story())


## The moment's own character or piece (the friend who pops out of the hiding place).
func _moment_picture() -> Texture2D:
	for layer: Dictionary in StoryCatalog.scene(_story, _moment).get("layers", []):
		if layer.get("avatar", false) or not layer.has("art"):
			continue
		var tex: Texture2D = Art.texture(StoryCatalog.art(_story, str(layer["art"])))
		return tex if tex != null else AvatarView.texture_for(str(layer.get("emoji", "")))
	return null


func _say_task() -> void:
	var puzzle: Dictionary = _view.puzzle
	var line: String = ""
	match _view.kind:
		"hide":
			line = Loc.t("Someone is hiding! Listen to the clue.") + " " + _clue_text(puzzle)
		"stars":
			if _story == "friends":
				line = Loc.t("Up to the moon!") + " "
			match str(puzzle.get("labels", "numbers")):
				"dots": line += Loc.t("Tap the stars in order. Count the dots!")
				"numbers": line += Loc.t("Tap the stars in order: 1, 2, 3...")
				_: line += Loc.t("Look at the picture. Then tap the stars in the same order!")
		"build":
			line = Loc.t("Build it! Put the right parts in the outline.")
			if bool(puzzle.get("turning", false)):
				line += " " + Loc.t("Tap a part again to turn it.")
	prompt_label.text = line
	_say(line)


func _clue_text(puzzle: Dictionary) -> String:
	var parts: PackedStringArray = PackedStringArray()
	for clue: Dictionary in puzzle.get("clues", []):
		parts.append(Loc.t(str(clue["text"])).replace("{word}", Loc.t(str(clue["word"]))))
	return " ".join(parts)


func _on_wrong_try() -> void:
	_count_error(QuestPuzzles.error_kind(_view.kind))
	_raise_hint()


## Each wrong try or quiet moment shows a little more (up to the answer glowing).
func _raise_hint() -> void:
	if _view == null or not is_instance_valid(_view) or _view.is_done() or _hint >= 3:
		return
	_hint += 1
	_view.hint_level = _hint
	_count_hint_shown()
	# Googi points once the hint marks the place: the hiding place only at the last hint (before
	# that the clue is said again and Googi thinks along), the next star or slot from the first hint on.
	if _hint == (3 if _view.kind == "hide" else 1):
		var at: Vector2 = _view.get_global_rect().position + _view.next_point()
		_guide_point(Rect2(at - Vector2(60, 60), Vector2(120, 120)))
	elif _hint < 3 and _view.kind == "hide":
		_guide_think()  # the clue is said again: Googi thinks along
	var line: String = ""
	match _view.kind:
		"hide":
			line = _clue_text(_view.puzzle) if _hint < 3 else Loc.t("Here it is!")
		"stars":
			line = Loc.t("Find the glowing star!")
		"build":
			line = Loc.t("This part goes here!") if _hint >= 2 else Loc.t("Look at the glowing outline!")
	prompt_label.text = line
	_say(line)


func _quiet_hints(token: int) -> void:
	while token == _token and is_inside_tree():
		var mark: int = _steps
		await _wait(_QUIET_SECONDS * _pace)
		if token != _token or not has_puzzle() or _scene_playing:
			return
		if mark == _steps:
			_raise_hint()


func _on_solved() -> void:
	if _scene_playing:
		return
	_guide_leave()
	var rt: float = float(Time.get_ticks_msec() - _trial_start_ms)
	var shown: bool = _hint >= 3
	_solved_moments += 1
	# Saved first: leaving during the scene keeps the moment.
	if _replay:
		_replay_next += 1
	else:
		GameState.advance_story(_story)
	_play_fx(_tones.success_chime())
	var token: int = _token
	_scene_playing = true
	await StoryScenePlayer.show_over(self, _story, _moment, _avatar())
	_scene_playing = false
	if token != _token or not is_inside_tree():
		return
	_answer(not shown, true, rt)


func _cancel_trial() -> void:
	_token += 1
	skip_scene()
	super._cancel_trial()


func _run_demo() -> void:
	prompt_label.text = Loc.t("Pick a story, then solve each puzzle to go on!")
	_say(Loc.t("Listen to the clue, then tap where the friend is hiding."))
	_clear_field()
	var view: PuzzleView = PuzzleView.new()
	view.interactive = false
	field.add_child(view)
	view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	view.setup("friends", 1, QuestPuzzles.make("hide", {"hide_places": 3, "hide_clue": "simple"}, _rng))
	await _wait(0.8)
	await _until_said()
	var origin: Vector2 = view.get_global_rect().position - get_global_rect().position
	await _pointer.tap_at(origin + view.next_point())
	view.auto_solve()
	_play_fx(_tones.success_chime())
	await _wait(1.0)
	_clear_field()


func _summary_text() -> String:
	if _solved_moments > 0:
		return Loc.plural(_solved_moments, "You solved 1 puzzle!", "You solved %d puzzles!")
	return Loc.t("Let's play again!")


func _make_result() -> GameResult:
	var result: GameResult = super._make_result()
	result.extra = {"stories": _played.duplicate(), "moments": _solved_moments}
	return result
