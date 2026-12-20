class_name ParentUi
extends RefCounted
## Small helpers so the parent screens share one plain, readable style (adults read these screens,
## so they use normal text, unlike the picture-first child screens). Text given to label, heading
## and button is translated (Loc.t); text built with % must be translated before formatting.

const TEXT_SIZE: int = 28
const HEADING_SIZE: int = 36
## The colours, from the current palette (AppTheme.apply sets them; these start as Ocean, the default).
static var CARD: Color = Color("#262a34")
static var DANGER: Color = Color("#de3730")
## The painted button colours: a normal action, an unselected choice, a selected one.
static var NEUTRAL: Color = Color("#2457b0")
static var MUTED: Color = Color("#424654")
static var SELECTED: Color = Color("#1f6be0")
## Section headings that open and close.
static var HEADING: Color = Color("#b0c6ff")

## The child the parent is looking at, shared by the Progress and Games tabs ("" = the active child).
static var _selected_player: String = ""


static func label(text: String, font_size: int = TEXT_SIZE, alpha: float = 1.0) -> Label:
	var node: Label = Label.new()
	node.text = Loc.t(text)
	# Already translated here; don't let the engine look the text up again (e.g. a child's name).
	node.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	node.add_theme_font_size_override("font_size", font_size)
	node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	node.modulate = Color(1, 1, 1, alpha)
	return node


static func heading(text: String) -> Label:
	return label(text, HEADING_SIZE)


static func button(text: String, danger: bool = false) -> Button:
	var node: Button = Button.new()
	node.text = Loc.t(text)
	node.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	node.custom_minimum_size = Vector2(0, 76)
	node.add_theme_font_size_override("font_size", TEXT_SIZE)
	BigButton.dress_pill(node, DANGER if danger else NEUTRAL, TEXT_SIZE)
	_narrow(node)
	return node


## An on/off button (a tab, an age, a choice): calm when off, gold when on (button_pressed).
static func toggle(text: String) -> Button:
	var node: Button = button(text)
	node.toggle_mode = true
	BigButton.dress_toggle(node, MUTED, SELECTED, TEXT_SIZE)
	_narrow(node)
	return node


## Less padding at the pill's sides than the child screens' big buttons, so a row of five tabs fits.
## Flat (the calm look): no raised rim or shadow under the pill and no outline round the words; a
## pressed or chosen button shows by its colour alone.
static func _narrow(node: Button) -> void:
	node.add_theme_constant_override("outline_size", 0)
	for state: String in ["normal", "hover", "pressed", "hover_pressed"]:
		if node.has_theme_stylebox_override(state):
			var box: StyleBox = node.get_theme_stylebox(state)
			box.content_margin_left = 14
			box.content_margin_right = 14
			var flat: StyleBoxFlat = box as StyleBoxFlat
			if flat != null:
				flat.border_width_bottom = 0
				flat.shadow_size = 0
				flat.content_margin_top = 10
				flat.content_margin_bottom = 10


## A rounded card with padding; add children to the returned VBox.
static func card(parent: Node) -> VBoxContainer:
	var panel: PanelContainer = PanelContainer.new()
	# Let touches through, so a finger dragging on a card scrolls the page (PanelContainer stops them by default).
	panel.mouse_filter = Control.MOUSE_FILTER_PASS
	var box: StyleBoxFlat = StyleBoxFlat.new()
	# Over the painted background: a little see-through, rounder, with a soft shadow (storybook cards).
	box.bg_color = Color(CARD, 0.9)
	box.set_corner_radius_all(28)
	box.set_content_margin_all(24)
	box.shadow_color = Color(0, 0, 0, 0.25)
	box.shadow_size = 8
	box.shadow_offset = Vector2(0, 4)
	panel.add_theme_stylebox_override("panel", box)
	parent.add_child(panel)
	var inner: VBoxContainer = VBoxContainer.new()
	inner.add_theme_constant_override("separation", 12)
	panel.add_child(inner)
	return inner


## A full-width row button (a Games-tab family) on the same see-through card as `card`, so its
## words stay easy to read over the painted background.
static func dress_row(button: Button) -> void:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = Color(CARD, 0.9)
	box.set_corner_radius_all(28)
	box.content_margin_left = 24
	box.content_margin_right = 24
	var down: StyleBoxFlat = box.duplicate() as StyleBoxFlat
	down.bg_color = box.bg_color.lightened(0.08)
	for state: String in ["normal", "hover", "focus"]:
		button.add_theme_stylebox_override(state, box)
	for state: String in ["pressed", "hover_pressed"]:
		button.add_theme_stylebox_override(state, down)


static func clear(node: Node) -> void:
	for child: Node in node.get_children():
		node.remove_child(child)
		child.queue_free()


