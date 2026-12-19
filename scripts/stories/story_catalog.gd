class_name StoryCatalog
extends RefCounted
## The three picture stories' data (story_friends/stars/village.gd), found by id (StoryProgress.IDS).


static func story(id: String) -> Dictionary:
	match id:
		"friends":
			return StoryFriends.STORY
		"stars":
			return StoryStars.STORY
		"village":
			return StoryVillage.STORY
	return {}


## Scene 0 is the intro, 1..10 the moments; {} when there is no such scene.
static func scene(id: String, index: int) -> Dictionary:
	var scenes: Array = story(id).get("scenes", [])
	if index < 0 or index >= scenes.size():
		return {}
	return scenes[index]


## Where a story picture is saved (names from docs/art/art-prompts-v6-stories.md).
static func art(id: String, name: String) -> String:
	return "res://assets/art/stories/%s/%s.png" % [id, name]
