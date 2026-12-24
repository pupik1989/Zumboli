extends RefCounted
## The OpenArt sounds: every effect loads from assets/audio (not the code-made stand-in), and the
## music tracks loop.

var failures: Array[String] = []


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func test_effects_load_from_files() -> void:
	var tones: ToneBank = ToneBank.new()
	var effects: Dictionary[String, AudioStreamWAV] = {
		"success": tones.success_chime(), "try_again": tones.try_again(), "shush": tones.shush(),
		"drum": tones.low_drum(), "celebrate": tones.celebration(),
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


## DisplayServer frees this callback after GDScript has shut down, so a lambda crashes the app as it quits.
func test_speech_callback_is_not_a_lambda() -> void:
	check(not Speech._on_line_ended.is_custom(), "the line-ended callback is a plain named function")
	var source: String = FileAccess.get_file_as_string("res://scripts/audio/speech.gd")
	check(source.contains("TTS_UTTERANCE_ENDED, _on_line_ended)"), "speech registers the named function")


## Godot gives the browser a voice but no language, so the page's (English) counts, and some browsers
## then read Hebrew with an English voice. A script in the web page adds the language.
func test_web_page_tells_the_browser_the_spoken_language() -> void:
	var presets: ConfigFile = ConfigFile.new()
	check(presets.load("res://export_presets.cfg") == OK, "export presets load")
	for section: String in presets.get_sections():
		if presets.get_value(section, "platform", "") == "Web":
			var head: String = presets.get_value(section + ".options", "html/head_include", "")
			check(head.contains("speechSynthesis.speak") and head.contains(".lang"), "spoken lines get their voice's language")
			return
	check(false, "there is a Web preset")
