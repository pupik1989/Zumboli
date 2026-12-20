class_name ProgressPanel
extends VBoxContainer
## Parent area, "Progress": what one child has practised. Sessions, time played, how far they are
## on the Adventure path, and per game the current level, how it changed, and recent sessions as a
## small chart. Wording describes practice
## and progress only, never ability or any condition (see docs/07-parent-dashboard.md).

## A game card's "About this game" button: open the Games tab at that game.
signal about_requested(game_id: String)

const _RECENT: int = 10
const _HISTORY_PAGE: int = 10

var _player_id: String = ""
var _history_shown: int = _HISTORY_PAGE
var _history_box: VBoxContainer = null


func _ready() -> void:
	add_theme_constant_override("separation", 24)
	_player_id = ParentUi.selected_player()
	_build()


func _build() -> void:
	ParentUi.clear(self)
	var players: Array[Dictionary] = GameState.players()
	if players.size() > 1:
		add_child(ParentUi.child_picker(players, _player_id, _show_player))
	var player: Dictionary = GameState.find_player(_player_id)
	if player.is_empty():
		return
	var all_results: Array[Dictionary] = GameState.results_for(_player_id)
	_add_header(player, all_results)
	_add_week_card(all_results)
	_add_games_card()
	_add_path_card()
	if not all_results.is_empty():
		var history_card: VBoxContainer = ParentUi.card(self)
		var history: VBoxContainer = ParentUi.collapsible(history_card, "Session history", false, 32)
		history.add_child(ParentUi.label("Every session, newest first.", 24, 0.7))
		_history_box = VBoxContainer.new()
		_history_box.add_theme_constant_override("separation", 12)
		history.add_child(_history_box)
		_fill_history()


## The child's picture and name, then three big numbers: games, time, last played.
func _add_header(player: Dictionary, all_results: Array[Dictionary]) -> void:
	var card: VBoxContainer = ParentUi.card(self)
	var top: HBoxContainer = HBoxContainer.new()
	top.add_theme_constant_override("separation", 20)
	var avatar: AvatarView = AvatarView.new()
	avatar.setup(str(player.get("avatar", "")), 96)
	avatar.custom_minimum_size = Vector2(96, 96)
	top.add_child(avatar)
	var names: VBoxContainer = VBoxContainer.new()
	names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	names.alignment = BoxContainer.ALIGNMENT_CENTER
	names.add_child(ParentUi.heading(str(player["displayName"])))
	names.add_child(ParentUi.label(ParentUi.age_text(int(player.get("age", 0))), 24, 0.7))
	top.add_child(names)
	card.add_child(top)
	if all_results.is_empty():
		card.add_child(ParentUi.label("No games played yet."))
		return
	var seconds: float = 0.0
	var last_played: String = ""
	for result: Dictionary in all_results:
		seconds += float(result.get("durationSeconds", 0.0))
		last_played = maxs(last_played, str(result.get("startedAt", "")))
	var path_step: int = GameState.adventure_view(_player_id).current()
	ParentUi.stat_tiles(card, [
		[str(all_results.size()), Loc.t("games played"), AppTheme.family("attention")],
		[_minutes_text(seconds), Loc.t("minutes in all"), AppTheme.family("stopping")],
		[str(path_step), Loc.t("stops finished"), AppTheme.family("sorting")],
	])
	card.add_child(ParentUi.label(Loc.t("Last played: %s") % ParentUi.date_of(last_played), 22, 0.6))


static func maxs(a: String, b: String) -> String:
	return a if a > b else b


static func _minutes_text(seconds: float) -> String:
	return str(roundi(seconds / 60.0))


func _show_player(player_id: String) -> void:
	_player_id = player_id
	ParentUi.select_player(player_id)
	_history_shown = _HISTORY_PAGE
	_build()


## The newest sessions across all games, one row each, with "Show more" at the end.
func _fill_history() -> void:
	ParentUi.clear(_history_box)
	var results: Array[Dictionary] = GameState.results_for(_player_id)
	results.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return str(a.get("startedAt", "")) > str(b.get("startedAt", "")))
	var count: int = mini(_history_shown, results.size())
	for i: int in count:
		if i > 0:
			_history_box.add_child(HSeparator.new())
		_history_box.add_child(_history_row(results[i]))
	if results.size() > count:
		var more: Button = ParentUi.button(Loc.t("Show %d more") % mini(_HISTORY_PAGE, results.size() - count))
		more.pressed.connect(_show_more_history)
		_history_box.add_child(more)


