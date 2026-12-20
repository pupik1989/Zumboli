extends RefCounted
## Story progress: one dictionary per child, each story counted on its own (StoryProgress, GameState).

var failures: Array[String] = []
var _player_id: String = ""


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func teardown() -> void:
	if _player_id != "":
		GameState.delete_player(_player_id)


func _new_child() -> String:
	_player_id = GameState.add_player("Story Test", 6, GameState.free_avatar(), "")
	GameState.set_active_player(_player_id)
	return _player_id


func test_empty_starts_at_zero() -> void:
	var s: Dictionary = StoryProgress.empty()
	for id: String in StoryProgress.IDS:
		check(StoryProgress.reached(s, id) == 0, "%s reached 0" % id)
		check(not StoryProgress.is_started(s, id), "%s not started" % id)


func test_advance_counts_to_ten() -> void:
	var s: Dictionary = StoryProgress.empty()
	for i: int in 10:
		var got: int = StoryProgress.advance(s, "friends")
		check(got == i + 1, "moment %d gave %d" % [i + 1, got])
	check(StoryProgress.advance(s, "friends") == -1, "11th gives -1")
	check(StoryProgress.is_done(s, "friends"), "done")
	check(StoryProgress.reached(s, "friends") == 10, "stays 10")


func test_unknown_story_does_not_advance() -> void:
	var s: Dictionary = StoryProgress.empty()
	check(StoryProgress.advance(s, StoryProgress.NONE) == -1, "none gives -1")
	check(StoryProgress.advance(s, "dragons") == -1, "unknown gives -1")


func test_each_story_keeps_its_own_count() -> void:
	var s: Dictionary = StoryProgress.empty()
	for i: int in 3:
		StoryProgress.advance(s, "friends")
	StoryProgress.advance(s, "stars")
	StoryProgress.advance(s, "stars")
	check(StoryProgress.advance(s, "friends") == 4, "friends goes on at 4")
	check(StoryProgress.reached(s, "stars") == 2, "stars kept 2")


func test_advance_saved_at_once() -> void:
	var id: String = _new_child()
	check(GameState.advance_story("friends") == 1, "first solve is moment 1")
	check(StoryProgress.reached(GameState.story_for(id), "friends") == 1, "counted right away")


func test_clean_rejects_junk() -> void:
	var s: Dictionary = StoryProgress.clean({"active": "dragons", "stories": {"friends": {"reached": 99}, "x": {}}})
	check(str(s["active"]) == "friends", "unknown active becomes friends")
	check(StoryProgress.reached(s, "friends") == 10, "reached clamped to 10")
	check(not (s["stories"] as Dictionary).has("x"), "unknown story dropped")
	check(StoryProgress.clean(null) == StoryProgress.empty(), "missing gives empty")


func test_old_save_gets_default_story() -> void:
	var data: Dictionary = PlayerProgress.from_dict({"path": {"step": 7}}).to_dict()
	check(data.get("story") == StoryProgress.empty(), "default story")
	check(int(data["path"]["step"]) == 7, "path kept")


func test_reset_player_resets_story() -> void:
	var id: String = _new_child()
	for i: int in 3:
		GameState.advance_story("stars")
	GameState.reset_player(id)
	check(StoryProgress.reached(GameState.story_for(id), "stars") == 0, "stars back to 0")


func test_restart_story() -> void:
	var id: String = _new_child()
	for i: int in 10:
		GameState.advance_story("stars")
	check(StoryProgress.is_done(GameState.story_for(id), "stars"), "stars done")
	GameState.restart_story(id, "stars")
	var s: Dictionary = GameState.story_for(id)
	check(StoryProgress.reached(s, "stars") == 0, "restarted at 0")
	check(not StoryProgress.is_started(s, "stars"), "intro again")


func test_reset_text_mentions_stories() -> void:
	var text: String = "Start %s over? Levels, results, the Adventure path and the picture stories are cleared; the name and picture stay. This can't be undone."
	check(FileAccess.get_file_as_string("res://scenes/parent/children_panel.gd").contains(text), "reset asks about the stories too")
	var before: String = TranslationServer.get_locale()
	TranslationServer.set_locale("he")
	check(Loc.t(text) != text, "in Hebrew too")
	TranslationServer.set_locale(before)


## Screens get a copy of a child's stories: only GameState's own calls change them.
func test_story_is_a_copy() -> void:
	var before: int = StoryProgress.reached(GameState.story(), "friends")
	var copy: Dictionary = GameState.story()
	StoryProgress.advance(copy, "friends")
	check(StoryProgress.reached(GameState.story(), "friends") == before, "changing the copy changes nothing")
