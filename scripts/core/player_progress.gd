class_name PlayerProgress
extends RefCounted
## One child's saved progress: levels, results, adaptation log, flags, sessions, adventure path,
## ability records, stories and stickers. `to_dict` is the save shape; `from_dict` cleans whatever was saved.

var _data: Dictionary = {}


## New progress; the path gets its own seed so each child's order of games is their own.
static func empty() -> PlayerProgress:
	var progress: PlayerProgress = PlayerProgress.new()
	progress._data = {"levels": {}, "results": [], "adaptationLog": [], "flags": {}, "sessions": [], "path": Adventure.empty_path(randi()), "ability": {}, "story": StoryProgress.empty(), "stickers": StickerBook.empty()}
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
	data["stickers"] = StickerBook.clean(raw.get("stickers"))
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


## The level to resume a game at; `default_level` if never played.
func level(game_id: String, default_level: int = 0) -> int:
	return int((_data.get("levels", {}) as Dictionary).get(game_id, default_level))


func set_level(game_id: String, value: int) -> void:
	(_data["levels"] as Dictionary)[game_id] = value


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


## The child's Adventure path over the live path Dictionary: what it changes is saved with this
## progress. A new Adventure on each call, never kept (it caches the planned games).
func adventure(group: String) -> Adventure:
	return Adventure.new(_data["path"], group)


## The live stories Dictionary (made if missing).
func story() -> Dictionary:
	if not _data.get("story") is Dictionary:
		_data["story"] = StoryProgress.empty()
	return _data["story"]


## The live sticker book (StickerBook).
func stickers() -> Dictionary:
	return _data["stickers"]


## Stores a session (finished, or left part-way with result.completed false), the level to resume
## at next time, and every difficulty change made. Saving the same game run again (same gameId and
## startedAt, e.g. saved when the app was paused and then finished) replaces the earlier entry and
## its log lines, so a run is never counted twice.
## With a `ticket` (an Adventure path stop) for this child and this game, the result carries
## "pathStep", and a finished run moves the child on (once).
func record_session(player_id: String, result: GameResult, next_level: int, decisions: Array[Dictionary], group: String, now_iso: String, ticket: PathTicket = null) -> void:
	# Read before this run changes the saved level and results (a child's first record is built from them).
	var ability_before: Dictionary = ability_for(result.game_id)
	set_level(result.game_id, next_level)
	var entry: Dictionary = result.to_dict()
	entry["playerId"] = player_id
	var saved_results: Array = _data["results"]
	var existing: int = -1
	for i: int in saved_results.size():
		var old: Dictionary = saved_results[i]
		if str(old.get("gameId", "")) == result.game_id and str(old.get("startedAt", "")) == result.started_at:
			existing = i
			break
	var finished_before: bool = false
	if existing >= 0:
		var old_entry: Dictionary = saved_results[existing]
		finished_before = bool(old_entry.get("completed", true))
		if old_entry.has("sessionId"):
			entry["sessionId"] = old_entry["sessionId"]
		var adaptation_log: Array = _data["adaptationLog"]
		for i: int in range(adaptation_log.size() - 1, -1, -1):
			var line: Dictionary = adaptation_log[i]
			if str(line.get("gameId", "")) == result.game_id and str(line.get("sessionStartedAt", "")) == result.started_at:
				adaptation_log.remove_at(i)
	# accept() moves the child on only for a finished game on the current stop; a game left part-way
	# keeps them on the stop but still carries its pathStep.
	var path_step: int = adventure(group).accept(ticket, player_id, result, now_iso)
	if path_step >= 0:
		entry["pathStep"] = path_step
	if existing >= 0:
		saved_results[existing] = entry
	else:
		saved_results.append(entry)
	var all_decisions: Array[Dictionary] = decisions.duplicate()
	if result.completed:
		# Only the first save of a finished run updates the ability record (a re-save never counts twice).
		if not finished_before:
			var update: Dictionary = AbilityEngine.update(result.game_id, group, ability_before, entry, now_iso)
			(_data["ability"] as Dictionary)[result.game_id] = update["record"]
			all_decisions.append_array(update["decisions"])
	for decision: Dictionary in all_decisions:
		var log_entry: Dictionary = decision.duplicate()
		log_entry["gameId"] = result.game_id
		log_entry["sessionStartedAt"] = result.started_at
		(_data["adaptationLog"] as Array).append(log_entry)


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
