class_name RoundGameConfig
extends Resource
## Tunable rules for a game built on RoundGame (one .tres per game). Edit the .tres instead of
## changing code.

## Difficulty ladder; level 1 is the first entry. Each entry holds the game's own level fields (see
## the game's script); neighbouring levels should differ in one field only.
@export var levels: Array[Dictionary] = []
## Rounds per full session (younger children get fewer, never below `min_rounds`).
@export_range(1, 20) var rounds_per_session: int = 4
@export_range(1, 10) var min_rounds: int = 2
## Trials per round. A round is also the adaptation block: the level only changes between rounds.
@export_range(1, 12) var trials_per_round: int = 3
## Round accuracy at or above this counts as a "good" round, below `hard_round_accuracy` as "hard".
@export_range(0.0, 1.0) var good_round_accuracy: float = 0.8
@export_range(0.0, 1.0) var hard_round_accuracy: float = 0.5
## Good rounds in a row before the level goes up; hard rounds in a row before it goes down.
@export var up_after_good_rounds: int = 1
@export var down_after_hard_rounds: int = 1
## Rules 3 and 4 (PaceCheck): a good round only moves up if the median answer time is under this
## (ms, times the age group's pace) and the times are not too uneven (sd / mean). 0 turns a check off.
@export var slow_rt_ms: float = 8000.0
@export_range(0.0, 2.0) var max_rt_variation: float = 0.8
## Painted background (optional); else a calm gradient in these colours.
@export_file("*.png") var background_art: String = ""
## How much white things in the painted background glitter (snow 1.0; exactly 0.8 = candy land).
@export var background_glitter: float = 0.4
## False where the painted water is ice (the snow background), so it stays still.
@export var background_water_flows: bool = true
## Water only flows below this height (0..1 of the picture), so a blue sky above it stays still.
@export var background_water_from_y: float = 0.0
@export var top_color: Color = Color(0.16, 0.21, 0.38)
@export var bottom_color: Color = Color(0.09, 0.11, 0.2)
@export var sound_enabled: bool = true
## Read prompts aloud with the device's built-in text-to-speech (until recorded voice exists).
@export var speak_prompts: bool = true
