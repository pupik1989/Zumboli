class_name AnimalSortingConfig
extends Resource
## Tunable rules for Animal Sorting. Edit animal_sorting_config.tres instead of changing code.

## Difficulty ladder; level 1 is the first entry. Change one field per step.
@export var levels: Array[AnimalSortingLevel] = []
## Start levels and the comfortable range per age group are in GameCatalog ("levels");
## AbilityEngine picks each session's start level.
## Rounds per session. The level (and so the baskets) only changes between rounds.
@export_range(1, 8) var rounds_per_session: int = 3
## Round accuracy (first tries) at or above this counts as a "good" round.
@export_range(0.0, 1.0) var good_round_accuracy: float = 0.8
## Round accuracy below this counts as a "hard" round.
@export_range(0.0, 1.0) var hard_round_accuracy: float = 0.5
## Good rounds in a row before the level goes up.
@export var up_after_good_rounds: int = 1
## Hard rounds in a row before the level goes down.
@export var down_after_hard_rounds: int = 1
## After this many wrong tries on one item, the right basket wiggles as a hint.
@export_range(1, 5) var hint_after_wrong: int = 2
## Item card size in pixels (a large drag target for small fingers).
## Rules 3 and 4: a good round only moves up if the median time to the first drop is under this
## (ms), and the times are not too uneven (sd / mean). 0 turns a check off; unevenness is off here
## because drag times vary naturally.
@export var slow_rt_ms: float = 8000.0
@export_range(0.0, 2.0) var max_rt_variation: float = 0.0
@export var item_size: float = 300.0
@export var sound_enabled: bool = true
@export var speak_prompts: bool = true
