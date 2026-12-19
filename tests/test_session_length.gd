extends RefCounted
## One rule for how long a session is: every game reads it from its GameConfig, and the parent area
## (GameGuide) reads the same config, so the two can never disagree.

const EXPECTED: Dictionary = {  # id: [little, middle, big]
	"space-focus": [6, 8, 8], "stop-and-go": [6, 8, 8], "freeze-animals": [6, 8, 8],
	"opposite-day": [6, 8, 8], "sound-stop": [6, 8, 8],
	"animal-sorting": [2, 3, 3], "pattern-train": [2, 3, 3],
	"memory-challenge": [3, 3, 3], "backwards-memory": [3, 3, 3],
	"picture-pairs": [3, 4, 4], "garden-row": [3, 4, 4], "switch-sort": [2, 2, 2],
	"odd-one-out": [2, 3, 3], "spot-difference": [2, 3, 3], "hold-let-go": [2, 3, 3],
	"whats-missing": [2, 3, 3], "growing-pattern": [2, 3, 3], "mirror-picture": [2, 3, 3],
	"maze-mouse": [2, 3, 3], "tower-stack": [2, 3, 3], "quest": [2, 3, 3],
}

var failures: Array[String] = []


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func test_session_lengths_unchanged() -> void:
	for id: String in EXPECTED:
		for i: int in AgeGroups.ORDER.size():
			var group: String = AgeGroups.ORDER[i]
			var length: Dictionary = GameGuide.session_length(id, group)
			var got: int = int(length.get("group", -1))
			var want: int = int(EXPECTED[id][i])
			check(got == want, "%s for %s: %d, expected %d" % [id, group, got, want])
	for entry: Dictionary in GameCatalog.GAMES:
		check(EXPECTED.has(str(entry["id"])), "%s has an expected session length" % entry["id"])


func test_guide_reads_the_games_own_config() -> void:
	for entry: Dictionary in GameCatalog.GAMES:
		var id: String = str(entry["id"])
		var game: Node = (load(str(entry["scene"])) as PackedScene).instantiate()
		var config: Resource = game.get("config") as Resource
		check(config is GameConfig, "%s config is a GameConfig" % id)
		var session: Dictionary = GameGuide.for_game(id).get("session", {})
		check(config != null and config.resource_path == str(session.get("config", "")), "%s: guide and game use the same config file" % id)
		game.free()


## Stop & Go and Space Focus judge in blocks: a session is never shorter than one block.
func test_block_games_session_min_is_block_size() -> void:
	var paths: Array[String] = [
		"res://scenes/games/stop_and_go/stop_and_go_config.tres",
		"res://scenes/games/stop_and_go/freeze_animals_config.tres",
		"res://scenes/games/stop_and_go/opposite_day_config.tres",
		"res://scenes/games/stop_and_go/sound_stop_config.tres",
		"res://scenes/games/space_focus/space_focus_config.tres",
	]
	for path: String in paths:
		var config: Resource = load(path)
		check(config.session_min == config.block_size, "%s: session_min %d is not block_size %d" % [path, config.session_min, config.block_size])
