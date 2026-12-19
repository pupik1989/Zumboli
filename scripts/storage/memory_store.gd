class_name MemoryStore
extends SaveStore
## A store in memory. With a `base` store it starts as a copy of it (read through until written)
## and never changes the base: the test runner puts GameState on MemoryStore.new(FileStore.new()),
## so tests see the test user folder's data but never write to it.

var _base: SaveStore = null
## null until written or deleted here (then the base's save is no longer read).
var _save: Variant = null
var _settings: Dictionary = {}


func _init(base: SaveStore = null) -> void:
	_base = base


func read_save() -> String:
	if _save != null:
		return str(_save)
	return _base.read_save() if _base != null else ""


func write_save(text: String) -> bool:
	_save = text
	return true


func delete_save() -> void:
	_save = ""


func setting(key: String, default: Variant) -> Variant:
	if _settings.has(key):
		return _settings[key]
	return _base.setting(key, default) if _base != null else default


func set_setting(key: String, value: Variant) -> void:
	_settings[key] = value