func _show_more_history() -> void:
	_history_shown += _HISTORY_PAGE
	_fill_history()


static func _history_row(result: Dictionary) -> Control:
	var game: Dictionary = GameCatalog.find(str(result.get("gameId", "")))
	var row: VBoxContainer = VBoxContainer.new()
	row.add_theme_constant_override("separation", 2)
	var top: HBoxContainer = HBoxContainer.new()
	top.add_theme_constant_override("separation", 16)
	var title: Label = ParentUi.label(str(game.get("full_title", result.get("gameId", "Game"))))
	title.add_theme_color_override("font_color", (game.get("color", Color.WHITE) as Color).lightened(0.35))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(title)
	var when: Label = ParentUi.label(date_time_of(str(result.get("startedAt", ""))), 24, 0.7)
	when.autowrap_mode = TextServer.AUTOWRAP_OFF
	top.add_child(when)
	row.add_child(top)
	var line: String = session_text(result, Loc.t(str(game.get("level_name", "Level"))))
	if not is_completed(result):
		line += " · " + Loc.t("stopped early")
	line += " · " + mode_text(result)
	row.add_child(ParentUi.label(line, 24, 0.85))
	return row


## Where a session was played: on the Adventure path (which stop), in free play, or in an old
## Play! session (before the path existed).
static func mode_text(result: Dictionary) -> String:
	if result.has("pathStep"):
		return Loc.t("Adventure path, stop %d") % (int(result["pathStep"]) + 1)
	if not str(result.get("sessionId", "")).is_empty():
		return Loc.t("in a Play! session")
	return Loc.t("free play")


## "This week": the last 7 days as pictures: three numbers, a bar per day (minutes), a bar per area
## of practice, then short lines with game pictures (WeeklySummary): going well, worth more practice,
## and which game to try next, with an idea for home.
func _add_week_card(all_results: Array[Dictionary]) -> void:
	var card: VBoxContainer = ParentUi.card(self)
	card.add_child(ParentUi.heading("This week"))
	var now_unix: int = int(Time.get_unix_time_from_system())
	var bias: int = int(Time.get_time_zone_from_system().get("bias", 0))
	var week: Dictionary = WeeklySummary.build(GameResult.list_from(all_results), now_unix, bias, _group_of_child())
	var sessions: int = int(week["sessions"])
	if sessions == 0:
		card.add_child(ParentUi.label("No games in the last 7 days.", ParentUi.TEXT_SIZE, 0.8))
	else:
		ParentUi.stat_tiles(card, [
			[str(sessions), Loc.t("games"), AppTheme.family("attention")],
			["%d/7" % int(week["days"]), Loc.t("days played"), AppTheme.family("sorting")],
			[_minutes_text(float(week["seconds"])), Loc.t("minutes"), AppTheme.family("stopping")],
		])
		card.add_child(_day_chart(all_results, now_unix, bias))
		_add_area_bars(card, all_results, now_unix)

		var improving: Array = week["improving"]
		if not improving.is_empty():
			card.add_child(_week_section("Going well"))
		for entry: Dictionary in improving:
			var game: Dictionary = GameCatalog.find(str(entry["game"]))
			var row: HBoxContainer = ParentUi.icon_row(game, Loc.t("%s: %s %d → %d with practice") % [
				_game_title(entry), _level_word(entry), int(entry["from"]), int(entry["to"])], 26)
			card.add_child(row)

		var practice_rows: Array[Control] = []
		for entry: Dictionary in week["practice"]:
			var text: String = WeeklySummary.mistake_text(str(entry["game"]), str(entry["kind"]), int(entry["step"]))
			if not text.is_empty():
				practice_rows.append(ParentUi.icon_row(GameCatalog.find(str(entry["game"])), text, 26))
		# At most one eased game, one "?" line and one hints line, so the list stays short (5 lines at most).
		for entry: Dictionary in (week["eased"] as Array).slice(0, 1):
			practice_rows.append(ParentUi.icon_row(GameCatalog.find(str(entry["game"])),
				Loc.t("The game made it easier (%d → %d) to keep it fun") % [int(entry["from"]), int(entry["to"])], 26))
		var help: Dictionary = week["help"]
		for game_id: String in (help.keys() as Array).slice(0, 1):
			practice_rows.append(ParentUi.icon_row(GameCatalog.find(game_id),
				Loc.t("Asked to see how %d times. Watching the demo together can help.") % int(help[game_id]), 26))
		# The game that gave the most hints (ties keep catalog order).
		var hints: Dictionary = week["hints"]
		var most_hints: String = ""
		for game_id: String in hints:
			if most_hints.is_empty() or int(hints[game_id]) > int(hints[most_hints]):
				most_hints = game_id
		if not most_hints.is_empty():
			practice_rows.append(ParentUi.icon_row(GameCatalog.find(most_hints),
				Loc.t("Needed %d hints. Playing it together can help.") % int(hints[most_hints]), 26))
		if not practice_rows.is_empty():
			card.add_child(_week_section("Worth more practice"))
			for row: Control in practice_rows:
				card.add_child(row)

	var next_id: String = str(week["next_game"])
	if not next_id.is_empty():
		var game: Dictionary = GameCatalog.find(next_id)
		card.add_child(_week_section("Try next"))
		var reason: String = ""
		match str(week["next_reason"]):
			"rested": reason = Loc.t("not played this week")
			"practice": reason = Loc.t("for more practice")
			_: reason = Loc.t("played least this week")
		var row: HBoxContainer = ParentUi.icon_row(game, "%s · %s" % [Loc.t(str(game["full_title"])), reason], 26)
		(row.get_child(1) as Label).add_theme_color_override("font_color", (game["color"] as Color).lightened(0.4))
		card.add_child(row)
		var guide: Dictionary = GameGuide.GUIDES.get(next_id, {})
		if guide.has("home"):
			card.add_child(ParentUi.label(Loc.t("At home: %s") % Loc.t(str(guide["home"])), 22, 0.7))
	card.add_child(ParentUi.label("Based on play in this app only. It shows practice, not ability.", 20, 0.5))


