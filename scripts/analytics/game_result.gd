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
