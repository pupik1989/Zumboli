class_name Staircase
extends RefCounted
## Transparent rule-based difficulty: go up after N correct in a row, down after M wrong in a row.
## Changes one level at a time, stays within [min_level, max_level], and logs every decision.

var level: int
var min_level: int
var max_level: int
var up_after_correct: int
var down_after_wrong: int
## Every level change: {"trial", "from", "to", "reason"}.
var decisions: Array[Dictionary] = []

var _correct_streak: int = 0
var _wrong_streak: int = 0
var _trial: int = 0


func _init(start_level: int, min_lvl: int, max_lvl: int, up_after: int = 2, down_after: int = 1) -> void:
	min_level = min_lvl
	max_level = max_lvl
	level = clampi(start_level, min_lvl, max_lvl)
	up_after_correct = up_after
	down_after_wrong = down_after


## Correct trials in a row since the last change (or hold).
func correct_streak() -> int:
	return _correct_streak


## Records one trial outcome and returns the level change (-1, 0 or +1).
## A non-empty hold_reason stops a step up (the level stays and the hold is logged with from == to),
## e.g. for slow-but-accurate or uneven responses. Steps down are never held.
func record(correct: bool, hold_reason: String = "") -> int:
	_trial += 1
	if correct:
		_correct_streak += 1
		_wrong_streak = 0
	else:
		_wrong_streak += 1
		_correct_streak = 0

	var delta: int = 0
	var reason: String = ""
	if _correct_streak >= up_after_correct:
		_correct_streak = 0
		if level < max_level:
			if not hold_reason.is_empty():
				decisions.append({"trial": _trial, "from": level, "to": level, "reason": "stayed: " + hold_reason})
				return 0
			delta = 1
			reason = "%d correct in a row" % up_after_correct
	elif _wrong_streak >= down_after_wrong:
		_wrong_streak = 0
		if level > min_level:
			delta = -1
			reason = "%d wrong in a row" % down_after_wrong

	if delta != 0:
		decisions.append({"trial": _trial, "from": level, "to": level + delta, "reason": reason})
		level += delta
	return delta