## Minutes played on each of the last 7 local days, today last.
func _day_chart(all_results: Array[Dictionary], now_unix: int, bias: int) -> DayChart:
	var day_names: Array[String] = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
	var labels: Array[String] = []
	for back: int in range(WeeklySummary.DAYS - 1, -1, -1):
		var unix: int = now_unix + bias * 60 - back * 86400
		labels.append(Loc.t(day_names[int(Time.get_datetime_dict_from_unix_time(unix)["weekday"])]))
	var minutes: Array[float] = WeeklySummary.minutes_by_day(GameResult.list_from(all_results), now_unix, bias)
	var chart: DayChart = DayChart.new()
	chart.set_days(minutes, labels)
	return chart


## One bar per area (game family) the child plays: minutes practised in the last 7 days.
func _add_area_bars(card: VBoxContainer, all_results: Array[Dictionary], now_unix: int) -> void:
	var minutes: Dictionary[String, float] = WeeklySummary.minutes_by_family(GameResult.list_from(all_results), now_unix)
	var most: float = 1.0
	for value: float in minutes.values():
		most = maxf(most, value)
	card.add_child(_week_section("Practice by area"))
	var grid: GridContainer = GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 10)
	for family: Dictionary in GameCatalog.families_for(_group_of_child()):
		var id: String = str(family["id"])
		var value: float = minutes.get(id, 0.0)
		grid.add_child(ParentUi.icon(str(family["icon"]), 40.0))
		var name: Label = ParentUi.label(Loc.t(str(family["skill"])), 22, 0.85)
		name.autowrap_mode = TextServer.AUTOWRAP_OFF
		grid.add_child(name)
		var bar: MeterBar = MeterBar.new()
		bar.fraction = value / most
		bar.color = family["color"]
		grid.add_child(bar)
		var amount: Label = ParentUi.label(Loc.t("%d min") % roundi(value) if value >= 0.5 else "–", 22, 0.7)
		amount.autowrap_mode = TextServer.AUTOWRAP_OFF
		amount.custom_minimum_size = Vector2(80, 0)
		grid.add_child(amount)
	card.add_child(grid)


static func _week_section(text: String) -> Label:
	var node: Label = ParentUi.label(text, 30)
	node.add_theme_color_override("font_color", AppTheme.GOLD)
	return node


