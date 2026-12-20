class_name BigButton
extends RefCounted
## The big, rounded, colourful picture buttons of the child screens (home, free play, path cards).


## A big rounded button with a picture on the left and a short word (the game lists), or, with
## `word` false, the picture alone (the word stays as the tooltip). Uses the flat button skin
## (see skin) in `color`.
static func make(text: String, color: Color, icon_code: String, min_size: Vector2, font_size: int, word: bool = true) -> Button:
	var button: Button = Button.new()
	button.tooltip_text = text
	button.custom_minimum_size = min_size
	button.add_theme_font_size_override("font_size", font_size)
	button.icon = AvatarView.texture_for(icon_code)
	if word:
		button.text = text
		button.add_theme_constant_override("icon_max_width", int(min_size.y * 0.66))
		button.add_theme_constant_override("h_separation", 24)
	else:
		button.add_theme_constant_override("icon_max_width", int(min_size.y * 0.8))
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.alignment = HORIZONTAL_ALIGNMENT_CENTER
	dress_pill(button, color, font_size)
	Juice.press_bounce(button)
	return button


## Gives `button` the flat pill in `color` (see skin), with white outlined text.
static func dress_pill(button: Button, color: Color, font_size: int) -> void:
	var height: float = button.custom_minimum_size.y
	var normal: StyleBox = skin(color, height)
	button.add_theme_color_override("font_color", Color.WHITE)
	button.add_theme_color_override("font_pressed_color", Color.WHITE)
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_outline_color", color.darkened(0.45))
	button.add_theme_constant_override("outline_size", maxi(4, int(font_size / 8.0)))
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("pressed", skin(color, height, true))
	button.add_theme_stylebox_override("hover", normal)
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())


## Like dress_pill, for an on/off button (a tab, an age, a choice): when it is on it shows the
## pressed pill in `on_color` instead.
static func dress_toggle(button: Button, color: Color, on_color: Color, font_size: int) -> void:
	dress_pill(button, color, font_size)
	var on: StyleBox = skin(on_color, button.custom_minimum_size.y, true)
	button.add_theme_color_override("font_hover_pressed_color", Color.WHITE)
	button.add_theme_stylebox_override("pressed", on)
	button.add_theme_stylebox_override("hover_pressed", on)


## The "You did it!" panel buttons: Play again as a big pill in the game's colour, Home as a calm
## blue-grey pill with the little house in front.
static func dress_summary(play_again: Button, home_button: Button, game_id: String) -> void:
	var game: Dictionary = GameCatalog.find(game_id)
	var color: Color = game.get("color", Color(0.25, 0.5, 0.95))
	# The box around the buttons: the painted cream panel.
	var holder: Node = play_again.get_parent() if play_again != null else null
	while holder != null and not holder is PanelContainer:
		holder = holder.get_parent()
	Art.dress_summary_panel(holder as PanelContainer)
	# No words on the panel: confetti and the area's buddy cheering (Googi or a friend, see
	# HintGuide.BUDDIES) say "you did it", the buttons are pictures.
	if holder != null:
		for label: Node in holder.find_children("*", "Label", true, false):
			(label as Label).hide()
	var box: Node = play_again.get_parent() if play_again != null else null
	if box is BoxContainer and box.get_node_or_null("Googi") == null:
		var googi: TextureRect = HintGuide.cheering_buddy(game_id, 220.0)
		if googi != null:
			box.add_child(googi)
			box.move_child(googi, 0)
	if play_again != null:
		dress_pill(play_again, color, play_again.get_theme_font_size("font_size"))
		Juice.press_bounce(play_again)
		_picture_only(play_again, AvatarView.texture_for(str(game.get("icon", ""))))
	if home_button != null:
		dress_pill(home_button, AppTheme.color("home"), home_button.get_theme_font_size("font_size"))
		Juice.press_bounce(home_button)
		add_home_icon(home_button)
		_picture_only(home_button, home_button.icon)


## Swaps a button's word for `picture` (the word stays as the tooltip). Without a picture, the word stays.
static func _picture_only(button: Button, picture: Texture2D) -> void:
	if picture == null:
		return
	if button.tooltip_text.is_empty():
		button.tooltip_text = button.text
	button.text = ""
	button.icon = picture
	button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.add_theme_constant_override("icon_max_width", int(maxf(64.0, button.custom_minimum_size.y * 0.8)))


