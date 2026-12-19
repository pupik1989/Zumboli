extends RefCounted
## The three stories' data (StoryCatalog): complete, translated, safe stand-ins, names that match the art prompts.

var failures: Array[String] = []


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func _all_layers() -> Array[Dictionary]:
	var layers: Array[Dictionary] = []
	for id: String in StoryProgress.IDS:
		for scene: Dictionary in StoryCatalog.story(id).get("scenes", []):
			for layer: Dictionary in scene.get("layers", []):
				layers.append(layer)
	return layers


func _all_items() -> Array[Dictionary]:
	var items: Array[Dictionary] = []
	for id: String in StoryProgress.IDS:
		for item: Dictionary in StoryCatalog.story(id).get("collection", {}).get("items", []):
			items.append(item)
	return items


func test_three_stories_eleven_scenes() -> void:
	for id: String in StoryProgress.IDS:
		check(StoryCatalog.story(id).get("scenes", []).size() == StoryProgress.MOMENTS + 1, "%s has 11 scenes" % id)
	check(StoryCatalog.story("dragons").is_empty(), "unknown story is empty")
	check(StoryCatalog.scene("friends", 99).is_empty(), "unknown scene is empty")


func test_every_scene_has_text_and_tint() -> void:
	var before: String = TranslationServer.get_locale()
	TranslationServer.set_locale("he")
	for id: String in StoryProgress.IDS:
		var story: Dictionary = StoryCatalog.story(id)
		check(Loc.t(str(story["title"])) != str(story["title"]), "%s title in Hebrew" % id)
		for i: int in story["scenes"].size():
			var scene: Dictionary = story["scenes"][i]
			var say: String = str(scene.get("say", ""))
			check(say != "", "%s %d says something" % [id, i])
			check(Loc.t(say) != say, "%s %d in Hebrew: %s" % [id, i, say])
			check(scene.get("tint", []).size() == 2, "%s %d has a 2-colour tint" % [id, i])
	TranslationServer.set_locale(before)


func test_no_avatar_animals() -> void:
	for layer: Dictionary in _all_layers():
		check(not GameState.AVATARS.has(str(layer.get("emoji", ""))), "layer uses an avatar animal: %s" % layer.get("emoji"))
	for item: Dictionary in _all_items():
		check(not GameState.AVATARS.has(str(item.get("emoji", ""))), "item uses an avatar animal: %s" % item.get("emoji"))


func test_every_emoji_exists() -> void:
	var codes: Array[String] = []
	for layer: Dictionary in _all_layers():
		if not layer.get("avatar", false):
			codes.append(str(layer.get("emoji", "")))
	for item: Dictionary in _all_items():
		codes.append(str(item.get("emoji", "")))
	for id: String in StoryProgress.IDS:
		codes.append(str(StoryCatalog.story(id).get("emoji", "")))
	for code: String in codes:
		check(ResourceLoader.exists("res://assets/twemoji/%s.svg" % code), "emoji missing: %s" % code)


func test_items_unlock_in_order() -> void:
	for id: String in StoryProgress.IDS:
		var items: Array = StoryCatalog.story(id)["collection"]["items"]
		check(items.size() == (8 if id == "friends" else 9), "%s item count" % id)
		for item: Dictionary in items:
			var moment: int = int(item["moment"])
			check(moment >= 1 and moment <= (8 if id == "friends" else 9), "%s %s moment %d" % [id, item["id"], moment])
			var spot: Vector2 = item["spot"]
			check(spot.x >= 0.0 and spot.x <= 1.0 and spot.y >= 0.0 and spot.y <= 1.0, "%s %s spot inside" % [id, item["id"]])


func test_art_names_match_prompt_file() -> void:
	var prompts: String = FileAccess.get_file_as_string("res://docs/art/art-prompts-v6-stories.md")
	check(prompts != "", "prompt file readable")
	var names: Array[String] = []
	for id: String in StoryProgress.IDS:
		var story: Dictionary = StoryCatalog.story(id)
		names.append(str(story["icon"]))
		names.append(str(story["collection"]["bg"]))
		for scene: Dictionary in story["scenes"]:
			names.append(str(scene["bg"]))
			for layer: Dictionary in scene.get("layers", []):
				if layer.has("art"):
					names.append(str(layer["art"]))
		for item: Dictionary in story["collection"]["items"]:
			names.append(str(item["art"]))
	for name: String in names:
		check(prompts.contains("/%s.png" % name), "art name not in prompt file: %s" % name)


func test_art_path() -> void:
	check(StoryCatalog.art("stars", "SS-C-star") == "res://assets/art/stories/stars/SS-C-star.png", "art path")
