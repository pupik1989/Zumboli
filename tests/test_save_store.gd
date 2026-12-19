extends RefCounted
## Where GameState keeps its data (SaveStore): on disk (FileStore) or in memory (MemoryStore, which
## the test runner uses so tests never write a save file). AppSettings keeps the device settings in
## the same store.

var failures: Array[String] = []


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func test_memory_store_keeps_the_save_and_settings() -> void:
	var store: MemoryStore = MemoryStore.new()
	check(store.read_save() == "", "nothing saved yet")
	check(store.write_save("{\"a\": 1}"), "write works")
	check(store.read_save() == "{\"a\": 1}", "read back")
	store.delete_save()
	check(store.read_save() == "", "deleted")
	check(int(store.setting("x", 7)) == 7, "unset setting: the default")
	store.set_setting("x", 3)
	check(int(store.setting("x", 7)) == 3, "setting read back")


func test_memory_store_reads_through_to_its_base_until_written() -> void:
	var base: MemoryStore = MemoryStore.new()
	base.write_save("base")
	base.set_setting("x", 1)
	var store: MemoryStore = MemoryStore.new(base)
	check(store.read_save() == "base" and int(store.setting("x", 0)) == 1, "sees the base's data")
	store.write_save("mine")
	store.set_setting("x", 2)
	check(store.read_save() == "mine" and int(store.setting("x", 0)) == 2, "its own data after writing")
	check(base.read_save() == "base" and int(base.setting("x", 0)) == 1, "the base is never changed")
	store.delete_save()
	check(store.read_save() == "" and base.read_save() == "base", "delete hides the base's save, keeps it")


func test_file_store_round_trip() -> void:
	var store: FileStore = FileStore.new("user://store_test_save.json", "user://store_test_settings.cfg")
	store.delete_save()
	check(store.read_save() == "", "no file yet")
	check(store.write_save("hello"), "write works")
	check(store.read_save() == "hello", "read back from disk")
	store.set_setting("x", 5)
	check(int(FileStore.new("user://store_test_save.json", "user://store_test_settings.cfg").setting("x", 0)) == 5, "settings kept on disk")
	store.delete_save()
	check(store.read_save() == "", "deleted")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://store_test_settings.cfg"))


func test_tests_never_write_to_disk() -> void:
	check(GameState.store() is MemoryStore, "the test runner keeps GameState in memory")


func test_game_state_saves_and_loads_through_its_store() -> void:
	var before: SaveStore = GameState.store()
	var store: MemoryStore = MemoryStore.new()
	GameState.use_store(store)
	check(GameState.players().size() == 1, "an empty store: one default child")
	var id: String = GameState.add_player("Dana", 6, GameState.AVATARS[1])
	GameState.use_store(store)
	check(not GameState.find_player(id).is_empty(), "the child is loaded back from the store")
	check(store.read_save().contains("Dana"), "saved as text in the store")
	GameState.use_store(before)


func test_settings_live_in_the_store() -> void:
	var store: MemoryStore = MemoryStore.new()
	var settings: AppSettings = AppSettings.new(store)
	check(settings.play_limit_minutes() == 0, "no limit by default")
	settings.set_play_limit_minutes(20)
	check(settings.play_limit_minutes() == 20 and int(store.setting("play_limit", 0)) == 20, "saved in the store")
	store.set_setting("language", "xx")
	check(settings.language() == Loc.DEFAULT, "an unknown saved language: the default")
	store.set_setting("language", "en")
	settings.set_language("xx")
	check(str(store.setting("language", "")) == "en", "an unknown language is not saved")
