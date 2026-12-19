class_name AbilityEngine
extends RefCounted
## Fits each game to each child across sessions. (Within a session, the game's Staircase still
## moves one level at a time.) Pure and rule-based, so it is easy to test and every decision can
## be explained to parents.
##
## Per child and game it keeps a record:
##   "comfort"    the level the child plays well at (a running estimate, may be fractional)
##   "sessions"   finished sessions so far
##   "unlocked"   levels opened above the age group's comfortable range
##   "strongAtTop" finished sessions in a row with strong play at the top of the range
##   "lastPlayed" when the last session finished (UTC)
##
## plan(): where the next session starts, its level range, pace and length.
## - First session: the age group's start level.
## - First PLACEMENT_SESSIONS sessions: start at the comfortable level and climb faster (a level
##   up after every good block or round), to find the right level quickly.
## - After that: a short warm-up, one level below the comfortable level.
## - Back after BREAK_DAYS or more: one more level down.
## - Never above the top of the range: the group's comfortable top plus any unlocked levels.
## update(): after a finished session, moves the comfortable level towards what the session
## showed, and opens one more level after UNLOCK_SESSIONS strong sessions in a row at the top.

const PLACEMENT_SESSIONS: int = 3
const BREAK_DAYS: int = 14
const WELL_SHARE: float = 0.8
const OK_SHARE: float = 0.6
const UNLOCK_SHARE: float = 0.85
const UNLOCK_SESSIONS: int = 2
## How far one session moves the comfortable level: quickly while placing, gently after.
const PLACEMENT_WEIGHT: float = 0.6
const SETTLED_WEIGHT: float = 0.35


static func new_record() -> Dictionary:
	return {"comfort": 0.0, "sessions": 0, "unlocked": 0, "strongAtTop": 0, "lastPlayed": ""}


## A record for a child who played before this engine existed: their saved level counts as the
## comfortable level, and their finished sessions as experience.
static func record_from_history(saved_level: int, finished_sessions: int, last_played: String) -> Dictionary:
	var record: Dictionary = new_record()
	if saved_level > 0:
		record["comfort"] = float(saved_level)
		record["sessions"] = maxi(1, finished_sessions)
		record["lastPlayed"] = last_played
	return record


## The game's level limits and the age group's start and comfortable top.
static func levels_for(game_id: String, group: String) -> Dictionary:
	var levels: Dictionary = GameCatalog.find(game_id).get("levels", {})
	var index: int = AgeGroups.index_of(group)
	var lowest: int = int(levels.get("min", 1))
	var highest: int = int(levels.get("max", lowest))
	var starts: Array = levels.get("start", [])
	var tops: Array = levels.get("comfort_max", [])
	return {
		"min": lowest,
		"max": highest,
		"start": clampi(int(starts[index]) if index < starts.size() else lowest, lowest, highest),
		"comfortTop": clampi(int(tops[index]) if index < tops.size() else highest, lowest, highest),
	}


## The highest level this child can reach in this game now.
static func top_level(game_id: String, group: String, record: Dictionary) -> int:
	var levels: Dictionary = levels_for(game_id, group)
	return mini(int(levels["max"]), int(levels["comfortTop"]) + int(record.get("unlocked", 0)))


## The next session: {"start", "min", "max", "pace", "length", "fastStart", "decisions"}.
## "decisions" are adaptation-log lines (trial 0) explaining the start level.
static func plan(game_id: String, group: String, record: Dictionary, now_unix: int) -> Dictionary:
	var levels: Dictionary = levels_for(game_id, group)
	var lowest: int = int(levels["min"])
	var top: int = top_level(game_id, group, record)
	var sessions: int = int(record.get("sessions", 0))
	var start: int
	var reasons: Array[String] = []
	var comfort: int = 0
	if sessions <= 0:
		start = int(levels["start"])
		reasons.append(Loc.t("first game: %s start level") % AgeGroups.label(group))
	else:
		comfort = roundi(float(record.get("comfort", lowest)))
		start = comfort
		if sessions >= PLACEMENT_SESSIONS:
			start -= 1
			reasons.append(Loc.t("warm-up: one below the comfortable level"))
		else:
			reasons.append(Loc.t("finding the right level: starts at the comfortable level and climbs faster"))
		var days: int = days_since(str(record.get("lastPlayed", "")), now_unix)
		if days >= BREAK_DAYS:
			start -= 1
			reasons.append(Loc.t("back after %d days: one more level down") % days)
	if start > top:
		reasons.append(Loc.t("kept within the %s range (up to %d)") % [AgeGroups.label(group), top])
	start = clampi(start, lowest, top)
	var decisions: Array[Dictionary] = [{"trial": 0, "from": comfort if comfort > 0 else start, "to": start,
		"reason": "start: " + "; ".join(reasons)}]
	return {
		"start": start,
		"min": lowest,
		"max": top,
		"pace": AgeGroups.pace(group),
		"length": AgeGroups.length(group),
		"fastStart": sessions < PLACEMENT_SESSIONS,
		"group": group,
		"decisions": decisions,
	}


