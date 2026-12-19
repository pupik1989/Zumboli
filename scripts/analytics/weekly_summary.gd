class_name WeeklySummary
extends RefCounted
## The parent area's "This week" card: the last 7 days of play, worked out from saved results, to answer
## the five questions in docs/matific-review.md (suggestion 3): what was practised, what is going well,
## what is worth more practice, how much was played, and which game to try next.
## Pure and rule-based (no UI, no GameState), so it can be tested on its own. `build()` returns data;
## `mistake_text()` turns a saved mistake kind into plain words. Wording describes practice, never
## ability (docs/07-parent-dashboard.md).

const DAYS: int = 7
## A level change needs at least this many full sessions in the week (one session is never enough).
const MIN_SESSIONS_FOR_TREND: int = 2
## A kind of mistake is mentioned only after it happened at least this often in the week.
const MIN_MISTAKES: int = 3
## At most this many "worth more practice" mistake lines.
const MAX_PRACTICE_LINES: int = 2
## "?" presses in a game in the week before the card suggests watching the demo together.
const MIN_HELP_REQUESTS: int = 2
## Hints a game gave by itself in the week (the right answer glowing, a replay...) before the card
## suggests playing it together.
const MIN_HINTS: int = 5
const _STEP_PREFIX: String = "brokeAtStep"


## The week's summary. `results` are one child's saved results (any order, any age); `now_unix` is the
## current time; `tz_bias_minutes` is the device's time-zone offset, used only to count local days.
## Returns:
##   sessions, seconds, days: how much was played (all sessions, including ones stopped early)
##   practised: game ids played this week, in catalog order
##   improving / eased: [{game, from, to}]: the level went up / down over 2+ full sessions this week
##   practice: [{game, kind, count, step}]: the most common mistake per game (3+), largest first, at most 2;
##             step > 0 is where Memory sequences usually went wrong
##   help: {game: count}: "?" presses (2+)
##   hints: {game: count}: hints the game gave by itself (5+)
##   rested: game ids not played this week, in catalog order
##   next_game, next_reason ("rested", "practice" or "least"): the game to try next and why
## `group` (an AgeGroups group, optional): only the games offered to that group count as rested or
## can be suggested next.
static func build(results: Array[Dictionary], now_unix: int, tz_bias_minutes: int, group: String = "") -> Dictionary:
	var week_start: String = Time.get_datetime_string_from_unix_time(now_unix - DAYS * 86400)
	var sorted: Array[Dictionary] = results.duplicate()
	sorted.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return str(a.get("startedAt", "")) < str(b.get("startedAt", "")))

	var seconds: float = 0.0
	var days: Dictionary[String, bool] = {}
	var week_count: Dictionary[String, int] = {}
	var full_in_week: Dictionary[String, Array] = {}
	var errors: Dictionary[String, Dictionary] = {}
	var help_counts: Dictionary[String, int] = {}
	var hint_counts: Dictionary[String, int] = {}
	var last_played: Dictionary[String, String] = {}
	for result: Dictionary in sorted:
		var game_id: String = str(result.get("gameId", ""))
		var started: String = str(result.get("startedAt", ""))
		if started > last_played.get(game_id, ""):
			last_played[game_id] = started
		if started < week_start:
			continue
		seconds += float(result.get("durationSeconds", 0.0))
		days[_local_date(started, tz_bias_minutes)] = true
		week_count[game_id] = week_count.get(game_id, 0) + 1
		if bool(result.get("completed", true)):
			if not full_in_week.has(game_id):
				full_in_week[game_id] = []
			full_in_week[game_id].append(result)
		var kinds: Variant = result.get("errorTypes", {})
		if kinds is Dictionary:
			if not errors.has(game_id):
				errors[game_id] = {}
			var totals: Dictionary = errors[game_id]
			for kind: Variant in (kinds as Dictionary):
				totals[str(kind)] = int(totals.get(str(kind), 0)) + int((kinds as Dictionary)[kind])
		help_counts[game_id] = help_counts.get(game_id, 0) + int(result.get("helpRequests", 0))
		hint_counts[game_id] = hint_counts.get(game_id, 0) + int(result.get("hintsShown", 0))

	var practised: Array[String] = []
	var rested: Array[String] = []
	var improving: Array[Dictionary] = []
	var eased: Array[Dictionary] = []
	var practice: Array[Dictionary] = []
	var help: Dictionary[String, int] = {}
	var hints: Dictionary[String, int] = {}
	for game: Dictionary in GameCatalog.GAMES:
		var game_id: String = str(game["id"])
		if not week_count.has(game_id):
			if group.is_empty() or GameCatalog.allowed_for(game, group):
				rested.append(game_id)
			continue
		practised.append(game_id)
		var full: Array = full_in_week.get(game_id, [])
		if full.size() >= MIN_SESSIONS_FOR_TREND:
			var first: Dictionary = full[0]
			var last: Dictionary = full[full.size() - 1]
			var from: int = int(first.get("startLevel", 0))
			var to: int = int(last.get("difficultyLevel", 0))
			if to <= 0:
				to = int(last.get("startLevel", 0))
			if from > 0 and to > from:
				improving.append({"game": game_id, "from": from, "to": to})
			elif from > 0 and to > 0 and to < from:
				eased.append({"game": game_id, "from": from, "to": to})
		var top: Dictionary = _top_mistake(errors.get(game_id, {}))
		if not top.is_empty():
			top["game"] = game_id
			practice.append(top)
		if help_counts.get(game_id, 0) >= MIN_HELP_REQUESTS:
			help[game_id] = help_counts[game_id]
		if hint_counts.get(game_id, 0) >= MIN_HINTS:
			hints[game_id] = hint_counts[game_id]
	# Largest first; sort_custom isn't stable, so ties keep catalog order through the index.
	var order: Array[String] = practised.duplicate()
	practice.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if int(a["count"]) != int(b["count"]):
			return int(a["count"]) > int(b["count"])
		return order.find(str(a["game"])) < order.find(str(b["game"])))
	practice = practice.slice(0, MAX_PRACTICE_LINES)

	var next_game: String = ""
	var next_reason: String = ""
	if not rested.is_empty():
		# The game played longest ago; never played ("") comes first, ties keep catalog order.
		next_game = rested[0]
		for game_id: String in rested:
			if last_played.get(game_id, "") < last_played.get(next_game, ""):
				next_game = game_id
		next_reason = "rested"
	elif not practice.is_empty():
		next_game = str(practice[0]["game"])
		next_reason = "practice"
	else:
		next_game = practised[0]
		for game_id: String in practised:
			if week_count[game_id] < week_count[next_game]:
				next_game = game_id
		next_reason = "least"

	var sessions: int = 0
	for count: int in week_count.values():
		sessions += count
	return {
		"sessions": sessions,
		"seconds": seconds,
		"days": days.size(),
		"practised": practised,
		"improving": improving,
		"eased": eased,
		"practice": practice,
		"help": help,
		"hints": hints,
		"rested": rested,
		"next_game": next_game,
		"next_reason": next_reason,
	}


