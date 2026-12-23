extends RefCounted
## The "show me how" demos are quick: a short demo, and the rule it said is not said again before play.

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


## Odd One Out for a child who has not seen its demo, silent.
func _open_new() -> RoundGame:
	GameState.reset_player(_id)
	var game: RoundGame = (load("res://scenes/games/odd_one_out/odd_one_out.tscn") as PackedScene).instantiate()
	var quiet: GameConfig = game._game_config().duplicate() as GameConfig
	quiet.sound_enabled = false
	quiet.speak_prompts = false
	game.set("config", quiet)
	_host.add_child(game)
	game.set_anchors_preset(Control.PRESET_TOP_LEFT)
	game.size = Vector2(720, 1280)
	return game


func test_opening_demo_is_short() -> void:
	var game: RoundGame = _open_new()
	var from: int = Time.get_ticks_msec()
	while not game.is_playing() and Time.get_ticks_msec() - from < 10000:
		await _host.get_tree().process_frame
	var seconds: float = float(Time.get_ticks_msec() - from) / 1000.0
	check(GameState.has_flag("odd-one-out.demo-seen"), "the demo was shown")
	check(seconds > 1.0 and seconds < 4.0, "the child plays soon (%.1f s)" % seconds)
	game.queue_free()


func test_rule_is_said_once() -> void:
	var game: RoundGame = _open_new()
	await _host.get_tree().process_frame
	game._set_phase(RoundGame.Phase.DEMO)
	game._demo_spoke = false
	game._say("The rule")
	check(game._demo_spoke, "a line in the demo counts as saying the rule")
	game._say_rule()
	check(not game._demo_spoke, "the rule after the demo is only shown; the next one is said again")
	check(game.prompt_label.text == game._rule_text(), "and it is on screen")
	game._set_phase(RoundGame.Phase.PLAY)
	game._say("Something else")
	check(not game._demo_spoke, "a line during play doesn't count")
	game.queue_free()
