class_name SaveStore
extends RefCounted
## Where GameState keeps its data: the save (one text, the JSON GameState writes) and the device
## settings (key -> value). FileStore keeps them on disk; MemoryStore in memory (the test runner,
## so tests never write a save file). This base keeps nothing.


## The saved text, or "" when there is none.
func read_save() -> String:
	return ""


## True when it was kept.
func write_save(_text: String) -> bool:
	return false


func delete_save() -> void:
	pass


func setting(_key: String, default: Variant) -> Variant:
	return default


func set_setting(_key: String, _value: Variant) -> void:
	pass
