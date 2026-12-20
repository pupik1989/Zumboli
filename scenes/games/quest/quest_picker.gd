class_name QuestPicker
extends Control
## The Quest's first screen: the three stories as cards, each with its collection so far (the found
## friends, the lit star pictures, the village) and how far it got. A tap picks a story; a finished
## story can be replayed, or started again by holding "Again" (a grown-up's hold, as in Settings).
## Calm storybook look: flat cream cards with a soft ring in `accent` (the Adventures colour), the
## full colour once a story is finished.

signal chosen(story_id: String)
signal restart_asked(story_id: String)

const _HOLD_SECONDS: float = 2.0

var _cards: Array[Button] = []
## The cards' ring and status colour (the game's area colour).
var accent: Color = AppTheme.INK


func _init() -> void:
	layout_direction = Control.LAYOUT_DIRECTION_LTR


func card_count() -> int:
	return _cards.size()


## Picks a story (the same path as a tap on its card).
func choose(story_id: String) -> void:
	chosen.emit(story_id)


func setup(story: Dictionary) -> void:
	for child: Node in get_children():
		child.queue_free()
	_cards.clear()
	var tall: bool = size.y >= size.x
	var box: BoxContainer = VBoxContainer.new() if tall else HBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.add_theme_constant_override("separation", 18)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(box)
	for id: String in StoryProgress.IDS:
		var card: Button = _card(id, story, tall)
		box.add_child(card)
		_cards.append(card)


func _card(id: String, story: Dictionary, tall: bool) -> Button:
	var reached: int = StoryProgress.reached(story, id)
	var done: bool = StoryProgress.is_done(story, id)
	var card: Button = Button.new()
	card.name = "Card_" + id
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var skin: StyleBoxFlat = StyleBoxFlat.new()
	skin.bg_color = AppTheme.CREAM
	skin.set_corner_radius_all(28)
	skin.set_border_width_all(6 if done else 4)
	skin.border_color = accent if done else Color(accent, 0.3)
	skin.shadow_color = Color(0, 0, 0, 0.08)
	skin.shadow_size = 10
	skin.shadow_offset = Vector2(0, 4)
	skin.anti_aliasing = true
	for state: String in ["normal", "hover", "pressed", "focus"]:
		card.add_theme_stylebox_override(state, skin)
	card.pressed.connect(func() -> void: chosen.emit(id))
	Juice.press_bounce(card)
	var inner: BoxContainer = HBoxContainer.new() if tall else VBoxContainer.new()
	inner.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 14)
	inner.add_theme_constant_override("separation", 12)
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(inner)
	var picture: CollectionView = CollectionView.new()
	picture.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	picture.size_flags_vertical = Control.SIZE_EXPAND_FILL
	picture.size_flags_stretch_ratio = 1.3
	picture.setup(id, reached)
	inner.add_child(picture)
	var words: VBoxContainer = VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.add_child(words)
	var title: Label = Label.new()
	title.text = Loc.t(str(StoryCatalog.story(id).get("title", "")))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.add_theme_font_size_override("font_size", 30)
	title.add_theme_color_override("font_color", Color(0.2, 0.22, 0.35))
	title.hide()  # the picture names the story; the title is for the screen reader only
	words.add_child(title)
	var status: Label = Label.new()
	status.text = "⭐" if done else "%d / %d" % [reached, StoryProgress.MOMENTS]
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# "2 / 10" reads left to right in every language.
	status.text_direction = Control.TEXT_DIRECTION_LTR
	status.add_theme_font_size_override("font_size", 26)
	status.add_theme_color_override("font_color", accent.darkened(0.25))
	words.add_child(status)
	if done:
		var again: HoldButton = HoldButton.new()
		again.text = Loc.t("Hold to start again")
		again.hold_seconds = _HOLD_SECONDS
		again.custom_minimum_size = Vector2(220, 64)
		again.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		again.held.connect(func() -> void: restart_asked.emit(id))
		words.add_child(again)
	return card
