class_name MemoryConfig
extends Resource
## Tunable rules for Memory Challenge and its Backwards Memory form (one config each).
## Edit the .tres files instead of changing code.

## Backwards Memory: tap the sequence back from the last tile to the first.
@export var reverse: bool = false

@export_range(1, 9) var min_length: int = 2
@export_range(1, 9) var max_length: int = 7
## Start lengths and the comfortable range per age group are in GameCatalog ("levels");
## AbilityEngine picks each session's start length.
@export_range(1, 30) var rounds: int = 8
@export_range(3, 9) var tile_count: int = 6
@export_range(1, 6) var columns: int = 3
## Seconds each tile stays lit while the sequence is shown.
@export var show_time: float = 0.7
## Pause between lit tiles while the sequence is shown.
@export var gap_time: float = 0.35
## Correct rounds in a row before the sequence gets longer.
@export var up_after_correct: int = 2
## Wrong rounds in a row before the sequence gets shorter.
@export var down_after_wrong: int = 1
## Rules 3 and 4: the sequence only gets longer if the median gap between taps (over the correct
## rounds in a row) is under this (ms), and the gaps are not too uneven (sd / mean). 0 turns a check off.
@export var slow_tap_ms: float = 2500.0
@export_range(0.0, 2.0) var max_rt_variation: float = 0.6
## Tile notes and feedback chimes.
@export var sound_enabled: bool = true
## Read prompts aloud with the device's built-in text-to-speech (until recorded voice exists).
@export var speak_prompts: bool = true
## After a wrong round, show the same sequence again ("Look again!"), so the child sees what it was.
## The replay is not scored and doesn't change the level.
@export var replay_after_miss: bool = true
## How much slower than normal the replay is shown (multiplies show_time and gap_time).
@export_range(1.0, 2.0) var replay_slowdown: float = 1.3
## Sequence length used in the "show me how" demo.
@export_range(1, 4) var demo_length: int = 2