## A stored UTC timestamp ("2026-12-06T21:48:22") as local "2026-12-06 22:48" (this device's time zone).
static func local_date_time(timestamp: String) -> String:
	if timestamp.length() < 16:
		return timestamp
	var bias_minutes: int = int(Time.get_time_zone_from_system().get("bias", 0))
	var unix: int = Time.get_unix_time_from_datetime_string(timestamp) + bias_minutes * 60
	return Time.get_datetime_string_from_unix_time(unix, true).substr(0, 16)


## A stored UTC timestamp as the local date, "2026-12-06".
static func date_of(timestamp: String) -> String:
	return local_date_time(timestamp).substr(0, 10)


static func age_text(age: int) -> String:
	return Loc.t("Age not set") if age <= 0 else Loc.t("Age %d") % age


## The child the parent is looking at (the active child until another is picked).
static func selected_player() -> String:
	if GameState.find_player(_selected_player).is_empty():
		_selected_player = str(GameState.active_player().get("playerId", ""))
	return _selected_player


static func select_player(player_id: String) -> void:
	_selected_player = player_id


## A row of the children's pictures; the selected one has a gold ring. `on_pick(player_id)`.
static func child_picker(players: Array[Dictionary], selected_id: String, on_pick: Callable) -> Control:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	for player: Dictionary in players:
		var button: Button = Button.new()
		button.flat = true
		button.custom_minimum_size = Vector2(100, 100)
		button.tooltip_text = str(player["displayName"])
		var avatar: AvatarView = AvatarView.new()
		avatar.setup(str(player["avatar"]), 96)
		avatar.position = Vector2(2, 2)
		avatar.selected = player["playerId"] == selected_id
		button.add_child(avatar)
		button.pressed.connect(on_pick.bind(str(player["playerId"])))
		row.add_child(button)
	return row


## A row of stat tiles: each item is [value text, caption, colour]. Big number, small caption below.
static func stat_tiles(parent: Node, items: Array) -> HBoxContainer:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	for item: Array in items:
		var tile: PanelContainer = PanelContainer.new()
		tile.mouse_filter = Control.MOUSE_FILTER_PASS
		tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var box: StyleBoxFlat = StyleBoxFlat.new()
		box.bg_color = (item[2] as Color).darkened(0.55)
		box.bg_color.a = 0.55
		box.set_corner_radius_all(14)
		box.content_margin_top = 14
		box.content_margin_bottom = 12
		box.content_margin_left = 8
		box.content_margin_right = 8
		tile.add_theme_stylebox_override("panel", box)
		var inner: VBoxContainer = VBoxContainer.new()
		inner.add_theme_constant_override("separation", 0)
		tile.add_child(inner)
		var value: Label = label(str(item[0]), 44)
		value.autowrap_mode = TextServer.AUTOWRAP_OFF
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		value.add_theme_color_override("font_color", (item[2] as Color).lightened(0.3))
		inner.add_child(value)
		var caption: Label = label(str(item[1]), 22, 0.75)
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		inner.add_child(caption)
		row.add_child(tile)
	parent.add_child(row)
	return row


## A heading that opens and closes the box under it (closed unless `open`). Returns the box.
static func collapsible(parent: Node, title: String, open: bool = false, font_size: int = TEXT_SIZE) -> VBoxContainer:
	var header: Button = Button.new()
	header.toggle_mode = true
	header.flat = true
	header.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	header.alignment = HORIZONTAL_ALIGNMENT_LEFT
	header.custom_minimum_size = Vector2(0, 64)
	header.add_theme_font_size_override("font_size", font_size)
	header.add_theme_color_override("font_color", HEADING)
	header.add_theme_color_override("font_pressed_color", HEADING)
	header.add_theme_color_override("font_hover_pressed_color", HEADING)
	var text: String = Loc.t(title)
	var closed_arrow: String = "◂" if Loc.is_rtl() else "▸"
	var body: VBoxContainer = VBoxContainer.new()
	body.add_theme_constant_override("separation", 12)
	var show: Callable = func(is_open: bool) -> void:
		body.visible = is_open
		header.text = "%s  %s" % ["▾" if is_open else closed_arrow, text]
	header.toggled.connect(show)
	header.button_pressed = open
	show.call(open)
	parent.add_child(header)
	parent.add_child(body)
	return body


## A game's (or family's) picture at `side` px.
static func icon(code_or_game: Variant, side: float = 48.0) -> TextureRect:
	var node: TextureRect = TextureRect.new()
	node.texture = GameCatalog.icon_for(code_or_game) if code_or_game is Dictionary else AvatarView.texture_for(str(code_or_game))
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	node.custom_minimum_size = Vector2(side, side)
	node.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node


## A row: picture, then text that fills the rest (text already translated).
static func icon_row(code_or_game: Variant, text: String, font_size: int = TEXT_SIZE, alpha: float = 1.0) -> HBoxContainer:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	row.add_child(icon(code_or_game, 44.0))
	var words: Label = label(text, font_size, alpha)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(words)
	return row
