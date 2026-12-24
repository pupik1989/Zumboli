extends RefCounted
## The calm storybook look, round 1: each game's area colour, the soft still backgrounds, the flat
## top bar, the progress bars and Animal Sorting's cream card and spots on the ground.

var failures: Array[String] = []
var _host: Node


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func setup(host: Node) -> void:
	_host = host


func test_area_colour_comes_from_the_catalog() -> void:
	check(GameCatalog.color_for("animal-sorting") == Color("#8450c0"), "Animal Sorting is Kisi purple")
	check(GameCatalog.color_for("no-such-game") == AppTheme.INK, "unknown game falls back to ink")


func test_soft_background_is_small_cached_and_calm() -> void:
	var path: String = Art.SORTING_DIR + "G-01_meadow.png"
	var soft: Texture2D = SoftArt.background(path, Vector2(720, 1280))
	check(soft != null, "made a soft copy")
	if soft == null:
		return
	check(maxf(soft.get_width(), soft.get_height()) <= 192.0, "small: %s" % soft.get_size())
	check(SoftArt.background(path, Vector2(720, 1280)) == soft, "cached")
	var src: Image = Art.texture(path).get_image()
	if src.is_compressed():
		src.decompress()
	var a: Color = src.get_pixel(src.get_width() / 2, src.get_height() * 3 / 4)
	var b: Color = soft.get_image().get_pixel(soft.get_width() / 2, soft.get_height() * 3 / 4)
	check(b.s < a.s, "less saturated: %s -> %s" % [a.s, b.s])


func test_soft_background_wide_and_missing() -> void:
	var path: String = Art.SORTING_DIR + "G-01_meadow.png"
	var wide: Texture2D = SoftArt.background(path, Vector2(1280, 720))
	check(wide != null and wide.get_width() > wide.get_height(), "wide area uses the wide picture")
	check(SoftArt.background("res://nope.png", Vector2(720, 1280)) == null, "missing picture -> null")


func test_game_backdrops_are_still() -> void:
	for script_path: String in ["res://scenes/games/stop_and_go/stop_go_backdrop.gd", "res://scenes/games/space_focus/space_backdrop.gd"]:
		var backdrop: Control = (load(script_path) as GDScript).new()
		_host.add_child(backdrop)
		check(backdrop.material == null, "%s has no living shader" % script_path)
		backdrop.queue_free()
	var soft: SoftBackdrop = SoftBackdrop.new()
	soft.art_path = "res://assets/art/backgrounds/B-02_memory_garden.png"
	soft.soft = true
	_host.add_child(soft)
	check(soft.material == null and not soft.is_processing(), "soft SoftBackdrop is still")
	soft.queue_free()


func test_top_bar_is_flat_in_the_area_colour() -> void:
	var bar: HBoxContainer = HBoxContainer.new()
	var home: Button = Button.new()
	home.text = "Home"
	var help: Button = Button.new()
	help.text = "?"
	bar.add_child(home)
	bar.add_child(help)
	_host.add_child(bar)
	var purple: Color = Color("#8450c0")
	BigButton.dress_top_bar(home, help, null, purple)
	for pair: Array in [[home, "home"], [help, "help"]]:
		var button: Button = pair[0]
		var face: FlatRoundFace = button.get_child(0) as FlatRoundFace if button.get_child_count() > 0 else null
		check(button.icon == null and button.text.is_empty(), "no painted face, no word")
		check(face != null and face.kind == pair[1] and face.color == purple, "flat %s face in purple" % pair[1])
	check(home.tooltip_text == "Home", "tooltip kept")
	help.disabled = true
	await _host.get_tree().process_frame
	var help_face: FlatRoundFace = help.get_child(0) as FlatRoundFace if help.get_child_count() > 0 else null
	check(help_face != null and help_face.draw_alpha() < 0.5, "disabled hint dims")
	bar.queue_free()


func test_bars_use_the_area_colour() -> void:
	var dots: ProgressDots = ProgressDots.new()
	dots.area_color = Color("#8450c0")
	check(is_equal_approx(dots.bar_color(ProgressDots.EMPTY).a, 0.35), "empty is faint")
	check(dots.bar_color(ProgressDots.DONE) == Color("#8450c0"), "done is full colour")
	check(is_equal_approx(dots.bar_color(ProgressDots.TRIED).a, 0.6), "tried is lighter")
	dots.free()


