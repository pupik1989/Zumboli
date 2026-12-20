class_name ChildReport
extends RefCounted
## Every number the parent's Progress panel shows for one child, worked out from saved results,
## levels and the adventure path alone (data only: wording stays in the panel).

## One played game: how often, how it went lately, and where its level stands.
class Row extends RefCounted:
	var game_id: String = ""
	var sessions: int = 0
	## Good share of the last (at most) 10 finished sessions, oldest first.
	var trend: Array[float] = []
	var start_level: int = 1
	var level_now: int = 1

## How many recent finished sessions a row's trend keeps.
const RECENT: int = 10

var games_played: int = 0
var seconds: float = 0.0
## Start time of the latest result ("" if none).
var last_played: String = ""
var stops_finished: int = 0
var treasures_found: int = 0
## One row per catalog game with results (offered to the age or not), catalog order.
var rows: Array[Row] = []
## Game ids offered to the age with no results, catalog order.
var unplayed: Array[String] = []
## Every result, newest first.
var history: Array[GameResult] = []
## WeeklySummary.build for the same results.
var week: Dictionary = {}
var minutes_by_day: Array[float] = []
var minutes_by_family: Dictionary[String, float] = {}
## "" (no focus), then the on-path games a parent may choose as focus, catalog order.
var focus_choices: Array[String] = []


## `levels`: game id -> saved level (missing = 0).
## `focus`: the child's current path focus game ("" = none).
static func build(results: Array[GameResult], levels: Dictionary, stops_finished: int, focus: String, group: String, now_unix: int, tz_bias: int) -> ChildReport:
	var report: ChildReport = ChildReport.new()
	report.games_played = results.size()
	report.stops_finished = stops_finished
	report.treasures_found = PathPlanner.treasures_found(stops_finished)

	var oldest_first: Array[GameResult] = results.duplicate()
	oldest_first.sort_custom(func(a: GameResult, b: GameResult) -> bool:
		return a.started_at < b.started_at)
	for result: GameResult in oldest_first:
		report.seconds += result.duration_seconds
		if result.started_at > report.last_played:
			report.last_played = result.started_at
	report.history = oldest_first.duplicate()
	report.history.reverse()

	report.focus_choices = _focus_choices(focus, group)
	for game: Dictionary in GameCatalog.GAMES:
		var game_id: String = str(game["id"])
		var played: Array[GameResult] = []
		for result: GameResult in oldest_first:
			if result.game_id == game_id:
				played.append(result)
		if played.is_empty():
			if GameCatalog.allowed_for(game, group):
				report.unplayed.append(game_id)
			continue
		report.rows.append(_row(game_id, played, int(levels.get(game_id, 0))))

	report.week = WeeklySummary.build(results, now_unix, tz_bias, group)
	report.minutes_by_day = WeeklySummary.minutes_by_day(results, now_unix, tz_bias)
	report.minutes_by_family = WeeklySummary.minutes_by_family(results, now_unix)
	return report


## `played` is oldest first and not empty.
static func _row(game_id: String, played: Array[GameResult], saved_level: int) -> Row:
	var row: Row = Row.new()
	row.game_id = game_id
	row.sessions = played.size()
	for result: GameResult in played:
		if result.completed:
			row.trend.append(result.good_share())
	if row.trend.size() > RECENT:
		row.trend = row.trend.slice(row.trend.size() - RECENT)
	row.start_level = maxi(1, played[0].start_level)
	var last_difficulty: int = played[played.size() - 1].difficulty_level
	if saved_level > 0:
		row.level_now = saved_level
	elif last_difficulty > 0:
		row.level_now = last_difficulty
	else:
		row.level_now = row.start_level
	row.level_now = maxi(1, row.level_now)
	return row


static func _focus_choices(focus: String, group: String) -> Array[String]:
	var choices: Array[String] = [""]
	for game: Dictionary in GameCatalog.GAMES:
		if not GameCatalog.on_path_game(game):
			continue
		if GameCatalog.allowed_for(game, group) or str(game["id"]) == focus:
			choices.append(str(game["id"]))
	return choices