static func _game_title(entry: Dictionary) -> String:
	return Loc.t(str(GameCatalog.find(str(entry["game"])).get("full_title", entry["game"])))


static func _level_word(entry: Dictionary) -> String:
	return Loc.t(str(GameCatalog.find(str(entry["game"])).get("level_name", "Level"))).to_lower()


## The Adventure path: where the child is (three numbers), a small picture of the trail around the
## current stop, and "More of one game" folded under it.
func _add_path_card() -> void:
	var card: VBoxContainer = ParentUi.card(self)
	card.add_child(ParentUi.heading("Adventure path"))
	var path: Adventure = GameState.adventure_view(_player_id)
	var step: int = path.current()
	var land: Dictionary = PathPlanner.land_at(step)
	var week_ago: String = Time.get_datetime_string_from_unix_time(int(Time.get_unix_time_from_system()) - 7 * 86400)
	var this_week: int = path.stops_since(week_ago)
	ParentUi.stat_tiles(card, [
		[str(step + 1), Loc.t("stop now"), AppTheme.family("sorting")],
		[str(this_week), Loc.t("stops this week"), AppTheme.family("attention")],
		[str(PathPlanner.treasures_found(step)), Loc.t("treasures"), AppTheme.family("memory")],
	])
	card.add_child(ParentUi.label(Loc.t("In the %s") % Loc.t(str(land["name"])), 24, 0.7))
	var view: PathView = PathView.new()
	view.compact = true
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	view.setup(path)
	card.add_child(view)
	var player: Dictionary = GameState.find_player(_player_id)
	var avatar: AvatarView = AvatarView.new()
	avatar.setup(str(player.get("avatar", "")), 72)
	avatar.selected = true
	view.add_child(avatar)
	view.resized.connect(func() -> void:
		avatar.position = view.layout().stop_point(step) - Vector2(36, 72 + 30))
	_add_skip_switch(card)
	_add_focus_picker(card, view)


## "Skipping a stop": a parent turns the Skip button on this child's path on or off.
func _add_skip_switch(card: VBoxContainer) -> void:
	card.add_child(ParentUi.label("Skipping a stop"))
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	var on: Button = ParentUi.toggle("On")
	var off: Button = ParentUi.toggle("Off")
	on.name = "SkipOn"
	off.name = "SkipOff"
	on.button_pressed = GameState.path_skip_on(_player_id)
	off.button_pressed = not on.button_pressed
	on.pressed.connect(func() -> void:
		GameState.set_path_skip_on(_player_id, true)
		on.button_pressed = true
		off.button_pressed = false)
	off.pressed.connect(func() -> void:
		GameState.set_path_skip_on(_player_id, false)
		on.button_pressed = false
		off.button_pressed = true)
	row.add_child(on)
	row.add_child(off)
	card.add_child(row)
	card.add_child(ParentUi.label("A Skip button next to Go! on the Adventure path, so a child can pass a game they don't want to play now.", 24, 0.7))


## "More of one game": a parent picks a game the path brings up more often (PathPlanner focus), or Off.
func _add_focus_picker(card: VBoxContainer, view: PathView) -> void:
	var focus_now: String = GameState.path_focus(_player_id)
	card = ParentUi.collapsible(card, "More of one game", not focus_now.is_empty())
	card.add_child(ParentUi.label(Loc.t("The chosen game gets one more stop in every %d stops. It starts after the stop the child is at now.") % (GameCatalog.path_families(_group_of_child()).size() + 1), 24, 0.7))
	var focus: String = GameState.path_focus(_player_id)
	var grid: GridContainer = GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	var buttons: Array[Button] = []
	var now: Label = ParentUi.label("", 24, 0.85)
	var choices: Array[String] = [""]
	for game: Dictionary in GameCatalog.GAMES:
		if not GameCatalog.on_path_game(game):
			continue
		if GameCatalog.allowed_for(game, _group_of_child()) or str(game["id"]) == focus:
			choices.append(str(game["id"]))
	for game_id: String in choices:
		var text: String = Loc.t("Off: every game equally") if game_id.is_empty() else Loc.t(str(GameCatalog.find(game_id)["full_title"]))
		var button: Button = ParentUi.toggle(text)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.clip_text = true
		if not game_id.is_empty():
			button.icon = GameCatalog.icon_for(GameCatalog.find(game_id))
			button.expand_icon = true
			button.add_theme_constant_override("icon_max_width", 48)
		button.set_meta("game", game_id)
		grid.add_child(button)
		buttons.append(button)
	for button: Button in buttons:
		button.pressed.connect(_set_focus.bind(str(button.get_meta("game")), buttons, now, view))
	card.add_child(grid)
	card.add_child(now)
	_show_focus(focus, buttons, now)


