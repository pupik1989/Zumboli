class_name StopAndGoConfig
extends TrialStreamConfig
## Tunable rules for Stop & Go. Edit the .tres file instead of changing code.

## Difficulty ladder; level 1 is the first entry. Change one field per step.
@export var levels: Array[StopAndGoLevel] = []
## Sleepy lights wake after a random number of seconds in this range (random, so it can't be counted).
@export var wake_delay_min: float = 1.0
@export var wake_delay_max: float = 2.5
## Light size in pixels (a large touch target for small fingers).
@export var light_size: float = 300.0


func level_count() -> int:
	return levels.size()
