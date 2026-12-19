class_name GamesPanel
extends VBoxContainer
## Parent area, "Games": how the games adjust to the child (age group and the ability engine), then
## the games by family (one heading per family that opens and closes its cards), one card per game:
## what it practises, why that matters, how it is played, what gets harder, signs of progress, ideas
## for home, and where this child is in it.

var _player_id: String = ""
var _cards: Dictionary[String, Control] = {}
## Per family id: its game cards, shown while the family is open.
var _family_cards: Dictionary[String, Array] = {}
var _family_buttons: Dictionary[String, Button] = {}


func _ready() -> void:
	add_theme_constant_override("separation", 24)
	_player_id = ParentUi.selected_player()
	_build()


## The card of a game (to scroll to it), or null. Opens its family first.
func card_for(game_id: String) -> Control:
	var family: String = GameCatalog.family_of(game_id)
	if _family_buttons.has(family) and not _family_buttons[family].button_pressed:
		_family_buttons[family].button_pressed = true
	return _cards.get(game_id, null)


func _build() -> void:
	ParentUi.clear(self)
	_cards.clear()
	_family_cards.clear()
	_family_buttons.clear()
	var players: Array[Dictionary] = GameState.players()
	if players.size() > 1:
		add_child(ParentUi.child_picker(players, _player_id, _show_player))
	var player: Dictionary = GameState.find_player(_player_id)
	if player.is_empty():
		return
	var group: String = AgeGroups.for_player(player)
	_add_adjust_card(player, group)
	for family: Dictionary in GameCatalog.FAMILIES:
		var games: Array[Dictionary] = GameCatalog.family_games(str(family["id"]))
		if games.is_empty():
			continue
		_add_family_heading(family, games.size())
		for game: Dictionary in games:
			_add_game_card(game, player, group)
			(_family_cards[str(family["id"])] as Array).append(_cards[str(game["id"])])
		_show_family(false, str(family["id"]))


## A family's heading: a wide button that opens and closes its game cards.
func _add_family_heading(family: Dictionary, count: int) -> void:
	var id: String = str(family["id"])
	var button: Button = Button.new()
	button.toggle_mode = true
	button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	button.text = "%s · %s · %s" % [Loc.t(str(family["title"])), Loc.t(str(family["skill"])),
		Loc.plural(count, "1 game", "%d games")]
	button.icon = AvatarView.texture_for(str(family["icon"]))
	button.expand_icon = false
	button.add_theme_constant_override("icon_max_width", 56)
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.custom_minimum_size = Vector2(0, 88)
	button.add_theme_font_size_override("font_size", ParentUi.TEXT_SIZE)
	button.add_theme_color_override("font_color", (family["color"] as Color).lightened(0.4))
	button.add_theme_color_override("font_pressed_color", (family["color"] as Color).lightened(0.55))
	ParentUi.dress_row(button)
	button.toggled.connect(_show_family.bind(id))
	add_child(button)
	_family_cards[id] = []
	_family_buttons[id] = button


func _show_family(open: bool, family_id: String) -> void:
	for card: Variant in _family_cards.get(family_id, []):
		(card as Control).visible = open


func _show_player(player_id: String) -> void:
	_player_id = player_id
	ParentUi.select_player(player_id)
	_build()


func _add_adjust_card(player: Dictionary, group: String) -> void:
	var outer: VBoxContainer = ParentUi.card(self)
	var child_name: String = str(player["displayName"])
	var card: VBoxContainer = ParentUi.collapsible(outer, Loc.t("How the games fit %s") % child_name, false, 32)
	var chosen: bool = not str(player.get("ageGroup", "")).is_empty()
	var why: String = Loc.t("chosen by a parent") if chosen else (
		Loc.t("from age %d") % int(player["age"]) if int(player.get("age", 0)) > 0 else Loc.t("age not set, so the middle group"))
	card.add_child(ParentUi.label(Loc.t("Age group: %s (%s)") % [AgeGroups.label(group), why]))
	var pace: float = AgeGroups.pace(group)
	var pace_text: String = Loc.t("the standard pace")
	if pace > 1.0:
		pace_text = Loc.t("%d%% more time to look and answer") % roundi((pace - 1.0) * 100.0)
	elif pace < 1.0:
		pace_text = Loc.t("a slightly quicker pace (%d%% less time)") % roundi((1.0 - pace) * 100.0)
	var length_text: String = Loc.t("full-length games") if AgeGroups.length(group) >= 1.0 \
		else Loc.t("shorter games (about %d%% of a full game)") % roundi(AgeGroups.length(group) * 100.0)
	card.add_child(ParentUi.label(Loc.t("This group gets %s, %s, and its own comfortable range of levels in each game (below).") % [pace_text, length_text]))
	card.add_child(ParentUi.label("Within a game, the level goes up after good play and down after a few hard moments, one step at a time. Across games, the app learns a comfortable level for each game:", 24, 0.85))
	for line: String in [
		"• " + Loc.t("The first %d times, it starts at that level and moves up quickly, to find the right level.") % AbilityEngine.PLACEMENT_SESSIONS,
		"• " + Loc.t("After that, each game starts one level below it, as a short warm-up."),
		"• " + Loc.t("After a break of %d days or more, it starts one more level down.") % AbilityEngine.BREAK_DAYS,
		"• " + Loc.t("After %d strong games in a row at the top of the range, it opens the next level.") % AbilityEngine.UNLOCK_SESSIONS,
	]:
		card.add_child(ParentUi.label(line, 24, 0.85))
	card.add_child(ParentUi.label("You can change the age group under Children → Edit.", 24, 0.6))