## The flat button skin: a solid pill in `color` with round ends, a darker lip along the bottom
## so it looks pushable, and a soft shadow. `pressed`: the lip sinks in (and the face darkens a
## little), the words move down with it. `height` is the button's height (0: a usual size).
static func skin(color: Color, height: float = 0.0, pressed: bool = false) -> StyleBox:
	var h: float = height if height > 0.0 else 100.0
	var lip: int = clampi(roundi(h * 0.07), 4, 10)
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = color.darkened(0.08) if pressed else color
	box.border_color = color.darkened(0.32)
	box.border_width_bottom = 2 if pressed else lip
	box.set_corner_radius_all(int(h / 2.0))
	box.corner_detail = 16
	box.anti_aliasing = true
	box.shadow_color = Color(0.0, 0.05, 0.15, 0.12 if pressed else 0.22)
	box.shadow_size = 2 if pressed else 6
	box.shadow_offset = Vector2(0, 1 if pressed else 4)
	box.content_margin_left = 32
	box.content_margin_right = 32
	# The words sit in the middle of the face (over the lip), and move down as it sinks.
	box.content_margin_top = 8 + (lip - 2 if pressed else 0)
	box.content_margin_bottom = 8 + (2 if pressed else lip)
	return box


## Gives a top-bar button the painted round face (I-07 house for Home, I-06 "?" for help): the
## picture replaces the word, which stays as the tooltip. Without the picture, nothing changes.
static func dress_round(button: Button, art_id: String, diameter: float = 96.0) -> void:
	var tex: Texture2D = Art.ui_art(art_id)
	if button == null or tex == null:
		return
	if button.tooltip_text.is_empty():
		button.tooltip_text = button.text
	button.text = ""
	button.icon = tex
	button.expand_icon = true
	button.flat = true
	button.custom_minimum_size = Vector2(diameter, diameter)
	button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	button.add_theme_color_override("icon_pressed_color", Color(0.85, 0.85, 0.85))
	button.add_theme_color_override("icon_disabled_color", Color(1, 1, 1, 0.35))
	Juice.press_bounce(button)


## Gives a button the flat round face (FlatRoundFace): a cream circle with a "?" (`kind` "help") or a
## house ("home") in `color`. The word moves to the tooltip; the button keeps its press bounce.
static func dress_flat_round(button: Button, kind: String, color: Color, diameter: float = 96.0) -> void:
	if button == null:
		return
	if button.tooltip_text.is_empty():
		button.tooltip_text = button.text
	button.text = ""
	button.icon = null
	button.flat = true
	for state: String in ["normal", "hover", "pressed", "disabled", "focus", "hover_pressed"]:
		button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	button.custom_minimum_size = Vector2(diameter, diameter)
	button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	for child: Node in button.get_children():
		if child is FlatRoundFace:
			child.queue_free()
	var face: FlatRoundFace = FlatRoundFace.new(kind, color)
	button.add_child(face)
	button.move_child(face, 0)
	Juice.press_bounce(button)


## A game's top bar: Home and "?" as flat round buttons. The games lay their play field out
## left to right, but the bar follows the app's language like every menu, so Home is in the same
## corner on every screen (the right one in Hebrew).
## The game's prompt line is hidden (the children can't read yet): the demo, the voice and the
## sounds carry the instructions. Its text is still set, for tests and the screen reader.
## The buttons are flat cream circles in the game's area colour (dress_flat_round).
static func dress_top_bar(home_button: Button, help_button: Button, prompt: Label = null, area_color: Color = AppTheme.INK) -> void:
	dress_flat_round(home_button, "home", area_color)
	dress_flat_round(help_button, "help", area_color)
	if prompt != null:
		prompt.hide()
	if home_button != null and home_button.get_parent() is Control:
		(home_button.get_parent() as Control).layout_direction = Control.LAYOUT_DIRECTION_APPLICATION_LOCALE


## A labelled Home button (the games' "You did it!" panels) gets the little house in front.
static func add_home_icon(button: Button) -> void:
	var tex: Texture2D = Art.ui_art("I-07_home")
	if button == null or tex == null:
		return
	button.icon = tex
	button.add_theme_constant_override("icon_max_width", int(maxf(48.0, button.custom_minimum_size.y * 0.7)))


## The "Home" button of the top-left corner, like the games' own (the painted house when there).
static func home() -> Button:
	var button: Button = Button.new()
	button.text = Loc.t("Home")
	button.custom_minimum_size = Vector2(140, 80)
	button.add_theme_font_size_override("font_size", 30)
	dress_round(button, "I-07_home")
	return button
