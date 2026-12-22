class_name Trial
extends RefCounted
## One trial the child may try more than once: counts the wrong tries, says when a hint is due, and
## fixes the result and the response time at the finishing tap (settle), so nothing after it counts.
## No clock or screen inside: callers pass the time and show the hint (see MiniGame._wrong_try).

var _misses_allowed: int = 0
var _hint_after: int = 0
var _hint_repeats: bool = false
var _wrong_tries: int = 0
## Wrong tries since the last right step (or the start), for the hint.
var _since_right_step: int = 0
var _hinted: bool = false
var _started_ms: int = 0
var _settled_ms: int = -1


## Right with at most `misses_allowed` wrong tries. A hint is due at the `hint_after`-th wrong try
## (0: never), and with `hint_repeats` at every one after it too.
func _init(misses_allowed: int = 0, hint_after: int = 0, hint_repeats: bool = false) -> void:
	_misses_allowed = misses_allowed
	_hint_after = hint_after
	_hint_repeats = hint_repeats


## The child may answer from now on. Again when the same trial is shown again after "?": its wrong
## tries stay, only the time starts over.
func begin(now_ms: int) -> void:
	_started_ms = now_ms


## A wrong try. True when a hint is due now. Nothing once settled.
func wrong_try() -> bool:
	if is_settled():
		return false
	_wrong_tries += 1
	_since_right_step += 1
	if _hint_after <= 0:
		return false
	return _since_right_step == _hint_after or (_hint_repeats and _since_right_step > _hint_after)


## Part of the answer is found: the count towards the next hint starts over (the wrong tries stay).
func right_step() -> void:
	_since_right_step = 0


## True the first time it is asked, so a trial's hints count as one however often they show.
func count_hint() -> bool:
	var first: bool = not _hinted
	_hinted = true
	return first


## The finishing tap: the result and the response time are fixed from here on.
func settle(now_ms: int) -> void:
	if not is_settled():
		_settled_ms = now_ms


func is_settled() -> bool:
	return _settled_ms >= 0


## Right so far (the final result once settled).
func is_right() -> bool:
	return _wrong_tries <= _misses_allowed


func wrong_tries() -> int:
	return _wrong_tries


## Time from begin() to the finishing tap, or to `now_ms` while not settled.
func response_ms(now_ms: int) -> float:
	return float((_settled_ms if is_settled() else now_ms) - _started_ms)