func _add_game_card(game: Dictionary, player: Dictionary, group: String) -> void:
	var game_id: String = str(game["id"])
	var guide: Dictionary = GameGuide.for_game(game_id)
	var card: VBoxContainer = ParentUi.card(self)
	_cards[game_id] = card.get_parent() as Control
	var top: HBoxContainer = HBoxContainer.new()
	top.add_theme_constant_override("separation", 16)
	var icon: TextureRect = TextureRect.new()
	icon.texture = GameCatalog.icon_for(game)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(64, 64)
	top.add_child(icon)
	var title: Label = ParentUi.heading(str(game["full_title"]))
	title.add_theme_color_override("font_color", (game["color"] as Color).lightened(0.35))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(title)
	card.add_child(top)
	if guide.is_empty():
		return

	for item: Array in guide["practises"]:
		var skill: Label = ParentUi.label("✓ %s" % Loc.t(str(item[0])), 26)
		skill.add_theme_color_override("font_color", AppTheme.family("stopping").lightened(0.35))
		card.add_child(skill)
		card.add_child(ParentUi.label(str(item[1]), 22, 0.7))

	card.add_child(_section(Loc.t("For %s") % str(player["displayName"])))
	var levels: Dictionary = AbilityEngine.levels_for(game_id, group)
	var record: Dictionary = GameState.ability_for(str(player["playerId"]), game_id)
	var track: LevelTrack = LevelTrack.new()
	var now: int = GameState.level_for(str(player["playerId"]), game_id) if int(record.get("sessions", 0)) > 0 else 0
	track.setup(int(levels["min"]), int(levels["max"]), int(levels["min"]), int(levels["comfortTop"]), int(levels["start"]), now)
	card.add_child(track)
	card.add_child(ParentUi.label(Loc.t("Band: the range for this age · ring: the first level · gold: %s now") % Loc.t(str(game["level_name"])).to_lower(), 20, 0.6))
	if not GameCatalog.allowed_for(game, group):
		var lowest: String = str(game.get("min_group", ""))
		card.add_child(ParentUi.label(Loc.t("Offered from the %s group up, so not on this child's path or menu yet.") % AgeGroups.label(lowest), 26, 0.9))
	# The first line (the range) is what the track shows; the rest says where the child is.
	for line: String in child_lines(game, str(player["playerId"]), group).slice(1):
		card.add_child(ParentUi.label(line, 22, 0.75))

	var more: VBoxContainer = ParentUi.collapsible(card, "Read more")
	for part: Array in [["Why it helps", "why"], ["How it is played", "how"], ["What gets harder", "harder"],
			["Signs of progress", "progress"], ["Ideas for home", "home"]]:
		more.add_child(_section(str(part[0])))
		more.add_child(ParentUi.label(str(guide[part[1]]), 24, 0.9))


## Where a child is in a game, in plain words (also used by Progress).
static func child_lines(game: Dictionary, player_id: String, group: String) -> Array[String]:
	var game_id: String = str(game["id"])
	var level_name: String = Loc.t(str(game["level_name"]))
	var levels: Dictionary = AbilityEngine.levels_for(game_id, group)
	var record: Dictionary = GameState.ability_for(player_id, game_id)
	var top: int = AbilityEngine.top_level(game_id, group, record)
	var lines: Array[String] = []
	var range_text: String = Loc.t("%s range: %s %d–%d of %d") % [AgeGroups.label(group), level_name.to_lower(),
		int(levels["min"]), int(levels["comfortTop"]), int(levels["max"])]
	var unlocked: int = int(record.get("unlocked", 0))
	if unlocked > 0:
		range_text += " · " + Loc.t("%d more opened by strong play (now up to %d)") % [unlocked, top]
	lines.append(range_text)
	var sessions: int = int(record.get("sessions", 0))
	if sessions <= 0:
		lines.append(Loc.t("Not played yet: the first game starts at %s %d.") % [level_name.to_lower(), int(levels["start"])])
	else:
		lines.append(Loc.t("Comfortable %s: about %s (%s)") % [level_name.to_lower(),
			String.num(float(record["comfort"]), 1).trim_suffix(".0"),
			Loc.plural(sessions, "learned from 1 game", "learned from %d games")])
		var plan: Dictionary = AbilityEngine.plan(game_id, group, record, int(Time.get_unix_time_from_system()))
		var reason: String = str((plan["decisions"] as Array)[0]["reason"]).trim_prefix("start: ")
		lines.append(Loc.t("Next game starts at %s %d (%s).") % [level_name.to_lower(), int(plan["start"]), reason])
	var length: Dictionary = GameGuide.session_length(game_id, group)
	if not length.is_empty():
		if int(length["group"]) < int(length["full"]):
			lines.append(Loc.t("A game is %d %s (a full game is %d).") % [length["group"], Loc.t(str(length["unit"])), length["full"]])
		else:
			lines.append(Loc.t("A game is %d %s.") % [length["full"], Loc.t(str(length["unit"]))])
	return lines


static func _section(text: String) -> Label:
	var label: Label = ParentUi.label(text, 26, 0.6)
	label.uppercase = not Loc.is_rtl()
	return label
