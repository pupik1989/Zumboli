class_name TrialStreamConfig
extends GameConfig
## Tunable rules for a game built on TrialStreamGame (one .tres per game). Edit the .tres instead of
## changing code. A session is `session_count` trials. Each game adds its own ladder, `levels`: start
## levels and the comfortable range per age group are in GameCatalog ("levels"), and AbilityEngine
## picks each session's start level.

## Difficulty is checked after every block of this many trials.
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
## A target nobody tapped shows itself once more before it fades, so the child sees what was missed
## (natural feedback, see docs/matific-review.md). Off: it just fades.
@export var show_missed_targets: bool = true


## How many levels the game's ladder has.
func level_count() -> int:
	return 1