## Saves the choice, then updates the buttons, the "Now" line and the small path picture in place
## (rebuilding the page would lose the parent's scroll position).
func _set_focus(game_id: String, buttons: Array[Button], now: Label, view: PathView) -> void:
	GameState.set_path_focus(_player_id, game_id)
	var focus: String = GameState.path_focus(_player_id)
	_show_focus(focus, buttons, now)
	view.setup(GameState.adventure_view(_player_id))


static func _show_focus(focus: String, buttons: Array[Button], now: Label) -> void:
	for button: Button in buttons:
		button.set_pressed_no_signal(str(button.get_meta("game")) == focus)
	now.visible = not focus.is_empty()
	if not focus.is_empty():
		now.text = Loc.t("Now: more %s on the path.") % Loc.t(str(GameCatalog.find(focus)["full_title"]))


## "3 min · Level 3 → 4 · 18 of 24 went well (75%)".
static func session_text(result: Dictionary, level_name: String) -> String:
	var parts: Array[String] = [_duration_text(float(result.get("durationSeconds", 0.0)))]
	var start: int = int(result.get("startLevel", 0))
	var end: int = int(result.get("difficultyLevel", 0))
	if end <= 0:
		end = start
	if start > 0:
		parts.append("%s %d" % [level_name, start] if end == start else "%s %d → %d" % [level_name, start, end])
	var total: int = int(result.get("totalTrials", 0))
	if total > 0:
		var good: int = int(result.get("correctAnswers", 0)) + int(result.get("correctInhibitions", 0))
		parts.append(Loc.t("%d of %d went well (%d%%)") % [good, total, roundi(good_share(result) * 100.0)])
	return " · ".join(parts)


## A stored UTC timestamp as local date and time, "2026-12-06 21:48".
static func date_time_of(timestamp: String) -> String:
	return ParentUi.local_date_time(timestamp)


## "Games": one short row per game played (picture, name, recent sessions as small bars, level
## now); tapping a row opens where the child is in that game's levels and "About this game". Games
## not played yet are shown as small pictures.
func _add_games_card() -> void:
	var card: VBoxContainer = ParentUi.card(self)
	card.add_child(ParentUi.heading("Games"))
	var group: String = _group_of_child()
	var played: Array[Dictionary] = []
	var not_played: Array[Dictionary] = []
	for game: Dictionary in GameCatalog.GAMES:
		if not GameState.results_for(_player_id, str(game["id"])).is_empty():
			played.append(game)
		elif GameCatalog.allowed_for(game, group):
			not_played.append(game)
	if not played.is_empty():
		card.add_child(ParentUi.label("Tap a game for details. Bars: recent games (share of good responses), newest in gold.", 22, 0.6))
	for game: Dictionary in played:
		card.add_child(HSeparator.new())
		_add_game_row(card, game, group)
	if not not_played.is_empty():
		card.add_child(HSeparator.new())
		card.add_child(ParentUi.label(Loc.t("Not played yet (%d)") % not_played.size(), 24, 0.7))
		var flow: HFlowContainer = HFlowContainer.new()
		flow.add_theme_constant_override("h_separation", 10)
		flow.add_theme_constant_override("v_separation", 10)
		for game: Dictionary in not_played:
			var picture: TextureRect = ParentUi.icon(game, 52.0)
			picture.modulate = Color(1, 1, 1, 0.45)
			flow.add_child(picture)
		card.add_child(flow)


