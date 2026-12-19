class_name StoryVoice
extends RefCounted
## The stories' narration. For now the device voice (Speech); recorded clips per scene plug in here
## later (story id + scene index), without changing the scene player.


static func say(_story_id: String, _index: int, text: String) -> void:
	Speech.say(text)


static func stop() -> void:
	Speech.stop()


static func is_speaking() -> bool:
	return Speech.is_speaking()
