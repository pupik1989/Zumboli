class_name StoryScenePlayer
extends Control
## Plays one story scene full screen over its parent: the animated StoryStage, the narration
## spoken and written at the bottom, then waits. A tap (once the characters are in) or ✕ closes it.
## Shown by the Quest (an intro, and each solved moment's scene) over the game, between puzzles.

signal closed

## Taps this soon after the start are ignored (a tap meant for the map must not skip the scene).
const TAP_LOCK_SECONDS: float = 1.2
const _HINT_AFTER_SECONDS: float = 6.0

var _stage: StoryStage
var _hint: TextureRect
var _started_ms: int = 0
var _closing: bool = false


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	# The text and the ✕ follow the app's language, whatever the screen below does.
	layout_direction = Control.LAYOUT_DIRECTION_APPLICATION_LOCALE


## Adds a player over `parent`, plays the scene and removes the player again.
static func show_over(parent: Control, story_id: String, index: int, avatar_code: String) -> void:
	var player: StoryScenePlayer = StoryScenePlayer.new()
	player.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	parent.add_child(player)
	await player.play(story_id, index, avatar_code)
	if not is_instance_valid(player) or not player.is_inside_tree():
		return
	var fade: Tween = player.create_tween()
	fade.tween_property(player, "modulate:a", 0.0, 0.25)
	await fade.finished
	if is_instance_valid(player):
		player.queue_free()


## Plays the scene; returns when it is closed.
func play(story_id: String, index: int, avatar_code: String) -> void:
	var scene: Dictionary = StoryCatalog.scene(story_id, index)
	_build(story_id, index, avatar_code)
	_started_ms = Time.get_ticks_msec()
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.3)
	StoryVoice.say(story_id, index, Loc.t(str(scene.get("say", ""))))
	_show_hint_later()
	await closed


## Closes at once (the ✕).
func skip() -> void:
	_close()


func _gui_input(event: InputEvent) -> void:
	var tapped: bool = (event is InputEventMouseButton and (event as InputEventMouseButton).pressed
		and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT) \
		or (event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed)
	if tapped:
		accept_event()
		_on_tap()


func _on_tap() -> void:
	if _seconds() < TAP_LOCK_SECONDS:
		return
	_close()


func _close() -> void:
	if _closing:
		return
	_closing = true
	StoryVoice.stop()
	closed.emit()


func _seconds() -> float:
	return (Time.get_ticks_msec() - _started_ms) / 1000.0


func _exit_tree() -> void:
	if not _closing:
		_close()


func _build(story_id: String, index: int, avatar_code: String) -> void:
	_stage = StoryStage.new()
	_stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_stage.setup(story_id, index, avatar_code)
	add_child(_stage)

	# No words on the scene (the voice tells the story): a tapping finger shows "tap to go on".
	_hint = TextureRect.new()
	_hint.texture = Art.ui_art("I-02_finger_tap")
	_hint.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_hint.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_hint.offset_left = -60
	_hint.offset_right = 60
	_hint.offset_top = -170
	_hint.offset_bottom = -40
	_hint.modulate.a = 0.0
	add_child(_hint)

	var close: Button = Button.new()
	close.text = "✕"
	close.tooltip_text = Loc.t("Skip")
	close.add_theme_font_size_override("font_size", 36)
	close.custom_minimum_size = Vector2(72, 72)
	BigButton.dress_round(close, "I-05_no", 72.0)
	close.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	close.offset_left = -96
	close.offset_top = 24
	close.offset_right = -24
	close.offset_bottom = 96
	close.pressed.connect(skip)
	add_child(close)


## The tapping finger fades in once the voice is done (or after a while, with no voice).
func _show_hint_later() -> void:
	while not _closing and is_inside_tree():
		var seconds: float = _seconds()
		if seconds >= _HINT_AFTER_SECONDS or (seconds >= TAP_LOCK_SECONDS + 0.4 and not StoryVoice.is_speaking()):
			break
		await get_tree().create_timer(0.2).timeout
	if _closing or not is_instance_valid(_hint) or not is_inside_tree():
		return
	create_tween().tween_property(_hint, "modulate:a", 1.0, 0.4)