func test_twelve_bars_fit_a_narrow_bar_and_fill_from_the_right_in_hebrew() -> void:
	var dots: ProgressDots = ProgressDots.new()
	_host.add_child(dots)
	dots.size = Vector2(240, 54)
	dots.setup(ProgressDots.MAX_DOTS)
	var rects: Array[Rect2] = dots.bar_rects()
	check(rects.size() == 12, "twelve bars")
	if rects.size() == 12:
		check(rects[0].position.x >= 0.0 and rects[11].end.x <= 240.0, "they fit")
		for i: int in 11:
			check(not rects[i].intersects(rects[i + 1]), "bars %d and %d don't overlap" % [i, i + 1])
	dots.layout_direction = Control.LAYOUT_DIRECTION_RTL
	var rtl: Array[Rect2] = dots.bar_rects()
	check(rtl.size() == 12 and rtl[0].position.x > rtl[11].position.x, "RTL: first step on the right")
	dots.queue_free()


func _spot() -> SortBasket:
	var category: SortCategory = SortCategory.new()
	category.name = "farm animals"
	var spot: SortBasket = SortBasket.new()
	_host.add_child(spot)
	spot.setup(category, 0, 150.0, Color("#8450c0"))
	return spot


func test_spot_is_a_circle_on_the_ground() -> void:
	var spot: SortBasket = _spot()
	check(spot.size == Vector2(150, 168), "circle plus shadow: %s" % spot.size)
	check(spot.spot_rect() == Rect2(0, 0, 150, 150), "circle on top")
	check(spot.drop_point().is_equal_approx(spot.get_global_rect().position + Vector2(75, 75)), "cards land in the middle")
	check(spot.get_child_count() == 0, "no basket front layer")
	spot.queue_free()


func test_spot_hint_glows_without_art() -> void:
	var spot: SortBasket = _spot()
	spot.wiggle()
	await _host.get_tree().create_timer(0.3).timeout
	check(spot.glow > 0.5, "glows: %s" % spot.glow)
	await _host.get_tree().create_timer(1.2).timeout
	check(spot.glow == 0.0, "glow fades out")
	spot.queue_free()


func test_sorting_screen_small_kisi_above_the_card() -> void:
	var game: Control = (load("res://scenes/games/animal_sorting/animal_sorting.tscn") as PackedScene).instantiate()
	_host.add_child(game)
	var waited: float = 0.0
	while game.get("_current") == null and waited < 6.0:
		await _host.get_tree().create_timer(0.25).timeout
		waited += 0.25
	var kisi: GameBuddy = (game as MiniGame)._screen.buddy
	check(kisi != null and kisi.is_out(), "Kisi is under the progress bars")
	var card: Control = game.get("_current") as Control
	check(card != null, "a card is out")
	if kisi != null and card != null:
		check(kisi.picture_rect().size.y <= 320.0, "as big as in the other games")
		check(kisi.picture_rect().end.y <= card.get_global_rect().position.y, "above the card")
		for spot: SortBasket in game.get("_baskets"):
			check(not card.get_global_rect().intersects(spot.get_global_rect()), "the card is clear of the spots")
	game.queue_free()


func test_soft_background_is_quick_to_make() -> void:
	# The fastest of three builds, so a moment when the machine is busy doesn't count.
	var took: int = 1 << 30
	for i: int in 3:
		SoftArt.clear_cache()
		var start: int = Time.get_ticks_msec()
		SoftArt.background(Art.STOPGO_DIR + "F-01_evening_park.png", Vector2(720, 1280))
		took = mini(took, Time.get_ticks_msec() - start)
	# About a tenth of what a tablet may take: a game must not stall while opening.
	check(took < 15, "made in %d ms" % took)


func test_cards_are_framed_by_default_and_sorting_has_cream_ones() -> void:
	var view: SortItemView = SortItemView.new()
	check(view.get("cream") == false, "cards are framed by default (games not yet in the calm look)")
	view.free()
	var game: Control = (load("res://scenes/games/animal_sorting/animal_sorting.tscn") as PackedScene).instantiate()
	_host.add_child(game)
	var waited: float = 0.0
	while game.get("_current") == null and waited < 6.0:
		await _host.get_tree().create_timer(0.25).timeout
		waited += 0.25
	var card: Object = game.get("_current")
	check(card != null and card.get("cream") == true, "Animal Sorting's cards are cream")
	game.queue_free()


