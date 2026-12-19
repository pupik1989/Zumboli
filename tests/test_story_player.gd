extends RefCounted
## The story scene player (StoryScenePlayer, StoryStage): closes on ✕ or a tap, ignores early taps,
## and always has something to draw when no story art exists yet.

var failures: Array[String] = []
var _host: Node
var _closed: bool = false


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func setup(host: Node) -> void:
	_host = host


func _player() -> StoryScenePlayer:
	var player: StoryScenePlayer = StoryScenePlayer.new()
	player.size = Vector2(720, 1280)
	_host.add_child(player)
	_closed = false
	player.closed.connect(func() -> void: _closed = true)
	return player


func _wait(seconds: float) -> void:
	await _host.get_tree().create_timer(seconds).timeout


func test_play_closes_on_skip() -> void:
	var player: StoryScenePlayer = _player()
	player.play("friends", 1, "1f436")
	await _host.get_tree().process_frame
	await _host.get_tree().process_frame
	check(not _closed, "still open before skip")
	player.skip()
	await _wait(0.2)
	check(_closed, "closed after skip")
	player.queue_free()


func test_tap_ignored_at_start() -> void:
	var player: StoryScenePlayer = _player()
	player.play("stars", 3, "1f436")
	await _wait(0.1)
	player._on_tap()
	await _host.get_tree().process_frame
	check(not _closed, "an early tap does not close")
	await _wait(1.4)
	player._on_tap()
	await _host.get_tree().process_frame
	check(_closed, "a later tap closes")
	player.queue_free()


## Every scene has its painted background now, and every layer a picture (its art, else its emoji).
func test_every_scene_has_its_pictures() -> void:
	for id: String in StoryProgress.IDS:
		for index: int in StoryProgress.MOMENTS + 1:
			var stage: StoryStage = StoryStage.new()
			stage.setup(id, index, "1f436")
			check(stage.has_background(), "%s %d: background art" % [id, index])
			var textures: Array[Texture2D] = stage.layer_textures()
			check(textures.size() == (StoryCatalog.scene(id, index)["layers"] as Array).size(), "%s %d: every layer" % [id, index])
			for tex: Texture2D in textures:
				check(tex != null, "%s %d: a layer has no picture" % [id, index])
			stage.free()


func test_show_over_frees_itself() -> void:
	var parent: Control = Control.new()
	parent.size = Vector2(720, 1280)
	_host.add_child(parent)
	_skip_soon(parent)
	await StoryScenePlayer.show_over(parent, "village", 10, "1f436")
	await _wait(0.4)
	check(parent.get_child_count() == 0, "player removed after closing")
	parent.queue_free()


func _skip_soon(parent: Control) -> void:
	await _wait(0.3)
	for child: Node in parent.get_children():
		if child is StoryScenePlayer:
			(child as StoryScenePlayer).skip()


## A piece placed on the painting ("spot", "span") stays on the same painted place whatever the screen
## shape: phone and PC cut the square background differently.
func test_spot_follows_the_painting() -> void:
	for screen: Vector2 in [Vector2(720, 1280), Vector2(1600, 900)]:
		var stage: StoryStage = StoryStage.new()
		stage.size = screen
		stage.setup("village", 3, "1f436")
		var art: Rect2 = stage.background_rect()
		var index: int = stage.layer_textures().size() - 1
		var spot: Vector2 = StoryCatalog.scene("village", 3)["layers"][index]["spot"]
		var span: float = StoryCatalog.scene("village", 3)["layers"][index]["span"]
		check(stage.layer_base(index).distance_to(art.position + spot * art.size) < 1.0,
			"%s: lanterns on their painted spot" % screen)
		check(absf(stage.layer_side(index) - span * art.size.x) < 1.0, "%s: lanterns sized to the painting" % screen)
		stage.free()
