class_name SpaceFocusConfig
extends Resource
## Tunable rules for Space Focus. Edit space_focus_config.tres instead of changing code.

## Difficulty ladder; level 1 is the first entry. Change one field per step.
@export var levels: Array[SpaceFocusLevel] = []
## Start levels and the comfortable range per age group are in GameCatalog ("levels");
## AbilityEngine picks each session's start level.
## Stars per session (each star is one trial).
@export_range(6, 60) var stars_per_session: int = 24
## Difficulty is checked after every block of this many stars.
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
## Yellow-star levels: seconds the rocket glows, then seconds it doesn't.
@export var glow_on_time: float = 6.0
@export var glow_off_time: float = 6.0
## A target star nobody tapped glows and pulses twice before it fades, so the child sees what was
## missed (natural feedback, see docs/matific-review.md). Off: it just fades, as before.
@export var show_missed_targets: bool = true
## Star size in pixels (large touch targets for small fingers).
@export var star_size: float = 150.0
@export var sound_enabled: bool = true
@export var speak_prompts: bool = true
