extends RefCounted
## AreaBuddy, the skill area's monster standing beside the card: where it stands, when it stays away,
## and how a game (MiniGame._stand_buddy) brings it back after its field was cleared. Puts the active
## child's data back as it was.

const _FIELD: Vector2 = Vector2(672, 1112)

var failures: Array[String] = []
var _host: Node
var _id: String = ""
var _saved: Dictionary = {}


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func setup(host: Node) -> void:
	_host = host
	_id = str(GameState.active_player()["playerId"])
	_saved = GameState.snapshot(_id)


func teardown() -> void:
	GameState.restore(_id, _saved)


## A buddy in a field of `size`, stood beside `card`.
func _beside(card: Rect2, floor_y: float = INF, size: Vector2 = _FIELD) -> AreaBuddy:
	var field: Control = Control.new()
	field.layout_direction = Control.LAYOUT_DIRECTION_LTR
	field.size = size
	_host.add_child(field)
	var buddy: AreaBuddy = AreaBuddy.new("animal-sorting")
	field.add_child(buddy)
	buddy.stand_beside(card, floor_y)
	return buddy


func test_stands_beside_the_middle_of_the_card() -> void:
	var buddy: AreaBuddy = _beside(Rect2(186, 200, 300, 300))
	check(buddy.visible and Rect2(buddy.position, buddy.size) == Rect2(64, 295, 110, 110), "left of a centred card (%s, %s)" % [buddy.position, buddy.size])
	buddy.get_parent().queue_free()


func test_takes_the_side_with_more_room() -> void:
	var buddy: AreaBuddy = _beside(Rect2(20, 200, 300, 300))
	check(buddy.position == Vector2(332, 295), "right of a card on the left (%s)" % buddy.position)
	buddy.get_parent().queue_free()


func test_stays_above_the_floor() -> void:
	var buddy: AreaBuddy = _beside(Rect2(186, 200, 300, 300), 350.0)
	check(buddy.visible and buddy.get_rect().end.y == 338.0, "a gap above the spots (%s)" % buddy.get_rect())
	buddy.get_parent().queue_free()


func test_shrinks_and_then_stays_away() -> void:
	var narrow: AreaBuddy = _beside(Rect2(104, 200, 464, 300))
	check(narrow.visible and narrow.size == Vector2(80, 80), "smaller where there is less room (%s)" % narrow.size)
	narrow.stand_beside(Rect2(40, 200, 592, 300))
	check(not narrow.visible, "away when it can't fit")
	narrow.stand_beside(Rect2(186, 200, 300, 300))
	check(narrow.visible and narrow.size == Vector2(110, 110), "back when it can")
	narrow.get_parent().queue_free()


func test_each_area_brings_its_own() -> void:
	for pair: Array in [["animal-sorting", "Kisi"], ["pattern-train", "Nuki"], ["memory-challenge", "Trilli"], ["quest", "Googi"]]:
		var buddy: AreaBuddy = AreaBuddy.new(str(pair[0]))
		check(buddy.name == str(pair[1]) and buddy.texture.resource_path.ends_with("%s_cheering.png" % str(pair[1]).to_lower()), "%s: %s" % pair)
		check(not buddy.visible and buddy.mouse_filter == Control.MOUSE_FILTER_IGNORE, "%s: waits, and taps go through" % pair[0])
		buddy.free()


func test_a_game_keeps_one_behind_its_cards() -> void:
	var game: MiniGame = (load("res://tests/support/fake_stream_game.gd") as GDScript).new()
	game.game_id = "animal-sorting"
	GameState.set_flag("animal-sorting.demo-seen")
	_host.add_child(game)
	game.set_anchors_preset(Control.PRESET_TOP_LEFT)
	game.size = Vector2(720, 1280)
	await _host.get_tree().process_frame
	await _host.get_tree().process_frame
	game.field.add_child(Control.new())
	var card: Rect2 = Rect2(186, 200, 300, 300)
	game._stand_buddy(card)
	game._stand_buddy(card)
	var buddies: Array[Node] = game.find_children("*", "AreaBuddy", true, false)
	check(buddies.size() == 1, "one buddy (%d)" % buddies.size())
	check(game.field.get_child(0) is AreaBuddy, "behind everything else in the field")
	for child: Node in game.field.get_children():
		game.field.remove_child(child)
		child.queue_free()
	game._stand_buddy(card)
	check(game.field.get_child_count() == 1 and (game.field.get_child(0) as Control).visible, "back after the field was cleared")
	game._finish_session()
	check(game.summary_panel.visible and not (game.field.get_child(0) as Control).visible, "gone when \"You did it!\" shows its own")
	game._stand_buddy(card)
	check(not (game.field.get_child(0) as Control).visible, "and stays away while it shows (a resize)")
	game.queue_free()
