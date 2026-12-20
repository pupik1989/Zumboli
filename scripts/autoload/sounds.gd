extends Node
## Background music and the app-wide UI sounds (tap, whoosh). The files in assets/audio were made
## with OpenArt (music: Text to Music, effects: Text to Sound Effect) and levelled with ffmpeg; the
## music files are seamless loops (their faded ending is cross-faded into their start).
##
## The music follows the screen: a playful theme on the menus, an adventurous one on the Adventure
## path, a very quiet calm one while a game is being played, and none at all in games that are
## played by ear (MiniGame.needs_quiet), so they never compete with the sounds the child listens for.
## Music plays on its own "Music" bus, so a parent can turn it off without turning off the games'
## sounds (Parents › Settings); "Sounds off" mutes Master and so silences everything.
##
## Parents also pick a volume for each (Quiet / Normal / Loud, see LEVELS_DB). The games' players
## all use Master, so the game-sound level is Master's volume; Music sends into Master, so its bus
## is set to (music level - game-sound level) to give the music its own level.

enum Track { NONE, MENU, MAP, GAME }

## The volumes a parent can pick (Quiet, Normal, Loud), in dB; Normal is the default.
const LEVELS_DB: Array[float] = [-9.0, 0.0, 3.0]

const _TRACK_FILES: Dictionary[Track, String] = {
	Track.MENU: "res://assets/audio/music/menu.wav",
	Track.MAP: "res://assets/audio/music/map.wav",
	Track.GAME: "res://assets/audio/music/game.wav",
}
## Music sits well under the voice and the effects; barely there under a game, so the child can
## think.
const _TRACK_DB: Dictionary[Track, float] = {
	Track.MENU: -20.0,
	Track.MAP: -20.0,
	Track.GAME: -31.0,
}
const _SILENT_DB: float = -60.0
const _FADE_SECONDS: float = 0.9
const _MUSIC_BUS: StringName = &"Music"
const _SFX_DIR: String = "res://assets/audio/sfx/"
const _MAP_PREFIX: String = "res://scenes/path/"

var _players: Array[AudioStreamPlayer] = []
var _active: int = 0
var _track: Track = Track.NONE
var _games: Array[MiniGame] = []
var _ui_player: AudioStreamPlayer
var _cache: Dictionary[String, AudioStream] = {}
var _effects_db: float = 0.0
var _music_db: float = 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_music_bus()
	set_music_enabled(GameState.settings.music_on())
	set_levels(GameState.settings.effects_volume(), GameState.settings.music_volume())
	for i: int in 2:
		var player: AudioStreamPlayer = AudioStreamPlayer.new()
		player.bus = _MUSIC_BUS
		player.volume_db = _SILENT_DB
		add_child(player)
		_players.append(player)
	_ui_player = AudioStreamPlayer.new()
	add_child(_ui_player)
	get_tree().scene_changed.connect(_refresh)
	_refresh.call_deferred()


## Closing the app (the window's close button, Cmd+Q): every sound stops before Godot tears the
## tree down. A player freed while still playing is left behind in the audio server, and on macOS
## (Godot 4.7, Metal) freeing it that late can crash the app as it quits.
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		silence_all()


## Stops every sound player in the app (the music, the UI sounds, the games' sounds). Call it
## before get_tree().quit() too.
func silence_all() -> void:
	for node: Node in get_tree().root.find_children("*", "AudioStreamPlayer", true, false):
		(node as AudioStreamPlayer).stop()


## Music on or off (the "Music" bus; GameState keeps the setting).
func set_music_enabled(on: bool) -> void:
	_ensure_music_bus()
	AudioServer.set_bus_mute(AudioServer.get_bus_index(_MUSIC_BUS), not on)


## The game-sound and music volumes (dB, one of LEVELS_DB each).
func set_levels(effects_db: float, music_db: float) -> void:
	_effects_db = effects_db
	_music_db = music_db
	_ensure_music_bus()
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index(&"Master"), _effects_db)
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index(_MUSIC_BUS), _music_db - _effects_db)