## A Staircase for a planned session, also limited to the game's own ladder.
## While placing (fastStart), one good block or round is enough to go up.
static func staircase_for(session_plan: Dictionary, ladder_min: int, ladder_max: int, up_after: int, down_after: int) -> Staircase:
	var lowest: int = maxi(int(session_plan["min"]), ladder_min)
	var highest: int = maxi(lowest, mini(int(session_plan["max"]), ladder_max))
	var staircase: Staircase = Staircase.new(int(session_plan["start"]), lowest, highest,
		1 if bool(session_plan["fastStart"]) else up_after, down_after)
	staircase.decisions.append_array(session_plan["decisions"])
	return staircase


## After a session: {"record": the updated record, "decisions": adaptation-log lines (an opened
## level)}. Only finished sessions with trials count; anything else leaves the record as it is.
static func update(game_id: String, group: String, record: Dictionary, result: Dictionary, now_iso: String) -> Dictionary:
	var updated: Dictionary = record.duplicate()
	var decisions: Array[Dictionary] = []
	var total: int = int(result.get("totalTrials", 0))
	if not bool(result.get("completed", true)) or total <= 0:
		return {"record": updated, "decisions": decisions}
	var levels: Dictionary = levels_for(game_id, group)
	var share: float = good_share(result)
	var end_level: int = int(result.get("difficultyLevel", result.get("startLevel", 0)))
	var best_level: int = maxi(end_level, int(result.get("maxLevelReached", end_level)))
	var evidence: int = end_level
	if share >= WELL_SHARE:
		evidence = best_level
	elif share < OK_SHARE:
		evidence = end_level - 1
	evidence = clampi(evidence, int(levels["min"]), int(levels["max"]))
	var sessions: int = int(updated.get("sessions", 0))
	var weight: float = 1.0 if sessions <= 0 else (PLACEMENT_WEIGHT if sessions < PLACEMENT_SESSIONS else SETTLED_WEIGHT)
	updated["comfort"] = snappedf(lerpf(float(updated.get("comfort", evidence)), float(evidence), weight), 0.01)
	updated["sessions"] = sessions + 1
	updated["lastPlayed"] = now_iso

	var top: int = top_level(game_id, group, updated)
	if best_level >= top and top < int(levels["max"]):
		if share >= UNLOCK_SHARE:
			updated["strongAtTop"] = int(updated.get("strongAtTop", 0)) + 1
		else:
			updated["strongAtTop"] = 0
		if int(updated["strongAtTop"]) >= UNLOCK_SESSIONS:
			updated["unlocked"] = int(updated.get("unlocked", 0)) + 1
			updated["strongAtTop"] = 0
			decisions.append({"trial": 0, "from": top, "to": top + 1,
				"reason": "opened level %d: %d strong sessions in a row at the top of the range" % [top + 1, UNLOCK_SESSIONS]})
	return {"record": updated, "decisions": decisions}


## Share of trials that went well: right taps plus correctly held-back taps, out of all trials.
static func good_share(result: Dictionary) -> float:
	var total: float = float(result.get("totalTrials", 0))
	if total <= 0.0:
		return 0.0
	return (float(result.get("correctAnswers", 0)) + float(result.get("correctInhibitions", 0))) / total


## Whole days between a stored UTC timestamp and now (0 if there is none).
static func days_since(timestamp: String, now_unix: int) -> int:
	if timestamp.length() < 10:
		return 0
	return maxi(0, floori((now_unix - Time.get_unix_time_from_datetime_string(timestamp)) / 86400.0))
