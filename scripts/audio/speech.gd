class_name Speech
extends RefCounted
## Reads short prompts aloud with the device's own text-to-speech. Runs on-device and only ever
## receives fixed prompt text (already in the app's language, see Loc), never child data. Silent (and harmless) when no voice is available.
## A stand-in until recorded voice lines exist.
##
## A line is never cut off by the next one: a new line waits until the current one has been said.
## At most one line waits; a newer line replaces it, so speech never falls far behind the screen.
## Screens that should not move on mid-sentence (opening a game, a demo's next step) use
## `await Speech.finish(get_tree())`. Only `stop()` (e.g. a language change) cuts a line short.

## The speeds and volumes a parent can pick (Parents › Settings); the middle ones are the default.
const RATES: Array[float] = [0.7, 0.9, 1.1]
const VOLUMES: Array[int] = [50, 80, 100]

static var rate: float = 0.9
static var volume: int = 80
## The longest `finish()` waits, in case a voice never reports that it is done.
const _MAX_WAIT_SECONDS: float = 4.0

## True when a parent turned the spoken instructions off (Parents › Settings): nothing is said.
static var muted: bool = false

static var _voice: String = ""
static var _checked: bool = false
static var _hooked: bool = false
static var _waiting: String = ""


static func say(text: String) -> void:
	if muted or _get_voice().is_empty() or text.is_empty():
		return
	_hook()
	if DisplayServer.tts_is_speaking():
		_waiting = text
		return
	_speak_now(text)


## True while a line is being said or waits to be said (false when there is no voice).
static func is_speaking() -> bool:
	if muted or _get_voice().is_empty():
		return false
	_pump()
	return DisplayServer.tts_is_speaking() or not _waiting.is_empty()


## Waits until everything said so far has been heard (at most `max_seconds`).
static func finish(tree: SceneTree, max_seconds: float = _MAX_WAIT_SECONDS) -> void:
	var give_up: int = Time.get_ticks_msec() + int(max_seconds * 1000.0)
	while is_speaking() and Time.get_ticks_msec() < give_up:
		await tree.process_frame


## Forget the chosen voice, so the next line picks one for the (new) app language.
static func reset_voice() -> void:
	stop()
	_checked = false
	_voice = ""


## Cuts the current line short and drops any waiting one.
static func stop() -> void:
	_waiting = ""
	if not _get_voice().is_empty():
		DisplayServer.tts_stop()


static func _speak_now(text: String) -> void:
	DisplayServer.tts_speak(text, _get_voice(), volume, 1.0, rate)


## Says the waiting line once the voice is free (from the "line ended" callback, or when polled,
## for voices that don't report it).
static func _pump() -> void:
	if not _waiting.is_empty() and not DisplayServer.tts_is_speaking():
		var text: String = _waiting
		_waiting = ""
		_speak_now(text)


static func _hook() -> void:
	if _hooked:
		return
	_hooked = true
	DisplayServer.tts_set_utterance_callback(DisplayServer.TTS_UTTERANCE_ENDED, _on_line_ended)


## A named function, never a lambda: DisplayServer keeps the callback until Godot has already shut
## GDScript down, and freeing a lambda that late crashes the app as it quits (Godot 4.7, macOS).
static func _on_line_ended(_utterance_id: int) -> void:
	# Deferred: some platforms report from another thread.
	_pump.call_deferred()


static func _get_voice() -> String:
	if _checked:
		return _voice
	_checked = true
	if not ProjectSettings.get_setting("audio/general/text_to_speech", false):
		return _voice
	if not DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH):
		return _voice
	# A browser fills its list of voices a moment after the page opens: until then, look again next time.
	if OS.has_feature("web") and DisplayServer.tts_get_voices().is_empty():
		_checked = false
		return _voice
	# Some Android voices still use the old Hebrew code "iw".
	var codes: Array[String] = [Loc.current()]
	if Loc.is_rtl():
		codes.append("iw")
	for code: String in codes:
		var voices: PackedStringArray = DisplayServer.tts_get_voices_for_language(code)
		if not voices.is_empty():
			_voice = voices[0]
			break
	return _voice