func set_effects_level(effects_db: float) -> void:
	set_levels(effects_db, _music_db)


func set_music_level(music_db: float) -> void:
	set_levels(_effects_db, music_db)


## The success chime, so a parent can hear the game-sound volume they picked.
func preview() -> void:
	_play_ui("success", 0.0)


## A soft tap for a button press.
func tap() -> void:
	_play_ui("tap", -4.0)


## A soft whoosh as the screen changes.
func whoosh() -> void:
	_play_ui("whoosh", -6.0)


## A game opened (MiniGame calls this when it enters the tree): the music changes to suit it.
func game_entered(game: MiniGame) -> void:
	if not _games.has(game):
		_games.append(game)
	_refresh.call_deferred()


## A game closed.
func game_exited(game: MiniGame) -> void:
	_games.erase(game)
	_refresh.call_deferred()


## The effect at assets/audio/sfx/<name>.wav, or null if it is missing.
func effect(name: String) -> AudioStream:
	if not _cache.has(name):
		var path: String = _SFX_DIR + name + ".wav"
		_cache[name] = load(path) as AudioStream if ResourceLoader.exists(path) else null
	return _cache[name]


func _play_ui(name: String, volume_db: float) -> void:
	var stream: AudioStream = effect(name)
	if stream == null:
		return
	_ui_player.stream = stream
	_ui_player.volume_db = volume_db
	_ui_player.play()


## Picks the track for what is on screen now.
func _refresh() -> void:
	_games = _games.filter(func(game: MiniGame) -> bool: return is_instance_valid(game) and game.is_inside_tree())
	_play_track(_wanted_track())


func _wanted_track() -> Track:
	if not _games.is_empty():
		for game: MiniGame in _games:
			if game.needs_quiet():
				return Track.NONE
		return Track.GAME
	var scene: Node = get_tree().current_scene
	if scene != null and scene.scene_file_path.begins_with(_MAP_PREFIX):
		return Track.MAP
	return Track.MENU


## Cross-fades to `track` (the old one fades out, the new one fades in from its start).
func _play_track(track: Track) -> void:
	if track == _track:
		return
	_track = track
	var old: AudioStreamPlayer = _players[_active]
	_fade(old, _SILENT_DB, true)
	if track == Track.NONE:
		return
	var stream: AudioStream = _load_track(track)
	if stream == null:
		return
	_active = 1 - _active
	var player: AudioStreamPlayer = _players[_active]
	player.stream = stream
	player.volume_db = _SILENT_DB
	player.play()
	_fade(player, _TRACK_DB[track], false)


func _fade(player: AudioStreamPlayer, to_db: float, stop_after: bool) -> void:
	if player.has_meta("fade"):
		var old: Tween = player.get_meta("fade") as Tween
		if old != null and old.is_valid():
			old.kill()
	if stop_after and not player.playing:
		return
	var tween: Tween = create_tween()
	tween.tween_property(player, "volume_db", to_db, _FADE_SECONDS).set_trans(Tween.TRANS_SINE)
	if stop_after:
		tween.tween_callback(player.stop)
	player.set_meta("fade", tween)


func _load_track(track: Track) -> AudioStream:
	var path: String = _TRACK_FILES[track]
	if not ResourceLoader.exists(path):
		return null
	var stream: AudioStreamWAV = load(path) as AudioStreamWAV
	if stream != null and stream.loop_mode == AudioStreamWAV.LOOP_DISABLED:
		# Normally set in the import settings; this keeps it looping if those are ever reset.
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = int(stream.get_length() * float(stream.mix_rate))
	return stream


static func _ensure_music_bus() -> void:
	if AudioServer.get_bus_index(_MUSIC_BUS) != -1:
		return
	AudioServer.add_bus()
	var index: int = AudioServer.bus_count - 1
	AudioServer.set_bus_name(index, _MUSIC_BUS)
	AudioServer.set_bus_send(index, &"Master")
