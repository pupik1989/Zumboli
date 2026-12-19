class_name StopAndGoLevel
extends Resource
## One step on the Stop & Go difficulty ladder. Neighbouring levels differ in one field only.

## Seconds of empty field between one light leaving and the next appearing.
@export var gap: float = 1.4
## Seconds a light can still be tapped (never shown to the child as a countdown).
@export var response_window: float = 2.5
## Share of lights that are red (don't tap).
@export_range(0.0, 0.6) var stop_ratio: float = 0.25
## Red lights are drawn as octagons (stop-sign shape), an extra cue besides colour.
@export var shape_cue: bool = true
## Share of lights that start asleep: wait until they wake up, then tap (older children). 0 = off.
@export_range(0.0, 0.5) var sleepy_ratio: float = 0.0
