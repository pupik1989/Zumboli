class_name FileStore
extends SaveStore
## The real store: the save in user://save.json, the device settings in user://settings.cfg
## (section "app"). Settings survive "delete all data"; the save does not.

const SAVE_PATH: String = "user://save.json"
const SETTINGS_PATH: String = "user://settings.cfg"

var _save_path: String = SAVE_PATH
var _settings_path: String = SETTINGS_PATH


func _init(save_path: String = SAVE_PATH, settings_path: String = SETTINGS_PATH) -> void:
	_save_path = save_path
	_settings_path = settings_path


func read_save() -> String:
	if not FileAccess.file_exists(_save_path):
		return ""
	var file: FileAccess = FileAccess.open(_save_path, FileAccess.READ)
	return file.get_as_text() if file != null else ""


func write_save(text: String) -> bool:
	var file: FileAccess = FileAccess.open(_save_path, FileAccess.WRITE)
	if file == null:
		push_error("Could not save game data: %s" % error_string(FileAccess.get_open_error()))
		return false
	file.store_string(text)
	return true


func delete_save() -> void:
	if FileAccess.file_exists(_save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(_save_path))


func setting(key: String, default: Variant) -> Variant:
	var settings: ConfigFile = ConfigFile.new()
	settings.load(_settings_path)
	return settings.get_value("app", key, default)


func set_setting(key: String, value: Variant) -> void:
	var settings: ConfigFile = ConfigFile.new()
	settings.load(_settings_path)
	settings.set_value("app", key, value)
	settings.save(_settings_path)