## A saved mistake kind in plain words, already translated ("Sometimes put sea animals with flying
## animals"). `step` > 0 adds where Memory sequences usually went wrong. "" for an unknown kind.
static func mistake_text(game_id: String, kind: String, step: int = 0) -> String:
	match game_id:
		"animal-sorting":
			var parts: PackedStringArray = kind.split("->")
			if parts.size() == 2:
				return Loc.t("Sometimes put %s with %s") % [Loc.t(parts[0]), Loc.t(parts[1])]
		"space-focus":
			match kind:
				"tapRed": return Loc.t("Leaving the red stars alone")
				"tapPurple": return Loc.t("Telling purple stars from blue ones")
				"tapYellowNoGlow": return Loc.t("The yellow-star rule (only while the rocket glows)")
		"stop-and-go":
			match kind:
				"tapRedOctagon": return Loc.t("Holding back on red lights")
				"tapRedCircle": return Loc.t("Holding back on round red lights (without the stop-sign shape)")
				"tapSleepy": return Loc.t("Waiting for sleepy lights to wake up")
		"pattern-train":
			match kind:
				"repeatedLast": return Loc.t("Looking back along the whole train, not just the last wagon")
				"wrongFromPattern": return Loc.t("Finding where the pattern starts again")
				"notInPattern": return Loc.t("Choosing a picture that is part of the pattern")
		"freeze-animals":
			if kind == "tapStop": return Loc.t("Leaving the sleeping animals alone")
		"opposite-day":
			if kind == "tapStop": return Loc.t("Holding back on green lights on silly day")
		"sound-stop":
			if kind == "tapStop": return Loc.t("Holding back when the drum sounds")
		"hold-let-go":
			match kind:
				"letGoEarly": return Loc.t("Holding on until the button turns red")
				"letGoOnYellow": return Loc.t("Holding on through the yellow flash")
				"heldTooLong": return Loc.t("Letting go quickly when it turns red")
		"switch-sort":
			match kind:
				"sortedByColor": return Loc.t("Sorting by shape in the shape game")
				"sortedByShape": return Loc.t("Sorting by colour in the colour game")
		"picture-pairs":
			if kind == "noMatch": return Loc.t("Remembering where the cards were")
		"whats-missing":
			if kind == "wrongPicture": return Loc.t("Remembering every picture before they hide")
		"odd-one-out":
			if kind == "sameAsOthers": return Loc.t("Comparing all the cards before choosing")
		"spot-difference":
			if kind == "notDifferent": return Loc.t("Comparing the two pictures part by part")
		"growing-pattern":
			match kind:
				"sameAsLast": return Loc.t("Seeing that the towers keep changing")
				"wrongStep": return Loc.t("Finding how much the towers grow each time")
		"mirror-picture":
			if kind == "notMirrored": return Loc.t("Finding the mirror square (left and right swap)")
		"maze-mouse":
			if kind == "deadEnd": return Loc.t("Looking ahead for dead ends before drawing")
		"quest":
			match kind:
				"wrongTry": return Loc.t("Reading the clue before tapping")
				"wrongStar": return Loc.t("Following the stars in order")
				"wrongPart": return Loc.t("Choosing the part with the right shape and size")
		"garden-row":
			if kind == "missedBlock": return Loc.t("Watching the fox's rows")
		"tower-stack":
			match kind:
				"extraMove": return Loc.t("Planning the moves before starting")
				"poleFull": return Loc.t("Remembering how many balls each pole holds")
		"memory-challenge", "backwards-memory", "sound-memory":
			var text: String = ""
			match kind:
				"wrongOrder": text = Loc.t("Keeping the order of the tiles")
				"notInSequence": text = Loc.t("Remembering which tiles lit up")
			if not text.is_empty() and step > 1:
				text += " " + Loc.t("(usually after %d tiles)") % (step - 1)
			return text
	return ""


