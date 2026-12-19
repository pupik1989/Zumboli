class_name StopAndGoConfig
extends Resource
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
## Start levels and the comfortable range per age group are in GameCatalog ("levels");
## AbilityEngine picks each session's start level.
## Lights per session (each light is one trial).
@export_range(6, 60) var lights_per_session: int = 24
## Difficulty is checked after every block of this many lights.
@export_range(3, 12) var block_size: int = 6
## Block accuracy at or above this counts as a "good" block.
@export_range(0.0, 1.0) var good_block_accuracy: float = 0.8
## Block accuracy below this counts as a "hard" block.
@export_range(0.0, 1.0) var hard_block_accuracy: float = 0.5
## Good blocks in a row before the level goes up.
@export var up_after_good_blocks: int = 1
## Hard blocks in a row before the level goes down.
@export var down_after_hard_blocks: int = 1
## Rules 3 and 4: a good block only moves up if the median tap time is under this share of the
## level's time window, and the tap times are not too uneven (sd / mean). 0 turns a check off.
@export_range(0.0, 1.0) var slow_rt_share: float = 0.75
@export_range(0.0, 2.0) var max_rt_variation: float = 0.5
## Sleepy lights wake after a random number of seconds in this range (random, so it can't be counted).
@export var wake_delay_min: float = 1.0
@export var wake_delay_max: float = 2.5
## A green light nobody tapped bounces once before it fades, so the child sees what was missed
## (natural feedback, see docs/matific-review.md). Off: it just fades, as before.
@export var show_missed_targets: bool = true
## Light size in pixels (a large touch target for small fingers).
@export var light_size: float = 300.0
@export var sound_enabled: bool = true
@export var speak_prompts: bool = true
