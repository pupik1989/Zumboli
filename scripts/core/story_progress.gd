class_name StoryProgress
extends RefCounted
## A child's picture stories (see docs/superpowers/specs/2026-12-14-quest-stories-design.md):
## {"active": id or "none", "stories": {id: {"reached": 0..10, "introSeen": bool}}}.
## Each story keeps its own count, and moves on one moment (the Quest game, which played them, was
## removed in December 2026; the progress is kept). "active" is
## kept for older saves (it was the Adventure path's story) and no longer used.

const IDS: Array[String] = ["friends", "stars", "village"]
const NONE: String = "none"
## Moments after the intro; the last one is the celebration.
const MOMENTS: int = 10


static func empty() -> Dictionary:
	return {"active": "friends", "stories": {}}


## A saved story dictionary made safe: unknown stories dropped, counts kept in 0..MOMENTS.
static func clean(raw: Variant) -> Dictionary:
	var story: Dictionary = empty()
	if not raw is Dictionary:
		return story
	var raw_dict: Dictionary = raw
	var active: String = str(raw_dict.get("active", "friends"))
	story["active"] = active if is_choice(active) else "friends"
	var raw_stories: Variant = raw_dict.get("stories", {})
	if raw_stories is Dictionary:
		var by_id: Dictionary = raw_stories
		for id: String in IDS:
			if by_id.get(id) is Dictionary:
				var one: Dictionary = by_id[id]
				(story["stories"] as Dictionary)[id] = {
					"reached": clampi(int(one.get("reached", 0)), 0, MOMENTS),
					"introSeen": bool(one.get("introSeen", false)),
				}
	return story


## A story id or "none".
static func is_choice(id: String) -> bool:
	return id == NONE or IDS.has(id)


static func reached(story: Dictionary, id: String) -> int:
	return int(_entry(story, id).get("reached", 0))


static func is_done(story: Dictionary, id: String) -> bool:
	return reached(story, id) >= MOMENTS


## Whether a story was ever begun (its intro seen or a moment reached).
static func is_started(story: Dictionary, id: String) -> bool:
	var entry: Dictionary = _entry(story, id)
	return bool(entry.get("introSeen", false)) or int(entry.get("reached", 0)) > 0


## The Quest solved story `id`'s next moment: it moves on one moment (its intro counts as seen).
## Returns that moment (1..MOMENTS), or -1 when the story is unknown or finished.
static func advance(story: Dictionary, id: String) -> int:
	if not IDS.has(id) or is_done(story, id):
		return -1
	var entry: Dictionary = _own_entry(story, id)
	entry["introSeen"] = true
	entry["reached"] = int(entry.get("reached", 0)) + 1
	return int(entry["reached"])


static func mark_seen(story: Dictionary, id: String) -> void:
	if IDS.has(id):
		_own_entry(story, id)["introSeen"] = true


static func restart(story: Dictionary, id: String) -> void:
	if IDS.has(id):
		(story["stories"] as Dictionary)[id] = {"reached": 0, "introSeen": false}


static func _entry(story: Dictionary, id: String) -> Dictionary:
	var stories: Variant = story.get("stories", {})
	if stories is Dictionary and (stories as Dictionary).get(id) is Dictionary:
		return (stories as Dictionary)[id]
	return {}


static func _own_entry(story: Dictionary, id: String) -> Dictionary:
	if not story.get("stories") is Dictionary:
		story["stories"] = {}
	var stories: Dictionary = story["stories"]
	if not stories.get(id) is Dictionary:
		stories[id] = {"reached": 0, "introSeen": false}
	return stories[id]
