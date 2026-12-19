class_name AppSettings
extends RefCounted
## The device's settings (not child data; kept when a parent deletes all data): language, sound,
## voice, picture quality, font, text size, palette and the daily play-time limit. Each change is
## kept in the store and applied at once; apply_all() applies every saved one (at start-up).
## Reached through GameState.settings.

var _store: SaveStore


func _init(store: SaveStore) -> void:
	_store = store


## Applies every saved setting (GameState does this once at start-up). Safe to call again.
func apply_all() -> void:
	Loc.apply(language())
	_apply_sound(sound_on())
	Speech.muted = not voice_on()
	AppFont.apply(font_name(), font_weight())
	AppFont.set_text_scale(_tree(), text_scale())
	AppTheme.apply(palette())
	_apply_picture_sharp(picture_sharp())
	Speech.rate = voice_rate()
	Speech.volume = voice_volume()


# --- Language ----------------------------------------------------------------------------------

## The app's language ("he" or "en"; Hebrew until a parent picks another in the parent area).
func language() -> String:
	var saved: String = str(_setting("language", Loc.DEFAULT))
	return saved if Loc.LANGUAGES.has(saved) else Loc.DEFAULT


func set_language(code: String) -> void:
	if not Loc.LANGUAGES.has(code):
		return
	_set_setting("language", code)
	Loc.apply(code)
	Speech.reset_voice()


# --- Sound (parent settings, for the whole device) ---------------------------------------------

## Music notes and sound effects in the games (on unless a parent turned them off).
func sound_on() -> bool:
	return bool(_setting("sound", true))


func set_sound_on(on: bool) -> void:
	_set_setting("sound", on)
	_apply_sound(on)


## Background music (on unless a parent turned it off). Sounds applies it at start-up.
func music_on() -> bool:
	return bool(_setting("music", true))


func set_music_on(on: bool) -> void:
	_set_setting("music", on)
	Sounds.set_music_enabled(on)


## Picture quality. Sharp draws every frame at the screen's own resolution; Normal draws at the
## 720x1280 design size and stretches it, which is softer but lighter on older tablets.
func picture_sharp() -> bool:
	return bool(_setting("picture_sharp", true))


func set_picture_sharp(sharp: bool) -> void:
	_set_setting("picture_sharp", sharp)
	_apply_picture_sharp(sharp)


func _apply_picture_sharp(sharp: bool) -> void:
	_tree().root.content_scale_mode = (Window.CONTENT_SCALE_MODE_CANVAS_ITEMS if sharp
		else Window.CONTENT_SCALE_MODE_VIEWPORT)


## Volume of the games' sounds, in dB (one of Sounds.LEVELS_DB; 0 = Normal).
func effects_volume() -> float:
	return float(_setting("effects_volume", 0.0))


func set_effects_volume(value: float) -> void:
	_set_setting("effects_volume", value)
	Sounds.set_effects_level(value)


## Volume of the background music, in dB (one of Sounds.LEVELS_DB; 0 = Normal).
func music_volume() -> float:
	return float(_setting("music_volume", 0.0))


func set_music_volume(value: float) -> void:
	_set_setting("music_volume", value)
	Sounds.set_music_level(value)


## The spoken instructions (on unless a parent turned them off).
func voice_on() -> bool:
	return bool(_setting("voice", true))


func set_voice_on(on: bool) -> void:
	_set_setting("voice", on)
	Speech.muted = not on
	if not on:
		Speech.stop()


## The app's font (see AppFont; picked under Parents › Settings › Design in debug builds).
func font_name() -> String:
	var saved: String = str(_setting("font", AppFont.DEFAULT))
	return saved if AppFont.OPTIONS.has(saved) else AppFont.DEFAULT


func font_weight() -> int:
	return int(_setting("font_weight", AppFont.DEFAULT_WEIGHT))


func set_font(font_name_choice: String, weight: int) -> void:
	_set_setting("font", font_name_choice)
	_set_setting("font_weight", weight)
	AppFont.apply(font_name_choice, weight)


## How big all text is (1.0 = as designed; see AppFont.TEXT_SCALES).
func text_scale() -> float:
	return float(_setting("text_scale", 1.0))


func set_text_scale(value: float) -> void:
	_set_setting("text_scale", value)
	AppFont.set_text_scale(_tree(), value)


## The colour palette of the parent screens (see AppTheme).
func palette() -> String:
	return str(_setting("palette", AppTheme.DEFAULT))


func set_palette(name_choice: String) -> void:
	_set_setting("palette", name_choice)
	AppTheme.apply(name_choice)


## How fast and how loud the spoken instructions are (see Speech.RATES / VOLUMES).
func voice_rate() -> float:
	return float(_setting("voice_rate", 0.9))


func set_voice_rate(value: float) -> void:
	_set_setting("voice_rate", value)
	Speech.rate = value


func voice_volume() -> int:
	return int(_setting("voice_volume", 80))


func set_voice_volume(value: int) -> void:
	_set_setting("voice_volume", value)
	Speech.volume = value


# --- Play-time limit ---------------------------------------------------------------------------

## The choices for the daily play-time limit, in minutes (0 = no limit).
const PLAY_LIMITS: Array[int] = [0, 10, 20, 30, 45]


## Minutes each child may play per day (0 = no limit). For the whole device, counted per child.
func play_limit_minutes() -> int:
	return int(_setting("play_limit", 0))


func set_play_limit_minutes(minutes: int) -> void:
	_set_setting("play_limit", minutes)


func _apply_sound(on: bool) -> void:
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Master"), not on)


func _setting(key: String, default: Variant) -> Variant:
	return _store.setting(key, default)


func _set_setting(key: String, value: Variant) -> void:
	_store.set_setting(key, value)


static func _tree() -> SceneTree:
	return Engine.get_main_loop() as SceneTree
