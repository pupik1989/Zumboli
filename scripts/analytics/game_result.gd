class_name GameResult
extends RefCounted
## Gameplay metrics for one finished game session (matches the "Game Result" data model).

var game_id: String = ""
var started_at: String = ""
var duration_seconds: float = 0.0
var start_level: int = 0
var difficulty_level: int = 0
var max_level_reached: int = 0
var total_trials: int = 0
var correct_answers: int = 0
var incorrect_answers: int = 0
var missed_targets: int = 0
## Distractors correctly left alone (inhibition).
var correct_inhibitions: int = 0
## Taps that came before the allowed moment (Stop & Go: tapping a sleepy light before it wakes).
var premature_responses: int = 0
var average_reaction_time_ms: float = 0.0
## Spread of reaction times: lower means steadier attention.
var reaction_time_sd_ms: float = 0.0
## False when the child left the game part-way ("stopped early" for parents).
var completed: bool = true
## "?" presses during play: the child asked to be shown how again.
var help_requests: int = 0
## Hints the game gave by itself: Animal Sorting's basket wiggle, Memory's "Look again!" replay.
var hints_shown: int = 0
## Kinds of mistakes, counted. The keys depend on the game (see docs/05-data-model.md); empty if none.
var error_types: Dictionary[String, int] = {}
## A game's own counts (e.g. Garden Row: wins, draws, losses, blocks); saved as "extra" when set.
var extra: Dictionary = {}
## Where on the adventure path this game was played (-1 when not played from the path); saved by PlayerProgress.
var path_step: int = -1
## Which play session (one sitting) the result belongs to; saved by PlayerProgress.
var session_id: String = ""


## A result read back from its saved Dictionary; a missing key gets the same default a new result has
## (a result saved without "completed" counts as finished).
static func from_dict(d: Dictionary) -> GameResult:
	var r: GameResult = GameResult.new()
	r.game_id = str(d.get("gameId", ""))
	r.started_at = str(d.get("startedAt", ""))
	r.duration_seconds = float(d.get("durationSeconds", 0.0))
	r.start_level = int(d.get("startLevel", 0))
	r.difficulty_level = int(d.get("difficultyLevel", 0))
	r.max_level_reached = int(d.get("maxLevelReached", 0))
	r.total_trials = int(d.get("totalTrials", 0))
	r.correct_answers = int(d.get("correctAnswers", 0))
	r.incorrect_answers = int(d.get("incorrectAnswers", 0))
	r.missed_targets = int(d.get("missedTargets", 0))
	r.correct_inhibitions = int(d.get("correctInhibitions", 0))
	r.premature_responses = int(d.get("prematureResponses", 0))
	r.average_reaction_time_ms = float(d.get("averageReactionTimeMs", 0.0))
	r.reaction_time_sd_ms = float(d.get("reactionTimeSdMs", 0.0))
	r.completed = bool(d.get("completed", true))
	r.help_requests = int(d.get("helpRequests", 0))
	r.hints_shown = int(d.get("hintsShown", 0))
	var kinds: Variant = d.get("errorTypes", {})
	if kinds is Dictionary:
		for kind: Variant in (kinds as Dictionary):
			var count: Variant = (kinds as Dictionary)[kind]
			if kind is String and (count is int or count is float):
				r.error_types[kind] = int(count)
	var extra_value: Variant = d.get("extra", {})
	if extra_value is Dictionary:
		r.extra = (extra_value as Dictionary).duplicate()
	r.path_step = int(d.get("pathStep", -1))
	r.session_id = str(d.get("sessionId", ""))
	return r


## Saved results as GameResults, in the same order.
static func list_from(results: Array[Dictionary]) -> Array[GameResult]:
	var out: Array[GameResult] = []
	for d: Dictionary in results:
		out.append(from_dict(d))
	return out


## Share of trials that went well: right taps plus correctly held-back taps, out of all trials (0 if none).
func good_share() -> float:
	if total_trials <= 0:
		return 0.0
	return float(correct_answers + correct_inhibitions) / float(total_trials)


func to_dict() -> Dictionary:
	var out: Dictionary = {
		"gameId": game_id,
		"startedAt": started_at,
		"durationSeconds": snappedf(duration_seconds, 0.01),
		"startLevel": start_level,
		"difficultyLevel": difficulty_level,
		"maxLevelReached": max_level_reached,
		"totalTrials": total_trials,
		"correctAnswers": correct_answers,
		"incorrectAnswers": incorrect_answers,
		"missedTargets": missed_targets,
		"correctInhibitions": correct_inhibitions,
		"prematureResponses": premature_responses,
		"averageReactionTimeMs": roundf(average_reaction_time_ms),
		"reactionTimeSdMs": roundf(reaction_time_sd_ms),
		"completed": completed,
		"helpRequests": help_requests,
		"hintsShown": hints_shown,
		"errorTypes": error_types.duplicate(),
	}
	if not extra.is_empty():
		out["extra"] = extra.duplicate()
	return out
