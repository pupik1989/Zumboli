extends RefCounted
## The OpenArt sounds: every effect loads from assets/audio (not the code-made stand-in), the music
## tracks loop, and games played by ear ask for quiet.

var failures: Array[String] = []


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func test_effects_load_from_files() -> void:
	var tones: ToneBank = ToneBank.new()
	var effects: Dictionary[String, AudioStreamWAV] = {
		"success": tones.success_chime(), "try_again": tones.try_again(), "shush": tones.shush(),
		"bell": tones.high_bell(), "drum": tones.low_drum(), "celebrate": tones.celebration(),
		"star": tones.sparkle(), "unlock": tones.unlock(), "card_flip": tones.card_flip(), "pop": tones.pop(),
	}
	for name: String in effects:
		var stream: AudioStreamWAV = effects[name]
		check(stream != null, "%s: no stream" % name)
		if stream != null:
			check(stream.resource_path.ends_with("/%s.wav" % name), "%s: not loaded from its file" % name)
			check(stream.get_length() > 0.03, "%s: empty" % name)
	check(tones.tile_note(0).resource_path.is_empty(), "tile notes stay code-made (exact pitches)")


func test_ui_effects() -> void:
	var sounds: Node = Engine.get_main_loop().root.get_node("Sounds")
	for name: String in ["tap", "whoosh"]:
		check(sounds.call("effect", name) != null, "Sounds.effect(%s) missing" % name)


func test_music_loops() -> void:
	for name: String in ["menu", "map", "game"]:
		var stream: AudioStreamWAV = load("res://assets/audio/music/%s.wav" % name) as AudioStreamWAV
		check(stream != null, "%s music missing" % name)
		if stream != null:
			check(stream.loop_mode == AudioStreamWAV.LOOP_FORWARD, "%s music does not loop" % name)
			check(stream.get_length() > 30.0, "%s music too short" % name)


func test_ear_games_need_quiet() -> void:
	var sound_stop: Node = (load("res://scenes/games/stop_and_go/sound_stop.tscn") as PackedScene).instantiate()
	var lights: Node = (load("res://scenes/games/stop_and_go/stop_and_go.tscn") as PackedScene).instantiate()
	check(bool(sound_stop.call("needs_quiet")), "Sound Stop should have no music")
	check(not bool(lights.call("needs_quiet")), "Stop and Go may have music")
	for node: Node in [sound_stop, lights]:
		node.free()


func test_volume_levels() -> void:
	var sounds: Node = Engine.get_main_loop().root.get_node("Sounds")
	var master: int = AudioServer.get_bus_index(&"Master")
	var music: int = AudioServer.get_bus_index(&"Music")
	check(music != -1, "no Music bus")
	sounds.call("set_levels", -9.0, 3.0)
	check(absf(AudioServer.get_bus_volume_db(master) - -9.0) < 0.01, "game sounds should be Quiet")
	# Music goes through Master, so its own bus makes up the difference: -9 + 12 = +3.
	check(absf(AudioServer.get_bus_volume_db(master) + AudioServer.get_bus_volume_db(music) - 3.0) < 0.01,
		"music should be Loud")
	sounds.call("set_levels", 0.0, 0.0)
	check(absf(AudioServer.get_bus_volume_db(music)) < 0.01, "Normal music bus at 0 dB")


## Closing the app stops every sound first: a player still playing when Godot tears the tree down
## is left in the audio server, and freeing it that late can crash the app on quit (macOS).
func test_close_request_silences_every_player() -> void:
	var sounds: Node = Engine.get_main_loop().root.get_node("Sounds")
	var other: AudioStreamPlayer = AudioStreamPlayer.new()
	other.stream = ToneBank.new().unlock()
	(Engine.get_main_loop() as SceneTree).root.add_child(other)
	other.play()
	var music: AudioStreamPlayer = sounds.get_child(0) as AudioStreamPlayer
	music.stream = load("res://assets/audio/music/menu.wav") as AudioStream
	music.play()
	check(other.playing and music.playing, "players should be playing before the close")
	sounds.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	check(not other.playing, "a game's sound still playing after the close request")
	check(not music.playing, "the music still playing after the close request")
	other.queue_free()
