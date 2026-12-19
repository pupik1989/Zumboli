class_name SpaceFocusLevel
extends Resource
## One step on the Space Focus difficulty ladder. Neighbouring levels differ in one field only.

## Seconds between new stars.
@export var spawn_interval: float = 1.8
## Seconds a star stays before it floats away.
@export var lifetime: float = 3.0
## Most stars on screen at once.
@export_range(1, 6) var max_on_screen: int = 2
## Share of stars that are distractors (red: don't tap).
@export_range(0.0, 0.7) var distractor_ratio: float = 0.3
## Distractors are purple instead of red, so they look more like the blue targets.
@export var similar_distractors: bool = false
## Share of stars that are yellow: tap only while the rocket glows (older children). 0 = off.
@export_range(0.0, 0.5) var yellow_ratio: float = 0.0
