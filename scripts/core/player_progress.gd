class_name PlayerProgress
extends RefCounted
## One child's saved progress: levels, results, adaptation log, flags, sessions, adventure path,
## ability records and stories. `to_dict` is the save shape; `from_dict` cleans whatever was saved.

var _data: Dictionary = {}


## New progress; the path gets its own seed so each child's order of games is their own.
static func empty() -> PlayerProgress:
	var progress: PlayerProgress = PlayerProgress.new()
	progress._data = {"levels": {}, "results": [], "adaptationLog": [], "flags": {}, "sessions": [], "path": AdventurePath.empty(randi()), "ability": {}, "story": StoryProgress.empty()}
	return progress


## Progress from saved data, keeping only what is well-formed.
static func from_dict(raw: Dictionary) -> PlayerProgress:
	var progress: PlayerProgress = empty()
	var data: Dictionary = progress._data
	var levels: Variant = raw.get("levels", {})
	if levels is Dictionary:
		var level_dict: Dictionary = levels
		for key: Variant in level_dict:
			(data["levels"] as Dictionary)[str(key)] = int(level_dict[key])
	data["results"] = _dictionaries_from(raw.get("results", []))
	data["adaptationLog"] = _dictionaries_from(raw.get("adaptationLog", []))
	data["sessions"] = _dictionaries_from(raw.get("sessions", []))
	var raw_path: Variant = raw.get("path", {})
	if raw_path is Dictionary:
		var path: Dictionary = raw_path
		data["path"] = {
			"step": maxi(0, int(path.get("step", 0))),
			"seed": int(path.get("seed", data["path"]["seed"])),
			"stops": _dictionaries_from(path.get("stops", [])),
			"focus": _clean_focus(path.get("focus", [])),
			# Paths saved before game families: the stop shown now (and every earlier one) keeps its game.
			"familiesFrom": maxi(0, int(path.get("familiesFrom", int(path.get("step", 0)) + 1))),
			# A parent's Skip choice; on in older saves.
			"skip": bool(path.get("skip", true)),
		}
	data["story"] = StoryProgress.clean(raw.get("story"))
	var raw_ability: Variant = raw.get("ability", {})
	if raw_ability is Dictionary:
		var ability: Dictionary = raw_ability
		for key: Variant in ability:
			if ability[key] is Dictionary:
				var record: Dictionary = AbilityEngine.new_record()
				record.merge(ability[key], true)
				(data["ability"] as Dictionary)[str(key)] = record
	var flags: Variant = raw.get("flags", {})
	if flags is Dictionary:
		var flag_dict: Dictionary = flags
		for key: Variant in flag_dict:
			(data["flags"] as Dictionary)[str(key)] = bool(flag_dict[key])
	return progress


## The live data Dictionary (not a copy), as saved.
func to_dict() -> Dictionary:
	return _data


## The level to resume a game at; 0 if never played.
func level(game_id: String) -> int:
	return int((_data.get("levels", {}) as Dictionary).get(game_id, 0))


func set_level(game_id: String, level: int) -> void:
	(_data["levels"] as Dictionary)[game_id] = level


## Finished and left-early sessions, oldest first; every game's when game_id is empty.
func results(game_id: String = "") -> Array[Dictionary]:
	var matching: Array[Dictionary] = []
	for result: Dictionary in _dictionaries_from(_data.get("results", [])):
		if game_id.is_empty() or result.get("gameId", "") == game_id:
			matching.append(result)
	return matching


## The AbilityEngine record for a game. Children who played before the engine existed get
## one from their saved level and finished sessions.
func ability_for(game_id: String) -> Dictionary:
	var all: Dictionary = _data.get("ability", {})
	if all.has(game_id) and all[game_id] is Dictionary:
		return (all[game_id] as Dictionary).duplicate()
	var finished: int = 0
	var last: String = ""
	for result: Dictionary in results(game_id):
		if bool(result.get("completed", true)):
			finished += 1
			var started: String = str(result.get("startedAt", ""))
			if started > last:
				last = started
	return AbilityEngine.record_from_history(level(game_id), finished, last)


func has_flag(key: String) -> bool:
	return bool((_data["flags"] as Dictionary).get(key, false))


func set_flag(key: String) -> void:
	(_data["flags"] as Dictionary)[key] = true


## The live adventure path Dictionary (AdventurePath changes it in place).
func path() -> Dictionary:
	return _data["path"]


## The live stories Dictionary (made if missing).
func story() -> Dictionary:
	if not _data.get("story") is Dictionary:
		_data["story"] = StoryProgress.empty()
	return _data["story"]


## The saved focus changes, kept only when well-formed: [{"from": int >= 0, "game": String}].
static func _clean_focus(raw: Variant) -> Array[Dictionary]:
	var focus: Array[Dictionary] = []
	for change: Dictionary in _dictionaries_from(raw):
		focus.append({"from": maxi(0, int(change.get("from", 0))), "game": str(change.get("game", ""))})
	return focus


static func _dictionaries_from(value: Variant) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if value is Array:
		var items: Array = value
		for item: Variant in items:
			if item is Dictionary:
				out.append(item)
	return out
