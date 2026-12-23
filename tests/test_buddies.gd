extends RefCounted
## The monsters live in the games: each game has its skill area's own, once, under the progress bars
## and clear of what the child plays with. The menus and maps have none.

var failures: Array[String] = []
var _host: Node


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func setup(host: Node) -> void:
	_host = host


func _open(path: String, screen: Vector2) -> Control:
	GameState.player_chosen = true
	while not GameState.child_needing_setup().is_empty():
		var ageless: Dictionary = GameState.child_needing_setup()
		GameState.update_player(str(ageless["playerId"]), str(ageless["displayName"]), 6, str(ageless["avatar"]), "")
	var scene: Control = (load(path) as PackedScene).instantiate()
	_host.add_child(scene)
	scene.set_anchors_preset(Control.PRESET_TOP_LEFT)
	scene.size = screen
	for i: int in 4:
		await _host.get_tree().process_frame
	return scene


## How many monster pictures a screen shows.
func _monsters(scene: Node) -> int:
	var count: int = 0
	for node: Node in scene.find_children("*", "TextureRect", true, false):
		var tex: Texture2D = (node as TextureRect).texture
		if tex is AtlasTexture:
			tex = (tex as AtlasTexture).atlas
		if tex != null and tex.resource_path.contains("/guide/") and (node as TextureRect).is_visible_in_tree():
			count += 1
	return count


func test_menus_and_maps_have_no_monsters() -> void:
	for path: String in ["res://scenes/main_menu.tscn", "res://scenes/player_select.tscn", "res://scenes/games_island.tscn", "res://scenes/path/path_map.tscn"]:
		var scene: Control = await _open(path, Vector2(720, 1280))
		if scene.has_method("_show_break"):
			scene.call("_show_break")
		check(_monsters(scene) == 0, "%s: %d" % [path, _monsters(scene)])
		scene.queue_free()
		await _host.get_tree().process_frame
	# These draw their pictures themselves, so look in their code too.
	for script: String in ["res://scripts/ui/home_map.gd", "res://scenes/path/path_view.gd", "res://scenes/path/path_pieces.gd"]:
		check(not FileAccess.get_file_as_string(script).contains("HintGuide"), "%s draws none" % script)


func test_each_game_has_its_own_monster_under_the_bars() -> void:
	for game: Dictionary in GameCatalog.GAMES:
		var id: String = str(game["id"])
		for screen: Vector2 in [Vector2(720, 1280), Vector2(960, 1280), Vector2(1280, 720)]:
			var opened: Control = await _open(str(game["scene"]), screen)
			var scene: MiniGame = opened as MiniGame
			var what: String = "%s %s" % [id, screen]
			var buddy: GameBuddy = scene._screen.buddy
			if id == "garden-row":
				check(buddy == null, "%s: its monster is already part of the game" % what)
			else:
				check(buddy != null and buddy.is_out(), "%s: a monster" % what)
				var rect: Rect2 = buddy.picture_rect()
				var shown: AtlasTexture = buddy.texture() as AtlasTexture
				check(shown != null and shown.atlas.resource_path == MonsterClips.sheet_path(HintGuide.buddy_of(id), MonsterClips.WAITING),
					"%s: its own area's, waiting" % what)
				var dots: Rect2 = scene._progress_dots.get_global_rect()
				var at: Vector2 = rect.position - scene.global_position
				check(absf(at.x + rect.size.x / 2.0 - screen.x / 2.0) < 2.0, "%s: in the middle (%s)" % [what, at])
				check(rect.position.y > dots.get_center().y + 5.0 and rect.position.y < dots.end.y + 1.0, "%s: right under the bars (%s, %s)" % [what, rect, dots])
				check(rect.end.y <= scene.field.get_global_rect().position.y, "%s: above the play field (%s, %s)" % [what, rect, scene.field.get_global_rect()])
				for button: Button in [scene._screen.home_button, scene._screen.help_button]:
					check(not rect.intersects(button.get_global_rect()), "%s: clear of the buttons" % what)
				check(_monsters(scene) == 1, "%s: just one" % what)
				check(scene.field.size.y >= screen.y * 0.5, "%s: the game keeps its room (%.0f)" % [what, scene.field.size.y])
			scene.queue_free()
			await _host.get_tree().process_frame


