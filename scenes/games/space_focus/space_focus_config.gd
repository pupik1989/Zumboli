class_name SpaceFocusConfig
extends TrialStreamConfig
## Tunable rules for Space Focus. Edit space_focus_config.tres instead of changing code.

## Difficulty ladder; level 1 is the first entry. Change one field per step.
@export var levels: Array[SpaceFocusLevel] = []
## Yellow-star levels: seconds the rocket glows, then seconds it doesn't.
@export var glow_on_time: float = 6.0
@export var glow_off_time: float = 6.0
## Star size in pixels (large touch targets for small fingers).
@export var star_size: float = 150.0


func level_count() -> int:
	return levels.size()