func test_kisi_stays_clear_of_the_spots_on_a_short_landscape_screen() -> void:
	var game: Control = (load("res://scenes/games/animal_sorting/animal_sorting.tscn") as PackedScene).instantiate()
	_host.add_child(game)
	game.set_anchors_preset(Control.PRESET_TOP_LEFT)
	game.size = Vector2(1280, 420)
	var waited: float = 0.0
	while game.get("_current") == null and waited < 6.0:
		await _host.get_tree().create_timer(0.25).timeout
		waited += 0.25
	await _host.get_tree().process_frame
	var kisi: Control = game.find_child("Kisi", true, false) as Control
	check(kisi != null, "Kisi exists")
	if kisi != null and kisi.visible:
		for spot: SortBasket in game.get("_baskets"):
			check(not kisi.get_global_rect().intersects(spot.get_global_rect()), "Kisi clear of a spot: %s vs %s" % [kisi.get_global_rect(), spot.get_global_rect()])
	game.queue_free()


func test_picture_card_spot_mode_is_a_circle_on_the_ground() -> void:
	var card: PictureCard = PictureCard.new().setup("", Vector2(240, 240))
	_host.add_child(card)
	card.spot = true
	card.ring_color = Color("#8450c0")
	var circle: Rect2 = card.spot_rect()
	check(is_equal_approx(circle.size.x, circle.size.y), "a circle")
	check(circle.end.y < 240.0, "room for the shadow under it: %s" % circle)
	check(is_equal_approx(circle.get_center().x, 120.0), "centred")
	card.queue_free()


func _switch_sort_playing() -> Control:
	var game: Control = (load("res://scenes/games/switch_sort/switch_sort.tscn") as PackedScene).instantiate()
	_host.add_child(game)
	var waited: float = 0.0
	while (game.get("_card") == null or not game.call("is_playing")) and waited < 12.0:
		await _host.get_tree().create_timer(0.25).timeout
		waited += 0.25
	return game


func test_switch_sort_has_spots_a_cream_card_and_kisi() -> void:
	var game: Control = await _switch_sort_playing()
	var spots: Array = game.get("_baskets")
	check(not spots.is_empty(), "spots are out")
	for spot: PictureCard in spots:
		check(spot.spot and spot.ring_color == Color("#8450c0"), "a purple-ringed spot")
	var card: PictureCard = game.get("_card") as PictureCard
	check(card != null and card.face_color == AppTheme.CREAM, "the card is cream")
	var kisi: Control = game.find_child("Kisi", true, false) as Control
	check(kisi != null and kisi.visible, "Kisi is there")
	if kisi != null and card != null:
		check(not kisi.get_global_rect().intersects(card.get_global_rect()), "Kisi clear of the card")
		for spot: PictureCard in spots:
			check(not kisi.get_global_rect().intersects(spot.get_global_rect()), "Kisi clear of a spot")
	var said: String = game.call("_rule_text")
	check(not said.contains("basket") and not said.contains("סל"), "no baskets in what the child hears: %s" % said)
	game.queue_free()


func _pattern_train_playing() -> Control:
	var game: Control = (load("res://scenes/games/pattern_train/pattern_train.tscn") as PackedScene).instantiate()
	_host.add_child(game)
	var waited: float = 0.0
	while (game.get("_cards") as Array).is_empty() and waited < 15.0:
		await _host.get_tree().create_timer(0.25).timeout
		waited += 0.25
	await _host.get_tree().process_frame
	return game


func test_pattern_train_cards_and_wagons_are_calm() -> void:
	var game: Control = await _pattern_train_playing()
	var cards: Array = game.get("_cards")
	check(not cards.is_empty(), "answer cards are out")
	for card: SortItemView in cards:
		check(card.cream, "answer cards are cream")
	var train: TrainView = game.get("_train") as TrainView
	check(train.accent == GameCatalog.color_for("pattern-train"), "the empty wagon is marked in the patterns colour")
	check(TrainView.GLOW_COLOR == AppTheme.GLOW, "the hint glow is the shared glow")
	game.queue_free()


