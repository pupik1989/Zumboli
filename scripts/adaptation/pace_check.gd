class_name PaceCheck
extends RefCounted
## Adaptation rules 3 and 4 (docs/04-adaptive-difficulty.md): when a block went well but the
## responses were slow, or very uneven, the level stays instead of going up. Pure, so it is easy to test.

const SLOW: String = "slow but accurate"
const UNEVEN: String = "uneven response times"


## Why a step up should wait, or "" if nothing speaks against it.
## slow_ms or max_variation of 0 (or less) turns that check off.
static func hold_reason(rts_ms: Array[float], slow_ms: float, max_variation: float, min_samples: int = 4) -> String:
	if rts_ms.size() < maxi(min_samples, 1):
		return ""
	if slow_ms > 0.0 and median(rts_ms) > slow_ms:
		return SLOW
	if max_variation > 0.0 and variation(rts_ms) > max_variation:
		return UNEVEN
	return ""


static func median(values: Array[float]) -> float:
	if values.is_empty():
		return 0.0
	var sorted: Array[float] = values.duplicate()
	sorted.sort()
	var mid: int = sorted.size() / 2
	if sorted.size() % 2 == 1:
		return sorted[mid]
	return (sorted[mid - 1] + sorted[mid]) / 2.0


## Coefficient of variation: standard deviation divided by the mean (0 when the mean is 0).
static func variation(values: Array[float]) -> float:
	if values.size() < 2:
		return 0.0
	var mean: float = 0.0
	for v: float in values:
		mean += v
	mean /= values.size()
	if mean <= 0.0:
		return 0.0
	var sum_sq: float = 0.0
	for v: float in values:
		sum_sq += (v - mean) * (v - mean)
	return sqrt(sum_sq / values.size()) / mean
