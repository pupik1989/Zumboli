class_name StopAndGoConfig
extends TrialStreamConfig
## Tunable rules for Stop & Go and its forms (Opposite Day, Sound Stop, Freeze Animals: one config
## each). Edit the .tres files instead of changing code.

## What the child sees and hears; the game underneath is the same (tap "go", leave "stop").
## LIGHTS: green tap, red stop. OPPOSITE: red tap, green stop. SOUNDS: a high bell tap, a low drum
## stop (levels with `shape_cue` also show a bell or drum picture). ANIMALS: animals pop up around the
## field, tap them; leave the sleeping one (levels with `shape_cue` show it as a sleepy face).
enum Rule { LIGHTS, OPPOSITE, SOUNDS, ANIMALS }

@export var rule: Rule = Rule.LIGHTS

## Difficulty ladder; level 1 is the first entry. Change one field per step.
@export var levels: Array[StopAndGoLevel] = []
## Sleepy lights wake after a random number of seconds in this range (random, so it can't be counted).
@export var wake_delay_min: float = 1.0
@export var wake_delay_max: float = 2.5
## Light size in pixels (a large touch target for small fingers).
@export var light_size: float = 300.0


func level_count() -> int:
	return levels.size()