func test_pattern_train_has_nuki_clear_of_the_cards_and_train() -> void:
	var game: Control = await _pattern_train_playing()
	var nuki: Control = game.find_child("Nuki", true, false) as Control
	check(nuki != null and nuki.visible, "Nuki is there")
	if nuki != null:
		for card: SortItemView in game.get("_cards"):
			check(not nuki.get_global_rect().intersects(card.get_global_rect()), "Nuki clear of a card")
		var train: TrainView = game.get("_train") as TrainView
		check(nuki.get_global_rect().end.y <= train.get_global_rect().position.y, "Nuki above the train")
	game.queue_free()


## The home page without a scene change: a chosen child who has an age (as test_two_door_home).
func _home(screen: Vector2) -> Control:
	GameState.player_chosen = true
	while not GameState.child_needing_setup().is_empty():
		var ageless: Dictionary = GameState.child_needing_setup()
		GameState.update_player(str(ageless["playerId"]), str(ageless["displayName"]), 6, str(ageless["avatar"]), "")
	var menu: Control = (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	_host.add_child(menu)
	menu.set_anchors_preset(Control.PRESET_TOP_LEFT)
	menu.position = Vector2.ZERO
	menu.size = screen
	for i: int in 4:
		await _host.get_tree().process_frame
	return menu


func test_home_is_calm_cream_doors_on_a_still_soft_page() -> void:
	var chosen: bool = GameState.player_chosen
	var menu: Control = await _home(Vector2(720, 1280))
	var backdrop: SoftBackdrop = menu.get_node("Background") as SoftBackdrop
	check(backdrop.soft and not backdrop.living and not backdrop.sky_life, "a soft, still page (no moving sky)")
	for door_name: String in ["AdventureDoor", "GamesDoor"]:
		var door: Button = menu.find_child(door_name, true, false) as Button
		var skin: StyleBoxFlat = door.get_theme_stylebox("normal") as StyleBoxFlat
		check(skin.bg_color == AppTheme.CREAM, "%s is a cream card: %s" % [door_name, skin.bg_color])
		var word: Label = door.get_parent().get_child(1) as Label
		check(word.get_theme_color("font_color") == AppTheme.INK and word.get_theme_constant("outline_size") == 0,
			"%s's word is plain ink" % door_name)
	menu.queue_free()
	GameState.player_chosen = chosen


func test_home_door_words_fit_a_landscape_screen() -> void:
	var chosen: bool = GameState.player_chosen
	# A wide tablet: the 720 x 1280 layout stretched ("expand") keeps 1280 px of height.
	for screen: Vector2 in [Vector2(1280, 720), Vector2(2276, 1280)]:
		await _home_words_fit(screen)
	GameState.player_chosen = chosen


func _home_words_fit(screen: Vector2) -> void:
	var menu: Control = await _home(screen)
	for door_name: String in ["AdventureDoor", "GamesDoor"]:
		var word: Label = (menu.find_child(door_name, true, false) as Control).get_parent().get_child(1) as Label
		var rect: Rect2 = word.get_global_rect()
		check(rect.end.y <= screen.y, "%s: %s word on screen: %s" % [screen, door_name, rect])
	menu.queue_free()


func test_growing_pattern_plants_fit_and_compare_fairly() -> void:
	var game_script: GDScript = load("res://scenes/games/growing_pattern/growing_pattern.gd")
	for max_count: int in [4, 5, 8, 10]:
		for room: float in [110.0, 160.0, 240.0]:
			var spots: Vector2 = game_script.call("_flower_steps", room, 120.0, max_count)
			check(spots.x > 0.0 and spots.y > 0.0, "%d flowers in %d px have a size" % [max_count, room])
			check(spots.x * (max_count - 1) + spots.y * 1.05 <= room + 0.5, "%d flowers fit in %d px" % [max_count, room])
	var game: Control = (load("res://scenes/games/growing_pattern/growing_pattern.tscn") as PackedScene).instantiate()
	_host.add_child(game)
	var waited: float = 0.0
	while (game.get("_choices") as Array).is_empty() and waited < 15.0:
		await _host.get_tree().create_timer(0.25).timeout
		waited += 0.25
	var cards: Array = (game.get("_row") as Array) + (game.get("_choices") as Array)
	check(cards.size() >= 6, "the plants are out")
	var gap: PictureCard = game.get("_gap") as PictureCard
	for card: PictureCard in cards:
		check(card.size.round() == (cards[0] as PictureCard).size.round(), "every card is the same size")
		if card != gap:
			check(card.face_color == AppTheme.CREAM, "plants are on cream cards")
	check(gap != null and gap.outline == GameCatalog.color_for("growing-pattern"), "the empty place is marked in the area's colour")
	game.queue_free()


func test_maze_hedges_stand_out_and_are_drawn_once() -> void:
	var game_script: GDScript = load("res://scenes/games/maze_mouse/maze_mouse.gd")
	var ground: GDScript = game_script.get_script_constant_map()["MazeGround"]
	var colors: Dictionary = ground.get_script_constant_map()
	var gap: float = (colors["GROUND"] as Color).get_luminance() - (colors["HEDGE"] as Color).get_luminance()
	check(gap > 0.3, "the hedge is clearly darker than the ground (%.2f)" % gap)
	# Two squares side by side with a wall between them: 6 outer walls and the shared one, once.
	var cells: Dictionary[Vector2i, int] = {Vector2i(0, 0): 15, Vector2i(1, 0): 15}
	var walls: Array = ground.call("walls_of", cells)
	check(walls.size() == 7, "a shared wall counts once (%d walls)" % walls.size())
	cells = {Vector2i(0, 0): 15 & ~2, Vector2i(1, 0): 15 & ~8}
	walls = ground.call("walls_of", cells)
	check(walls.size() == 6, "an open way has no wall (%d walls)" % walls.size())


func test_hold_button_is_flat_and_only_signals_are_coloured() -> void:
	var game: Control = (load("res://scenes/games/hold_let_go/hold_let_go.tscn") as PackedScene).instantiate()
	_host.add_child(game)
	await _host.get_tree().process_frame
	var states: Dictionary = (game.get_script() as GDScript).get_script_constant_map()["Pad"]
	game.call("_make_pad")
	var pad: Control = game.get("_pad") as Control
	check(pad.get("accent") == GameCatalog.color_for("hold-let-go"), "the rim is in the area's colour")
	for state: String in ["WAITING", "DONE"]:
		game.call("_set_pad", states[state])
		check(pad.get("color") == AppTheme.CREAM and not pad.get("signalling"), "%s: a cream button" % state)
		check(int(pad.get("symbol")) == 0, "%s: no symbol" % state)
	var symbols: Array[int] = []
	for state: String in ["GREEN", "YELLOW", "RED"]:
		game.call("_set_pad", states[state])
		check(pad.get("color") != AppTheme.CREAM and pad.get("signalling"), "%s: a full colour" % state)
		var symbol: int = int(pad.get("symbol"))
		check(symbol != 0 and not symbols.has(symbol), "%s: its own symbol" % state)
		symbols.append(symbol)
	game.queue_free()


func test_mirror_line_is_in_the_area_colour_and_centred() -> void:
	var game: Control = (load("res://scenes/games/mirror_picture/mirror_picture.tscn") as PackedScene).instantiate()
	_host.add_child(game)
	await _host.get_tree().process_frame
	game.call("_build", 3, 2, 3, true)
	var line: Control = game.get("_line") as Control
	check(line.get("color") == GameCatalog.color_for("mirror-picture"), "the mirror line is in the area's colour")
	var cells: Array = game.get("_cells")
	var left: Rect2 = (cells[1] as PictureCard).get_rect()
	var right: Rect2 = (cells[2] as PictureCard).get_rect()
	check(absf(line.get_rect().get_center().x - (left.end.x + right.position.x) / 2.0) < 0.5, "it is halfway between the two sides")
	game.queue_free()


func test_spot_difference_things_never_overlap() -> void:
	var game: Control = (load("res://scenes/games/spot_difference/spot_difference.tscn") as PackedScene).instantiate()
	_host.add_child(game)
	await _host.get_tree().process_frame
	for count: int in [4, 5, 6, 7, 8, 10]:
		game.call("_build", count, 2, false)
		var panel: Rect2 = game.call("_panel", true)
		var rects: Array[Rect2] = []
		for thing: Dictionary in game.get("_things"):
			rects.append((thing["top"] as Control).get_rect())
			check(thing["bottom"] == null or (thing["bottom"] as Control).size.is_equal_approx((thing["top"] as Control).size), "the same size in both pictures")
		check(rects.size() == count, "%d things" % count)
		for i: int in rects.size():
			check(panel.grow(0.5).encloses(rects[i]), "%d things: each is inside its picture" % count)
			for j: int in i:
				check(not rects[i].grow(-0.5).intersects(rects[j]), "%d things: none overlap" % count)
	game.queue_free()


func test_game_list_is_calm() -> void:
	var before: String = GameState.picker_family
	GameState.picker_family = "patterns"
	var screen: Control = (load("res://scenes/family_picker.tscn") as PackedScene).instantiate()
	_host.add_child(screen)
	await _host.get_tree().process_frame
	var backdrop: SoftBackdrop = screen.get_node("Background") as SoftBackdrop
	check(backdrop.soft and not backdrop.living and not backdrop.sky_life, "a soft, still page")
	var area: Color = GameCatalog.find_family("patterns")["color"]
	var cards: Array[Node] = (screen.get("games_box") as Node).get_children()
	check(not cards.is_empty(), "a card per game")
	for card: Node in cards:
		var skin: StyleBoxFlat = (card as Button).get_theme_stylebox("normal") as StyleBoxFlat
		check(skin != null and skin.bg_color == AppTheme.CREAM, "each game is on a cream card")
		check(skin != null and skin.border_color == area, "its lip is in the area's colour")
	var faces: Array[Node] = (screen.get("top_bar") as Node).find_children("*", "FlatRoundFace", true, false)
	check(faces.size() == 1 and (faces[0] as FlatRoundFace).kind == "home", "the flat round Home button")
	screen.queue_free()
	GameState.picker_family = before


func test_whos_playing_is_calm() -> void:
	var chosen: bool = GameState.player_chosen
	GameState.player_chosen = true  # opened from the home screen: it has a Home button
	var screen: Control = (load("res://scenes/player_select.tscn") as PackedScene).instantiate()
	_host.add_child(screen)
	screen.set_anchors_preset(Control.PRESET_TOP_LEFT)
	screen.size = Vector2(720, 1280)
	await _host.get_tree().process_frame
	var backdrop: SoftBackdrop = screen.get_node("Background") as SoftBackdrop
	check(backdrop.soft and not backdrop.living and not backdrop.sky_life, "a soft, still page")
	var title: Label = screen.find_child("Title", true, false) as Label
	check(title.get_theme_color("font_color") == AppTheme.INK and title.get_theme_constant("outline_size") == 0, "the title is plain ink")
	var grid: GridContainer = screen.find_child("Grid", true, false) as GridContainer
	check(grid.get_child_count() > 0, "a picture per child")
	for choice: Node in grid.get_children():
		var button: Button = choice.get_child(0) as Button
		var skin: StyleBoxFlat = button.get_theme_stylebox("normal") as StyleBoxFlat
		check(skin != null and skin.bg_color == AppTheme.CREAM, "each child's picture is on a cream card")
		var name_label: Label = choice.get_child(1) as Label
		check(name_label.get_theme_color("font_color") == AppTheme.INK and name_label.get_theme_constant("outline_size") == 0, "names in plain ink")
	check(HoldButton.SKIN_COLOR == AppTheme.CREAM and HoldButton.TEXT_COLOR == AppTheme.INK, "the hold button is a flat cream pill with ink words")
	check(not screen.find_children("*", "FlatRoundFace", true, false).is_empty(), "Home is the flat cream round button")
	screen.queue_free()
	GameState.player_chosen = chosen


func test_games_island_has_cream_name_tags_and_a_flat_home() -> void:
	for family: Dictionary in GameCatalog.FAMILIES:
		var style: StyleBoxFlat = HomeMap.tag_style(str(family["id"]))
		check(style.bg_color == AppTheme.CREAM, "%s: a cream tag" % family["id"])
		check(Color(style.border_color, 1.0) == family["color"], "%s: ringed in its area colour" % family["id"])
	check(HomeMap.TAG_TEXT == AppTheme.INK, "tag words in ink")
	var island: Control = (load("res://scenes/games_island.tscn") as PackedScene).instantiate()
	_host.add_child(island)
	await _host.get_tree().process_frame
	check(not island.find_children("*", "FlatRoundFace", true, false).is_empty(), "Home is the flat cream round button")
	island.queue_free()


func test_adventure_path_has_soft_sides_on_a_wide_screen() -> void:
	var path: Dictionary = Adventure.empty_path(1234)
	for width: float in [720.0, 2276.0]:
		var view: PathView = PathView.new()
		_host.add_child(view)
		view.size = Vector2(width, 100)
		view.setup(Adventure.new(path, ""))
		view.size = Vector2(width, view.custom_minimum_size.y)
		await _host.get_tree().process_frame
		var sides: Control = view.get_node_or_null("SoftSides") as Control
		check(sides != null, "%d: a soft sides layer" % width)
		if sides != null:
			check(sides.visible == (width > 900.0), "%d: shown only when the page is narrower than the screen" % width)
		var soft: Texture2D = view.side_texture(0)
		check(soft is ImageTexture and soft.get_width() <= int(SoftArt.SIDE), "%d: the sides are the page's soft copy" % width)
		view.queue_free()


func test_adventure_path_buttons_are_calm() -> void:
	check(PathMap.SKIP_COLOR == AppTheme.CREAM, "Skip is a quiet cream button")
	var map: Control = (load("res://scenes/path/path_map.tscn") as PackedScene).instantiate()
	_host.add_child(map)
	await _host.get_tree().process_frame
	check(not map.find_children("*", "FlatRoundFace", true, false).is_empty(), "Home is the flat cream round button")
	map.queue_free()


func test_adventure_path_soft_sides_are_made_only_near_the_screen() -> void:
	SoftArt.clear_cache()
	var path: Dictionary = Adventure.empty_path(1234)
	path["step"] = 40
	var view: PathView = PathView.new()
	_host.add_child(view)
	view.size = Vector2(2276, 100)
	view.setup(Adventure.new(path, ""))
	view.size = Vector2(2276, view.custom_minimum_size.y)
	await _host.get_tree().process_frame
	var near: Vector2i = view.side_pages()
	check(near.y - near.x + 1 <= 4, "sides only for the pages on screen (and one each way): %s of %d" % [near, view.layout().page_count()])
	var start: int = Time.get_ticks_msec()
	for page: int in range(near.x, near.y + 1):
		view.side_texture(page)
	var took: int = Time.get_ticks_msec() - start
	check(took < 25, "soft sides for the screen made in %d ms" % took)
	view.queue_free()


func test_adventure_path_soft_sides_cover_the_joins_between_pages() -> void:
	var view: PathView = PathView.new()
	_host.add_child(view)
	view.size = Vector2(2276, 100)
	view.setup(Adventure.new(Adventure.empty_path(1234), ""))
	view.size = Vector2(2276, view.custom_minimum_size.y)
	var lay: PathLayout = view.layout()
	var covered: Array[Rect2] = view.side_rects()
	for page: int in lay.pages - 1:
		var gap_top: float = lay.page_rect(page + 1).end.y
		var gap_bottom: float = lay.page_rect(page).position.y
		var middle: float = (gap_top + gap_bottom) / 2.0
		var inside: bool = false
		for rect: Rect2 in covered:
			inside = inside or (middle >= rect.position.y and middle <= rect.end.y)
		check(inside, "the join above page %d (y %d) has soft sides" % [page, middle])
	view.queue_free()


func test_parent_area_is_calm_but_stays_dark() -> void:
	var holder: Control = Control.new()
	var wash: ColorRect = ColorRect.new()
	holder.add_child(wash)
	_host.add_child(holder)
	AppTheme.dress_parent_backdrop(wash)
	var painting: SoftBackdrop = holder.get_node("Painting") as SoftBackdrop
	check(painting.soft and not painting.living, "the painting behind is soft and still")
	check(wash.color.a > 0.0 and wash.color.get_luminance() < 0.3, "the dark Ocean wash stays")
	holder.queue_free()
	for node: Button in [ParentUi.button("Save"), ParentUi.toggle("Progress"), ParentUi.button("Delete", true)]:
		check(node.get_theme_constant("outline_size") == 0, "%s: words without an outline" % node.text)
		var skin: StyleBoxFlat = node.get_theme_stylebox("normal") as StyleBoxFlat
		check(skin.border_width_bottom == 0 and skin.shadow_size == 0, "%s: a flat pill, no rim" % node.text)
		node.free()
	var area: Control = (load("res://scenes/parent/parent_area.tscn") as PackedScene).instantiate()
	_host.add_child(area)
	await _host.get_tree().process_frame
	check(not area.find_children("*", "FlatRoundFace", true, false).is_empty(), "Home is the flat cream round button")
	area.queue_free()