func test_the_monster_hops_when_right_and_leaves_for_the_summary() -> void:
	GameState.set_flag("odd-one-out.demo-seen")
	var opened: Control = await _open("res://scenes/games/odd_one_out/odd_one_out.tscn", Vector2(720, 1280))
	var scene: MiniGame = opened as MiniGame
	var buddy: GameBuddy = scene._screen.buddy
	var rest: Vector2 = buddy.picture_rect().position
	var frame: Rect2 = (buddy.texture() as AtlasTexture).region
	await _host.get_tree().create_timer(0.4).timeout
	check((buddy.texture() as AtlasTexture).region != frame, "it moves while the child thinks")
	scene._wrong_try("sameAsOthers")
	check(buddy.playing() == MonsterClips.PUZZLED, "it wonders after a wrong try")
	scene._cheer_buddy()
	check(buddy.playing() == MonsterClips.HAPPY, "it hops when right")
	await _host.get_tree().create_timer(MonsterClips.of("googi").length(MonsterClips.HAPPY) + 0.3).timeout
	check(buddy.playing() == MonsterClips.WAITING, "then waits again")
	check(buddy.picture_rect().position == rest, "and stands where it was")
	scene._guide_point(Rect2(300, 600, 100, 100))
	await _host.get_tree().process_frame
	await _host.get_tree().process_frame
	check(is_zero_approx((buddy.get_child(0) as Control).self_modulate.a), "only one Googi: it left to point at the hint")
	scene._finish_session()
	check(not buddy.is_out(), "\"You did it!\" shows its own")
	scene.queue_free()


func test_every_monster_has_all_its_animations() -> void:
	for monster: String in HintGuide.BUDDIES.values():
		var clips: MonsterClips = MonsterClips.of(monster)
		check(clips != null, "%s: animated" % monster)
		if clips == null:
			continue
		for clip: String in [MonsterClips.WAITING, MonsterClips.HAPPY, MonsterClips.PUZZLED]:
			clips.play(clip)
			var sheet: Image = clips.picture.atlas.get_image()
			var count: int = int(MonsterClips.FRAMES[monster][clip])
			# The last frame is drawn, and the cell after it is not: the count matches the sheet.
			clips.step((float(count) - 0.5) / 12.0)
			var last: Rect2i = Rect2i(clips.picture.region)
			check(Rect2i(Vector2i.ZERO, sheet.get_size()).encloses(last), "%s %s: %d frames fit" % [monster, clip, count])
			check(not sheet.get_region(last).is_invisible(), "%s %s: the last frame is there" % [monster, clip])
			var next: Vector2i = Vector2i(count % 7, count / 7) * 256
			if next.y < sheet.get_height():
				check(sheet.get_region(Rect2i(next, last.size)).is_invisible(), "%s %s: no frame left out" % [monster, clip])


func test_happy_and_puzzled_play_once_then_it_waits() -> void:
	var clips: MonsterClips = MonsterClips.of("trilli")
	for clip: String in [MonsterClips.HAPPY, MonsterClips.PUZZLED]:
		clips.play(clip)
		clips.step(clips.length(clip) - 0.05)
		check(clips.playing == clip, "%s plays to its end" % clip)
		clips.step(0.1)
		check(clips.playing == MonsterClips.WAITING, "%s, then waiting" % clip)
	clips.step(clips.length(MonsterClips.WAITING) + 0.1)
	check(clips.playing == MonsterClips.WAITING, "waiting goes round")
	check(MonsterClips.of("nobody") == null, "no sheets: none, so the still picture shows")
