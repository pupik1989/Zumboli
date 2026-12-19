class_name ParentArea
extends Control
## The parent area (opened from the main menu through the hold-to-open parent gate).
## Tabs: Progress (per child), Games (what each game practises and how it fits the child),
## Children (add / edit / reset / delete, reset or delete everything), Settings (language, sounds,
## spoken instructions with speed and volume, daily play time; in debug builds also the admin
## Design card: font, text size, colours), About (privacy and credits, including the Twemoji CC-BY credit and the Godot Engine licence).

const _MENU_SCENE: String = "res://scenes/main_menu.tscn"
const _TABS: Array[String] = ["Progress", "Games", "Children", "Settings", "About"]
const _CC_BY_URL: String = "https://creativecommons.org/licenses/by/4.0/"
const _TWEMOJI_URL: String = "https://github.com/jdecked/twemoji"

@export var back_button: Button
@export var tabs_box: HBoxContainer
@export var content: VBoxContainer
@export var scroll: ScrollContainer
@export var background: ColorRect
@export var margin: MarginContainer

## The widest the parent screens get (a wide computer window keeps them in a centred column).
const _MAX_WIDTH: float = 1000.0
const _SIDE_MARGIN: int = 24

## Set by start_add_child(): open straight into the add-a-child form, and go back to this scene
## (instead of the menu) when it is saved or left. Used once, then cleared.
static var _add_child_return: String = ""

var _return_scene: String = _MENU_SCENE
var _tab_buttons: Array[Button] = []
var _tab: int = 0


func _ready() -> void:
	back_button.pressed.connect(_go_back)
	AppTheme.dress_parent_backdrop(background)
	resized.connect(_fit_width)
	_fit_width()
	BigButton.dress_round(back_button, "I-07_home")
	# Five tabs share one row, so their words are a little smaller and closer together.
	tabs_box.add_theme_constant_override("separation", 6)
	for i: int in _TABS.size():
		var button: Button = ParentUi.toggle(_TABS[i])
		button.add_theme_font_size_override("font_size", 24)
		button.set_meta("tab", _TABS[i])
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(show_tab.bind(i))
		tabs_box.add_child(button)
		_tab_buttons.append(button)
	if _add_child_return.is_empty():
		show_tab(0)
		return
	_return_scene = _add_child_return
	_add_child_return = ""
	show_tab(2)
	var panel: ChildrenPanel = content.get_child(0) as ChildrenPanel
	panel.open_new_child()
	panel.editor_closed.connect(_go_back)


## On a screen wider than _MAX_WIDTH, the side margins grow so the content stays a centred column.
func _fit_width() -> void:
	var extra: int = maxi(0, int((size.x - _MAX_WIDTH) / 2.0))
	margin.add_theme_constant_override("margin_left", _SIDE_MARGIN + extra)
	margin.add_theme_constant_override("margin_right", _SIDE_MARGIN + extra)


## The next time the parent area opens, it opens the add-a-child form and returns to `return_scene`.
static func start_add_child(return_scene: String) -> void:
	_add_child_return = return_scene


## Opens a tab; on the Games tab, `focus_game` scrolls to that game's card.
func show_tab(index: int, focus_game: String = "") -> void:
	_tab = index
	for i: int in _tab_buttons.size():
		_style_tab(_tab_buttons[i], i == index)
	ParentUi.clear(content)
	scroll.scroll_vertical = 0
	match index:
		0:
			var progress: ProgressPanel = ProgressPanel.new()
			progress.about_requested.connect(func(game_id: String) -> void: show_tab.call_deferred(1, game_id))
			content.add_child(progress)
		1:
			var games: GamesPanel = GamesPanel.new()
			content.add_child(games)
			if not focus_game.is_empty():
				_scroll_to_card.call_deferred(games, focus_game)
		2:
			content.add_child(ChildrenPanel.new())
		3:
			_build_settings()
		_:
			_build_about()


func _scroll_to_card(games: GamesPanel, game_id: String) -> void:
	await get_tree().process_frame
	# Opening the card's family shows it; wait for that layout before reading its position.
	var card: Control = games.card_for(game_id)
	await get_tree().process_frame
	await get_tree().process_frame
	if card != null and is_instance_valid(card) and is_instance_valid(games):
		scroll.scroll_vertical = int(card.get_global_rect().position.y - content.get_global_rect().position.y)


