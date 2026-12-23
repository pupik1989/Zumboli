class_name GameScreen
extends Control
## The screen every game plays on, built in code: a backdrop, the top bar (Home, progress bars, "?") in
## the game's area colour, the game's monster under the progress bars, the play field, and the hidden "You did it!" panel. MiniGame makes
## one (_build_screen) and connects its buttons; a game fills `field`.

const _MARGIN: int = 24
const _MARGIN_TOP: int = 32
const _GAP: int = 16

var home_button: Button
var progress_dots: ProgressDots
var help_button: Button
## What to do now, in words. Never shown (the children can't read yet; see BigButton.dress_top_bar).
var prompt_label: Label
## Where the game puts its trial (fills the screen under the bar).
var field: Control
## The game's monster under the progress bars (null in a game without one).
var buddy: GameBuddy = null
var summary_panel: Control
var summary_label: Label
var play_again_button: Button
var summary_home_button: Button

var _game_id: String
var _column: VBoxContainer


## Builds the screen of `game_id` in front of `backdrop`, with its monster or without.
func _init(game_id: String, backdrop: Control, with_buddy: bool = true) -> void:
	_game_id = game_id
	if with_buddy:
		buddy = GameBuddy.new(game_id)
		resized.connect(func() -> void: buddy.fit(size.y))
	name = "Screen"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fill(self)
	_fill(backdrop)
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(backdrop)
	_build_play_area()
	_build_summary()


func _ready() -> void:
	var color: Color = GameCatalog.color_for(_game_id)
	progress_dots.area_color = color
	BigButton.dress_top_bar(home_button, help_button, prompt_label, color)
	BigButton.dress_summary(play_again_button, summary_home_button, _game_id)


## Puts a picture of the rule between the top bar and the field.
func add_rule_picture(picture: Control) -> void:
	_column.add_child(picture)
	_column.move_child(picture, field.get_index())


func _build_play_area() -> void:
	var margin: MarginContainer = MarginContainer.new()
	_fill(margin)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_left", _MARGIN)
	margin.add_theme_constant_override("margin_top", _MARGIN_TOP)
	margin.add_theme_constant_override("margin_right", _MARGIN)
	margin.add_theme_constant_override("margin_bottom", _MARGIN)
	add_child(margin)
	_column = VBoxContainer.new()
	_column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_column.add_theme_constant_override("separation", _GAP)
	margin.add_child(_column)

	var top_bar: HBoxContainer = HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 24)
	_column.add_child(top_bar)
	home_button = _button("Home", Vector2(140, 80), 30)
	top_bar.add_child(home_button)
	progress_dots = ProgressDots.new()
	top_bar.add_child(progress_dots)
	help_button = _button("?", Vector2(80, 80), 40)
	help_button.tooltip_text = "Show me how"
	top_bar.add_child(help_button)

	prompt_label = Label.new()
	_column.add_child(prompt_label)
	if buddy != null:
		_column.add_child(buddy)

	field = Control.new()
	field.layout_direction = Control.LAYOUT_DIRECTION_LTR
	field.size_flags_vertical = Control.SIZE_EXPAND_FILL
	field.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_column.add_child(field)


## Juice.summary_in looks for the shade and the panel in this order.
func _build_summary() -> void:
	summary_panel = Control.new()
	_fill(summary_panel)
	summary_panel.hide()
	add_child(summary_panel)
	var shade: ColorRect = ColorRect.new()
	_fill(shade)
	shade.color = Color(0, 0, 0, 0.6)
	summary_panel.add_child(shade)
	var center: CenterContainer = CenterContainer.new()
	_fill(center)
	summary_panel.add_child(center)
	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = Vector2(560, 0)
	center.add_child(panel)
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override("separation", 28)
	panel.add_child(box)
	summary_label = Label.new()
	summary_label.add_theme_font_size_override("font_size", 44)
	summary_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(summary_label)
	play_again_button = _button("Play again", Vector2(0, 110), 40)
	box.add_child(play_again_button)
	summary_home_button = _button("Home", Vector2(0, 110), 40)
	box.add_child(summary_home_button)


static func _button(text: String, least: Vector2, font_size: int) -> Button:
	var button: Button = Button.new()
	button.text = text
	button.custom_minimum_size = least
	button.add_theme_font_size_override("font_size", font_size)
	return button


## Fills its parent; anything too big for it sticks out evenly on both sides.
static func _fill(control: Control) -> void:
	control.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	control.grow_horizontal = Control.GROW_DIRECTION_BOTH
	control.grow_vertical = Control.GROW_DIRECTION_BOTH
