class_name WinWindow
extends Control
## The winning window of the Adventure path: after every finished game, whatever happened in it, the
## game's monster cheers big over confetti, with one large button to walk on. No words, score or stars:
## the children can't read yet, and finishing is the win. It waits for the child, with no countdown.
## Free play has its own panel with Play again and Home (GameScreen).

## The child tapped the button.
signal continued

const _SHADE: Color = Color(0, 0, 0, 0.6)
const _BUTTON_SIZE: Vector2 = Vector2(360, 150)
## Room between the arrow's circle and the edge of the button.
const _ARROW_INSET: float = 14.0
## The monster's size, as a share of the screen's shorter and taller side, and at most.
const _SHARE_WIDTH: float = 0.62
const _SHARE_HEIGHT: float = 0.4
const _MAX_SIDE: float = 420.0
## Taps count only after this long, so a tap still meant for the game doesn't close the window unseen.
const _TAP_AFTER: float = 0.7
const _FIRST_CHEER_AFTER: float = 0.4
const _CHEERS: int = 3

var continue_button: Button
var monster: TextureRect

var _shade: ColorRect
var _panel: PanelContainer
var _clips: MonsterClips
var _cheers_left: int = _CHEERS
var _time: float = 0.0


## The window for `game_id`, with a button in `button_color`.
func _init(game_id: String, button_color: Color) -> void:
	name = "WinWindow"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_shade = ColorRect.new()
	_shade.color = _SHADE
	_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_shade)
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	_panel = PanelContainer.new()
	center.add_child(_panel)
	Art.dress_summary_panel(_panel)
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override("separation", 28)
	_panel.add_child(box)

	_clips = MonsterClips.of(HintGuide.buddy_of(game_id))
	monster = TextureRect.new()
	monster.name = "Monster"
	monster.texture = _clips.picture if _clips != null else HintGuide.buddy_texture(game_id)
	monster.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	monster.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	monster.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	monster.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(monster)

	continue_button = Button.new()
	continue_button.name = "Continue"
	continue_button.tooltip_text = Loc.t("Continue")
	continue_button.custom_minimum_size = _BUTTON_SIZE
	continue_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	BigButton.dress_pill(continue_button, button_color, 40)
	Juice.press_bounce(continue_button)
	var arrow: FlatRoundFace = FlatRoundFace.new("turn", button_color)
	arrow.offset_top = _ARROW_INSET
	arrow.offset_bottom = -_ARROW_INSET - 6.0  # the pill's lip is at the bottom
	continue_button.add_child(arrow)
	continue_button.pressed.connect(_on_continue)
	box.add_child(continue_button)
	resized.connect(_fit)


func _ready() -> void:
	_fit()
	Juice.panel_in(_panel, _shade, [monster, continue_button] as Array[Control])
	Juice.breathe(continue_button, 1.2)
	Confetti.burst(self)


func _process(delta: float) -> void:
	_time += delta
	if _clips == null:
		return
	if _cheers_left > 0 and _time >= _FIRST_CHEER_AFTER and _clips.playing == MonsterClips.WAITING:
		_cheers_left -= 1
		_clips.play(MonsterClips.HAPPY)
	_clips.step(delta)


func _fit() -> void:
	var side: float = minf(minf(size.x, size.y) * _SHARE_WIDTH, minf(size.y * _SHARE_HEIGHT, _MAX_SIDE))
	monster.custom_minimum_size = Vector2(side, side)


func _on_continue() -> void:
	if _time < _TAP_AFTER:
		return
	continue_button.disabled = true  # once: a second tap must not walk the child on again
	continued.emit()