## The open tab (or chosen language) shows as the gold pill.
func _style_tab(button: Button, selected: bool) -> void:
	button.set_pressed_no_signal(selected)


func _build_settings() -> void:
	var language: VBoxContainer = ParentUi.card(content)
	language.add_child(ParentUi.heading("Language"))
	var codes: Array = Array(Loc.LANGUAGES)
	var names: Array = codes.map(func(code: String) -> String: return str(Loc.NAMES[code]))
	language.add_child(_choice_row(codes, names, Loc.current(), _set_language, false))
	language.add_child(ParentUi.label("For the games, the spoken prompts and these screens.", 24, 0.7))

	var picture: VBoxContainer = ParentUi.card(content)
	picture.add_child(ParentUi.heading("Picture quality"))
	picture.add_child(_choice_row([false, true], ["Normal", "Sharp"], GameState.settings.picture_sharp(),
		GameState.settings.set_picture_sharp))
	picture.add_child(ParentUi.label("Sharp shows the pictures in the screen's full detail. Normal uses less battery on older tablets.", 24, 0.7))

	var sound: VBoxContainer = ParentUi.card(content)
	sound.add_child(ParentUi.heading("Sounds"))
	sound.add_child(_on_off_row(GameState.settings.sound_on(), GameState.settings.set_sound_on))
	sound.add_child(ParentUi.label("Music notes and sound effects in the games. Some games are played by ear, so they need sound.", 24, 0.7))
	sound.add_child(ParentUi.label("Volume"))
	sound.add_child(_choice_row(Array(Sounds.LEVELS_DB), ["Quiet", "Normal", "Loud"], GameState.settings.effects_volume(),
		GameState.settings.set_effects_volume))
	var try_sound: Button = ParentUi.button("Try the sound")
	try_sound.pressed.connect(Sounds.preview)
	sound.add_child(try_sound)

	var music: VBoxContainer = ParentUi.card(content)
	music.add_child(ParentUi.heading("Background music"))
	music.add_child(_on_off_row(GameState.settings.music_on(), GameState.settings.set_music_on))
	music.add_child(ParentUi.label("Soft music on the menus and under the games. It stays quiet in the games played by ear.", 24, 0.7))
	music.add_child(ParentUi.label("Volume"))
	music.add_child(_choice_row(Array(Sounds.LEVELS_DB), ["Quiet", "Normal", "Loud"], GameState.settings.music_volume(),
		GameState.settings.set_music_volume))

	var voice: VBoxContainer = ParentUi.card(content)
	voice.add_child(ParentUi.heading("Spoken instructions"))
	voice.add_child(_on_off_row(GameState.settings.voice_on(), GameState.settings.set_voice_on))
	voice.add_child(ParentUi.label("The games say what to do out loud.", 24, 0.7))
	voice.add_child(ParentUi.label("Speed"))
	voice.add_child(_choice_row(Array(Speech.RATES), ["Slow", "Normal", "Fast"], GameState.settings.voice_rate(),
		GameState.settings.set_voice_rate))
	voice.add_child(ParentUi.label("Volume"))
	voice.add_child(_choice_row(Array(Speech.VOLUMES), ["Quiet", "Normal", "Loud"], GameState.settings.voice_volume(),
		GameState.settings.set_voice_volume))
	var listen: Button = ParentUi.button("Try the voice")
	listen.pressed.connect(func() -> void:
		Speech.stop()
		Speech.say(Loc.t("Let's play again!")))
	voice.add_child(listen)

	var play: VBoxContainer = ParentUi.card(content)
	play.add_child(ParentUi.heading("Daily play time"))
	var limits: Array = Array(AppSettings.PLAY_LIMITS)
	var limit_names: Array = limits.map(func(minutes: int) -> String:
		return Loc.t("Off") if minutes == 0 else Loc.t("%d min") % minutes)
	play.add_child(_choice_row(limits, limit_names, GameState.settings.play_limit_minutes(),
		GameState.settings.set_play_limit_minutes))
	play.add_child(ParentUi.label("For each child, per day. A game that has started is never cut off; once the time is used up, the home screen says it's time for a break.", 24, 0.7))
	for player: Dictionary in GameState.players():
		var minutes: int = floori(GameState.minutes_played_today(str(player["playerId"])))
		play.add_child(ParentUi.label(Loc.t("%s today: %d min") % [str(player["displayName"]), minutes], 24, 0.85))

	if OS.is_debug_build():
		_build_design()


