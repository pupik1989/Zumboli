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
