extends RefCounted
## The Adventures family (Quest, Garden Row): in the catalog for every age, off the Adventure path.

var failures: Array[String] = []


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func _ids(games: Array[Dictionary]) -> Array[String]:
	var out: Array[String] = []
	for game: Dictionary in games:
		out.append(str(game["id"]))
	return out


func test_family_exists() -> void:
	var family: Dictionary = GameCatalog.find_family("adventures")
	check(not family.is_empty(), "adventures family exists")
	check(family.get("on_path", true) == false, "adventures is off the path")
	check(_ids(GameCatalog.family_games("adventures")) == ["quest", "garden-row"], "quest and garden-row in order")


func test_games_for_every_age() -> void:
	for group: String in AgeGroups.ORDER:
		var ids: Array[String] = _ids(GameCatalog.family_games("adventures", group))
		check(ids.has("quest") and ids.has("garden-row"), "both games for " + group)


func test_not_on_path() -> void:
	var path_ids: Array[String] = _ids(GameCatalog.path_families(AgeGroups.BIG))
	check(not path_ids.has("adventures"), "path families leave adventures out")
	check(_ids(GameCatalog.families_for(AgeGroups.BIG)).has("adventures"), "families_for still has it")
	var stops: Array[String] = PathPlanner.games(50, 1234, [], AgeGroups.BIG)
	check(not stops.has("quest") and not stops.has("garden-row"), "no adventure game on 50 path stops")


func test_scenes_load() -> void:
	for id: String in ["quest", "garden-row"]:
		var scene: Variant = load(str(GameCatalog.find(id).get("scene", "")))
		check(scene is PackedScene, id + " scene loads")


func test_guide_entries() -> void:
	for id: String in ["quest", "garden-row"]:
		check(not str(GameGuide.GUIDES.get(id, {}).get("how", "")).is_empty(), id + " has a parent guide")