## Admin only (debug builds, not in the store app): try the look. Font and colour choices are shown
## in their own font or colour; every choice changes the screens at once and is remembered.
func _build_design() -> void:
	var card: VBoxContainer = ParentUi.card(content)
	card.add_child(ParentUi.heading("Design (admin)"))
	card.add_child(ParentUi.label("Only while testing; the store app doesn't show this. Pick a font, then walk through the screens.", 24, 0.7))
	var current: String = GameState.settings.font_name()
	var weight: int = GameState.settings.font_weight()
	card.add_child(ParentUi.label("Font"))
	var fonts: GridContainer = GridContainer.new()
	fonts.columns = 2
	fonts.add_theme_constant_override("h_separation", 12)
	fonts.add_theme_constant_override("v_separation", 12)
	for font_name: String in AppFont.OPTIONS:
		var choice: Button = ParentUi.toggle(font_name + " · אבג")
		choice.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		choice.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		choice.add_theme_font_override("font", AppFont.preview(font_name, weight))
		_style_tab(choice, font_name == current)
		choice.pressed.connect(_set_font.bind(font_name, weight))
		fonts.add_child(choice)
	card.add_child(fonts)
	var weights: Array = AppFont.weights_for(current)
	if weights.is_empty():
		card.add_child(ParentUi.label(Loc.t("%s has one weight.") % current, 24, 0.7))
	else:
		card.add_child(ParentUi.label("Weight"))
		var row: HBoxContainer = _choice_row(weights, weights.map(func(value: int) -> String: return str(value)),
			weight, func(value: int) -> void: _set_font(current, value), false)
		for i: int in row.get_child_count():
			(row.get_child(i) as Button).add_theme_font_override("font", AppFont.preview(current, int(weights[i])))
		card.add_child(row)

	card.add_child(ParentUi.label("Text size"))
	var scales: Array = Array(AppFont.TEXT_SCALES)
	card.add_child(_choice_row(scales, scales.map(func(value: float) -> String: return "%d%%" % roundi(value * 100.0)),
		GameState.settings.text_scale(), GameState.settings.set_text_scale))

	card.add_child(ParentUi.label("Colours"))
	var palettes: GridContainer = GridContainer.new()
	palettes.columns = 2
	palettes.add_theme_constant_override("h_separation", 12)
	palettes.add_theme_constant_override("v_separation", 12)
	for palette: String in AppTheme.PALETTES:
		# Each choice in its own colours (its button colour, gold-like "on" colour when chosen).
		var colors: Dictionary = AppTheme.PALETTES[palette]
		var choice: Button = ParentUi.button(palette)
		choice.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		choice.text = palette
		choice.toggle_mode = true
		choice.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		BigButton.dress_toggle(choice, colors["button"], colors["on"], ParentUi.TEXT_SIZE)
		choice.set_pressed_no_signal(palette == AppTheme.current)
		choice.pressed.connect(func() -> void:
			GameState.settings.set_palette(palette)
			background.color = AppTheme.parent_wash()
			_rebuild_keeping_scroll())
		palettes.add_child(choice)
	card.add_child(palettes)
	card.add_child(ParentUi.label("Colours change the parent screens and the Home button after a game; the child screens keep their pictures.", 22, 0.6))


func _set_font(font_name: String, weight: int) -> void:
	GameState.settings.set_font(font_name, weight)
	_rebuild_keeping_scroll()


## Rebuilds the open tab (to show a new choice) where the parent was looking.
func _rebuild_keeping_scroll() -> void:
	var scrolled: int = scroll.scroll_vertical
	show_tab(_tab)
	await get_tree().process_frame
	await get_tree().process_frame
	scroll.scroll_vertical = scrolled