## The most common mistake kind in one game's week totals, if it reached MIN_MISTAKES and has words.
## For Memory, the step most sequences broke at is added as "step".
static func _top_mistake(totals: Dictionary) -> Dictionary:
	var best_kind: String = ""
	var best_count: int = 0
	var best_step: int = 0
	var step_count: int = 0
	for kind: Variant in totals:
		var key: String = str(kind)
		var count: int = int(totals[kind])
		if key.begins_with(_STEP_PREFIX):
			if count > step_count:
				step_count = count
				best_step = int(key.trim_prefix(_STEP_PREFIX))
		elif count > best_count or (count == best_count and key < best_kind):
			best_kind = key
			best_count = count
	if best_count < MIN_MISTAKES:
		return {}
	return {"kind": best_kind, "count": best_count, "step": best_step}


## Minutes played on each of the last DAYS local days, oldest first (today last). Results without a
## start time count nowhere.
static func minutes_by_day(results: Array[Dictionary], now_unix: int, tz_bias_minutes: int) -> Array[float]:
	var dates: Array[String] = []
	for back: int in range(DAYS - 1, -1, -1):
		dates.append(Time.get_datetime_string_from_unix_time(now_unix + tz_bias_minutes * 60 - back * 86400).substr(0, 10))
	var minutes: Array[float] = []
	minutes.resize(DAYS)
	minutes.fill(0.0)
	for result: Dictionary in results:
		var started: String = str(result.get("startedAt", ""))
		if started.length() < 10:
			continue
		var day: int = dates.find(_local_date(started, tz_bias_minutes))
		if day >= 0:
			minutes[day] += float(result.get("durationSeconds", 0.0)) / 60.0
	return minutes


## Minutes played per area (game family, GameCatalog.family_of) in the last DAYS days.
static func minutes_by_family(results: Array[Dictionary], now_unix: int) -> Dictionary[String, float]:
	var week_start: String = Time.get_datetime_string_from_unix_time(now_unix - DAYS * 86400)
	var minutes: Dictionary[String, float] = {}
	for result: Dictionary in results:
		if str(result.get("startedAt", "")) < week_start:
			continue
		var family: String = GameCatalog.family_of(str(result.get("gameId", "")))
		minutes[family] = minutes.get(family, 0.0) + float(result.get("durationSeconds", 0.0)) / 60.0
	return minutes


static func _local_date(timestamp: String, tz_bias_minutes: int) -> String:
	var unix: int = Time.get_unix_time_from_datetime_string(timestamp) + tz_bias_minutes * 60
	return Time.get_datetime_string_from_unix_time(unix).substr(0, 10)