func _add_game_row(card: VBoxContainer, game: Dictionary, group: String) -> void:
	var game_id: String = str(game["id"])
	var results: Array[Dictionary] = GameState.results_for(_player_id, game_id)
	var header: Button = Button.new()
	header.toggle_mode = true
	header.flat = true
	header.custom_minimum_size = Vector2(0, 92)
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	header.add_child(row)
	row.add_child(ParentUi.icon(game, 60.0))
	var names: VBoxContainer = VBoxContainer.new()
	names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	names.alignment = BoxContainer.ALIGNMENT_CENTER
	names.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var title: Label = ParentUi.label(str(game["full_title"]), 28)
	title.add_theme_color_override("font_color", (game["color"] as Color).lightened(0.4))
	title.autowrap_mode = TextServer.AUTOWRAP_OFF
	title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	names.add_child(title)
	names.add_child(ParentUi.label(Loc.plural(results.size(), "1 game", "%d games"), 22, 0.6))
	row.add_child(names)
	var values: Array[float] = []
	for result: Dictionary in results:
		if is_completed(result):
			values.append(good_share(result))
	var chart: TrendChart = TrendChart.new()
	chart.set_values(values.slice(maxi(0, values.size() - _RECENT)))
	chart.custom_minimum_size = Vector2(130, 52)
	chart.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(chart)
	var first: int = int(results[0].get("startLevel", 0))
	var now: int = _level_now(game, results)
	var level: Label = ParentUi.label(("▲ %d" if now > first else "%d") % now, 34)
	level.autowrap_mode = TextServer.AUTOWRAP_OFF
	level.custom_minimum_size = Vector2(78, 0)
	level.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	level.add_theme_color_override("font_color", Color(0.5, 0.9, 0.55) if now > first else Color(1, 1, 1, 0.85))
	row.add_child(level)
	card.add_child(header)

	var details: VBoxContainer = VBoxContainer.new()
	details.add_theme_constant_override("separation", 8)
	details.visible = false
	card.add_child(details)
	header.toggled.connect(func(open: bool) -> void: details.visible = open)
	var levels: Dictionary = AbilityEngine.levels_for(game_id, group)
	var track: LevelTrack = LevelTrack.new()
	track.setup(int(levels["min"]), int(levels["max"]), int(levels["min"]), int(levels["comfortTop"]), first, now)
	details.add_child(track)
	details.add_child(ParentUi.label(Loc.t("Gold: %s now · ring: where it started · band: the range for this age") % Loc.t(str(game["level_name"])).to_lower(), 20, 0.6))
	details.add_child(ParentUi.label(_level_text(game, results), 24, 0.85))
	var fit: Array[String] = GamesPanel.child_lines(game, _player_id, group)
	for line: String in fit.slice(1, 3):
		details.add_child(ParentUi.label(line, 22, 0.7))
	var about: Button = ParentUi.button("About this game")
	about.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	about.pressed.connect(about_requested.emit.bind(game_id))
	details.add_child(about)


func _level_now(game: Dictionary, results: Array[Dictionary]) -> int:
	var now: int = GameState.level_for(_player_id, str(game["id"]))
	if now <= 0:
		now = int(results[results.size() - 1].get("difficultyLevel", results[0].get("startLevel", 1)))
	return maxi(now, 1)


## How the level changed, in practice terms ("moved up from 2 to 5 with practice").
func _level_text(game: Dictionary, results: Array[Dictionary]) -> String:
	var level_name: String = Loc.t(str(game["level_name"]))
	var first: int = int(results[0].get("startLevel", 0))
	var now: int = GameState.level_for(_player_id, str(game["id"]))
	if now <= 0:
		now = int(results[results.size() - 1].get("difficultyLevel", first))
	if now > first:
		return Loc.t("%s %d now · moved up from %d with practice") % [level_name, now, first]
	if now < first:
		return Loc.t("%s %d now · the game made it easier (started at %d) to keep it fun") % [level_name, now, first]
	return Loc.t("%s %d now") % [level_name, now]


## False for a game the child left part-way. Results saved before this field existed count as finished.
static func is_completed(result: Dictionary) -> bool:
	return bool(result.get("completed", true))


## Share of trials that went well: right taps plus correctly held-back taps, out of all trials.
static func good_share(result: Dictionary) -> float:
	return AbilityEngine.good_share(result)


static func _duration_text(seconds: float) -> String:
	var minutes: int = roundi(seconds / 60.0)
	if minutes < 1:
		return Loc.t("under a minute")
	if minutes < 60:
		return Loc.t("%d min") % minutes
	return Loc.t("%d h %d min") % [floori(minutes / 60.0), minutes % 60]


## The age group of the child shown (the path picks each family's games for it).
func _group_of_child() -> String:
	return AgeGroups.for_player(GameState.find_player(_player_id))