## A row of choices; the one equal to `current` is gold. `apply(value)` saves a pick; then the row
## updates in place, or (not `in_place`) the whole tab is rebuilt, for choices that change more of it.
func _choice_row(values: Array, labels: Array, current: Variant, apply: Callable, in_place: bool = true) -> HBoxContainer:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	var buttons: Array[Button] = []
	for i: int in values.size():
		var button: Button = ParentUi.toggle(str(labels[i]))
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.clip_text = true
		_style_tab(button, _same(values[i], current))
		row.add_child(button)
		buttons.append(button)
	for i: int in values.size():
		var value: Variant = values[i]
		buttons[i].pressed.connect(func() -> void:
			apply.call(value)
			if in_place:
				for j: int in buttons.size():
					_style_tab(buttons[j], j == i)
			else:
				_rebuild_keeping_scroll())
	return row


func _on_off_row(on: bool, apply: Callable) -> HBoxContainer:
	return _choice_row([true, false], ["On", "Off"], on, apply)


static func _same(a: Variant, b: Variant) -> bool:
	if (a is float or a is int) and (b is float or b is int):
		return absf(float(a) - float(b)) < 0.001
	return a == b


func _build_about() -> void:
	var about: VBoxContainer = ParentUi.card(content)
	about.add_child(ParentUi.heading("What this app is"))
	about.add_child(ParentUi.label("Short, playful games to practise attention, stopping and waiting, sorting, and remembering, for children aged 4 to 8. The games get easier or harder on their own to stay comfortable."))
	about.add_child(ParentUi.label("It is a practice tool, not a medical or diagnostic tool. The numbers in Progress show practice, not ability.", ParentUi.TEXT_SIZE, 0.7))

	var privacy: VBoxContainer = ParentUi.card(content)
	privacy.add_child(ParentUi.heading("Privacy"))
	privacy.add_child(ParentUi.label("Everything stays on this device. Nothing is sent over the internet, and there are no accounts and no ads."))
	privacy.add_child(ParentUi.label("For each child the app stores: the name or nickname you enter, age, picture, game results (levels, taps, and how long a game took), and how far their picture story got. The camera is not used."))
	privacy.add_child(ParentUi.label("You can delete one child or everything under Children.", ParentUi.TEXT_SIZE, 0.7))

	var credits: VBoxContainer = ParentUi.card(content)
	credits.add_child(ParentUi.heading("Credits"))
	credits.add_child(ParentUi.label("Pictures: Twemoji by Twitter, Inc and other contributors, licensed under CC-BY 4.0."))
	var links: HBoxContainer = HBoxContainer.new()
	links.add_theme_constant_override("separation", 16)
	var licence: Button = ParentUi.button("CC-BY 4.0 licence")
	licence.pressed.connect(OS.shell_open.bind(_CC_BY_URL))
	var twemoji: Button = ParentUi.button("Twemoji project")
	twemoji.pressed.connect(OS.shell_open.bind(_TWEMOJI_URL))
	links.add_child(licence)
	links.add_child(twemoji)
	credits.add_child(links)
	credits.add_child(ParentUi.label("Font: Fredoka by The Fredoka Project Authors, licensed under the SIL Open Font License 1.1."))
	credits.add_child(ParentUi.label("Made with Godot Engine.", ParentUi.TEXT_SIZE, 0.7))
	var engine_button: Button = ParentUi.button("Show Godot Engine licence")
	credits.add_child(engine_button)
	engine_button.pressed.connect(_show_engine_licence.bind(credits, engine_button))


func _show_engine_licence(box: VBoxContainer, button: Button) -> void:
	button.queue_free()
	box.add_child(ParentUi.label(Engine.get_license_text(), 20, 0.7))


## Switches the app's language and rebuilds this screen in it (the tab labels, then the open tab).
func _set_language(code: String) -> void:
	GameState.settings.set_language(code)
	for button: Button in _tab_buttons:
		button.text = Loc.t(str(button.get_meta("tab")))
	show_tab(_tab)


## Android Back: like the Back button (see _on_phone_back).
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_on_phone_back.call_deferred()


## Phone Back closes an open child form first, then leaves the parent area.
func _on_phone_back() -> void:
	for child: Node in content.get_children():
		if child is ChildrenPanel and (child as ChildrenPanel).close_editor():
			return
	_go_back()


func _go_back() -> void:
	Juice.change_scene(self, _return_scene, false)
