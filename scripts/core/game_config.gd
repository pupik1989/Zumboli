class_name GameConfig
extends Resource
## What every game's config shares: how long a session is, and the sound and speech switches. The
## parent area (GameGuide) reads the same session length the games do. Edit the .tres, not the code.

## A full session, counted in the game's own unit (rounds, boards, lights, stars...). Younger
## children get fewer (see `length_for`).
@export_range(1, 60) var session_count: int = 3
## A session never shrinks below this, whatever the age group.
@export_range(1, 20) var session_min: int = 1
@export var sound_enabled: bool = true
## Read prompts aloud with the device's built-in text-to-speech (until recorded voice exists).
@export var speak_prompts: bool = true


## How long a session is for an age group: `session_count` scaled down, never below `session_min`.
func length_for(group: String) -> int:
	return AgeGroups.scaled_count(session_count, group, session_min)
