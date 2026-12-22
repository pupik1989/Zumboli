extends Node
## Global game state (autoload "GameState"): child profiles, and for each child their difficulty
## levels, session results, adaptation log and one-time flags; and the device settings (`settings`,
## AppSettings). Everything is kept in a SaveStore (FileStore: user://save.json and settings.cfg;
## the test runner swaps in a MemoryStore). No data leaves the device.
##
## Games only use the per-child calls (get_level, record_session, get_results, has_flag, set_flag,
## child_age); those always act on the active child. If no child exists yet, a default one is
## created on first use, so a child can start playing before a parent has set anything up.

const _SAVE_VERSION: int = 2
## Twemoji animal faces a child can pick as their picture (files in res://assets/twemoji/).
const AVATARS: Array[String] = [
	"1f436", "1f431", "1f430", "1f43b", "1f981", "1f418",
	"1f437", "1f42e", "1f433", "1f989", "1f98b", "1f419",
]
const MIN_AGE: int = 4
const MAX_AGE: int = 8

## Profiles: {"playerId", "displayName", "age" (0 = not set), "ageGroup" ("" = from the age, or
## an AgeGroups id a parent picked), "avatar", "createdAt", "cameraEnabled"}.
var _players: Array[Dictionary] = []
var _active_id: String = ""
## Each child's saved progress (see PlayerProgress), by player id.
var _progress: Dictionary[String, PlayerProgress] = {}
## Set once a child has been chosen since the app started (not saved), so the
## "Who's playing?" screen shows once per launch.
var player_chosen: bool = false

## The scene a game's Home button goes back to (free play, the Adventure path, or the menu). Not saved.
var return_scene: String = "res://scenes/main_menu.tscn"
## The family the family picker shows (a GameCatalog.FAMILIES id), set by the home screen. Not saved.
var picker_family: String = ""

## The device settings (language, sound, voice, font, play-time limit, ...), in the same store.
var settings: AppSettings
var _store: SaveStore = FileStore.new()


func _init() -> void:
	settings = AppSettings.new(_store)


func _ready() -> void:
	Art.warm()
	AppFont.watch(get_tree())
	settings.apply_all()
	load_data()


## The store everything is kept in (FileStore unless use_store chose another).
func store() -> SaveStore:
	return _store


## Keeps everything in `store` from now on, and loads the children's data from it (the test runner
## uses a MemoryStore, so tests never write to disk). Settings are read from it too; call
## settings.apply_all() to apply them.
func use_store(store_choice: SaveStore) -> void:
	_store = store_choice
	settings = AppSettings.new(_store)
	load_data()


# --- Device settings (AppSettings) and play time ---------------------------------------------

## Skip next to Go! on a child's Adventure path (on unless a parent turned it off for that child).
## Saved in the child's path as "skip". Without `player_id`, the active child.
func path_skip_on(player_id: String = "") -> bool:
	var id: String = player_id if not player_id.is_empty() else _ensure_active()
	var progress: PlayerProgress = progress_of(id)
	if progress == null:
		return true
	return progress.adventure(AgeGroups.for_player(find_player(id))).skip_on()


func set_path_skip_on(player_id: String, on: bool) -> void:
	var progress: PlayerProgress = progress_of(player_id)
	if progress == null:
		return
	progress.adventure(AgeGroups.for_player(find_player(player_id))).set_skip_on(on)
	save_data()


## Minutes `player_id` played today (local day), from their game results.
func minutes_played_today(player_id: String) -> float:
	var bias: int = int(Time.get_time_zone_from_system().get("bias", 0))
	var all: Array[GameResult] = GameResult.list_from(results_for(player_id))
	var days: Array[float] = WeeklySummary.minutes_by_day(all, int(Time.get_unix_time_from_system()), bias)
	return days[days.size() - 1]


## True when the active child has used up today's play time (never when there is no limit).
func play_time_is_up() -> bool:
	var limit: int = settings.play_limit_minutes()
	return limit > 0 and minutes_played_today(_ensure_active()) >= limit


# --- Per-child data used by the games ----------------------------------------------------------

## One-time markers such as "memory-challenge.demo-seen" (per child, so each child sees the demos).
func has_flag(key: String) -> bool:
	return _progress[_ensure_active()].has_flag(key)


func set_flag(key: String) -> void:
	_progress[_ensure_active()].set_flag(key)
	save_data()


## The level the last session of `game_id` ended at (0 if never played).
func get_level(game_id: String, default_level: int = 0) -> int:
	var progress: PlayerProgress = _progress[_ensure_active()]
	return progress.level(game_id, default_level)


## The active child's age (4–8), or 0 if a parent hasn't set it.
func child_age() -> int:
	return int(active_player().get("age", 0))


## The active child's age group (see AgeGroups).
func age_group() -> String:
	return AgeGroups.for_player(active_player())


## How the next session of `game_id` is played by the active child: start level, level range,
## pace and length (see AbilityEngine.plan).
func session_plan(game_id: String) -> Dictionary:
	var id: String = _ensure_active()
	return AbilityEngine.plan(game_id, age_group(), ability_for(id, game_id), int(Time.get_unix_time_from_system()))


## A child's AbilityEngine record for a game. Children who played before the engine existed get
## one from their saved level and finished sessions.
func ability_for(player_id: String, game_id: String) -> Dictionary:
	var progress: PlayerProgress = progress_of(player_id)
	if progress == null:
		return AbilityEngine.record_from_history(0, 0, "")
	return progress.ability_for(game_id)


## Stores a session (finished, or left part-way with result.completed false), the level to resume
## at next time, and every difficulty change made. Saving the same game run again (same gameId and
## startedAt, e.g. saved when the app was paused and then finished) replaces the earlier entry and
## its log lines, so a run is never counted twice.
## With a `ticket` (an Adventure path stop, see start_current_stop) for the active child and this game,
## the result carries "pathStep", and a finished run moves the child on (once).
func record_session(result: GameResult, next_level: int, decisions: Array[Dictionary], ticket: PathTicket = null) -> void:
	var id: String = _ensure_active()
	_progress[id].record_session(id, result, next_level, decisions, age_group(), Time.get_datetime_string_from_system(true), ticket)
	save_data()


## A ticket for the stop the active child stands on, for the game PathMap starts there (see
## PathTicket and record_session).
func start_current_stop() -> PathTicket:
	var id: String = _ensure_active()
	return _progress[id].adventure(age_group()).ticket(id)


## The active child skips the stop they stand on: it is recorded with "skipped": true and they move
## on to the next stop.
func skip_current_stop() -> bool:
	var adventure: Adventure = _progress[_ensure_active()].adventure(age_group())
	if not adventure.skip(adventure.current(), Time.get_datetime_string_from_system(true)):
		return false
	save_data()
	return true


## What screens show of a child's Adventure path (the active child without `player_id`).
## A copy: what a screen does to it never reaches the save. An unknown child gets an empty path.
func adventure_view(player_id: String = "") -> Adventure:
	var id: String = player_id if not player_id.is_empty() else _ensure_active()
	var group: String = AgeGroups.for_player(find_player(id))
	var progress: PlayerProgress = progress_of(id)
	if progress == null:
		return Adventure.new(Adventure.empty_path(randi()), group)
	return Adventure.new((progress.to_dict()["path"] as Dictionary).duplicate(true), group)


## A child's picture stories (StoryProgress): which one is on, and how far each one got. A copy: the
## calls below (advance_story, mark_story_intro_seen, restart_story) are the only way to change them.
func story_for(player_id: String) -> Dictionary:
	return _story_data(player_id).duplicate(true)


## The active child's stories (a copy, see story_for).
func story() -> Dictionary:
	return story_for(_ensure_active())


## The Quest solved the active child's story `id` one moment on; saved at once. The moment, or -1.
func advance_story(id: String) -> int:
	var moment: int = StoryProgress.advance(_story_data(_ensure_active()), id)
	if moment > 0:
		save_data()
	return moment


## The Quest played story `id`'s intro for the active child.
func mark_story_intro_seen(id: String) -> void:
	StoryProgress.mark_seen(_story_data(_ensure_active()), id)
	save_data()


## "Start again" for a story a child finished (parent Settings).
func restart_story(player_id: String, id: String) -> void:
	if find_player(player_id).is_empty():
		return
	StoryProgress.restart(_story_data(player_id), id)
	save_data()


## The saved stories of a child (made if missing); an empty one, not saved, for an unknown child.
func _story_data(player_id: String) -> Dictionary:
	var progress: PlayerProgress = progress_of(player_id)
	if progress == null:
		return StoryProgress.empty()
	return progress.story()


## How many stickers the active child has: one for each treasure they passed on the path.
func stickers_found() -> int:
	return Adventure.treasures_found(adventure_view().current())


## The active child's sticker book (a copy: place_sticker and see_stickers change it).
func sticker_book() -> Dictionary:
	return _progress[_ensure_active()].stickers().duplicate(true)


## The active child put their sticker `n` at `at` (0..1 of the picture); saved at once.
func place_sticker(n: int, at: Vector2) -> void:
	if n < 0 or n >= stickers_found():
		return
	StickerBook.place(_progress[_ensure_active()].stickers(), n, at)
	save_data()


## The sticker book has shown the active child every sticker they have.
func see_stickers() -> void:
	var book: Dictionary = _progress[_ensure_active()].stickers()
	if int(book["seen"]) != stickers_found():
		book["seen"] = stickers_found()
		save_data()


## The game a parent asked for more of on a child's path, or "" (PathPlanner, "focus").
func path_focus(player_id: String) -> String:
	return adventure_view(player_id).focus()


## A parent asks for more of one game on a child's path ("" = every game equally); see
## Adventure.set_focus.
func set_path_focus(player_id: String, game_id: String) -> void:
	var progress: PlayerProgress = progress_of(player_id)
	if progress == null:
		return
	if progress.adventure(AgeGroups.for_player(find_player(player_id))).set_focus(game_id):
		save_data()


## The active child's results for one game, oldest first.
func get_results(game_id: String) -> Array[Dictionary]:
	return results_for(_ensure_active(), game_id)


# --- Profiles (parent area, player picker) -----------------------------------------------------

func players() -> Array[Dictionary]:
	_ensure_active()
	return _players.duplicate()


func active_player() -> Dictionary:
	var id: String = _ensure_active()
	return find_player(id)


## The first child who still needs a parent to set them up (no age yet: a fresh install's default
## child, or one saved before the age was a must), or {} when every child is set up.
func child_needing_setup() -> Dictionary:
	_ensure_active()
	for player: Dictionary in _players:
		if int(player.get("age", 0)) <= 0:
			return player
	return {}


## True when `name` is the name the app made up for a child ("Child 2"), not one a parent chose.
## In any of the app's languages (the name was made in the language of that day).
static func is_default_name(name: String) -> bool:
	var patterns: Array[String] = ["Child %d"]
	for locale: String in TranslationServer.get_loaded_locales():
		var translation: Translation = TranslationServer.get_translation_object(locale)
		if translation != null:
			var message: String = str(translation.get_message("Child %d"))
			if not message.is_empty() and not patterns.has(message):
				patterns.append(message)
	for pattern: String in patterns:
		for n: int in range(1, 21):
			if name == pattern % n:
				return true
	return false


func find_player(player_id: String) -> Dictionary:
	for player: Dictionary in _players:
		if player["playerId"] == player_id:
			return player
	return {}


func set_active_player(player_id: String) -> void:
	if not find_player(player_id).is_empty():
		_active_id = player_id
		player_chosen = true
		save_data()


## Adds a child and returns their id. `age` 0 means "not set"; `age_group` "" means "from the age".
func add_player(display_name: String, age: int, avatar: String, age_group_choice: String = "") -> String:
	var id: String = _new_id()
	_players.append({
		"playerId": id,
		"displayName": display_name.strip_edges() if not display_name.strip_edges().is_empty() else Loc.t("Child %d") % (_players.size() + 1),
		"age": _clamp_age(age),
		"ageGroup": _clean_group(age_group_choice),
		"avatar": avatar if AVATARS.has(avatar) else free_avatar(),
		"createdAt": Time.get_datetime_string_from_system(true),
		"cameraEnabled": false,
	})
	_progress[id] = PlayerProgress.empty()
	if _active_id.is_empty():
		_active_id = id
	save_data()
	return id


func update_player(player_id: String, display_name: String, age: int, avatar: String, age_group_choice: String = "") -> void:
	var player: Dictionary = find_player(player_id)
	if player.is_empty():
		return
	if not display_name.strip_edges().is_empty():
		player["displayName"] = display_name.strip_edges()
	player["age"] = _clamp_age(age)
	player["ageGroup"] = _clean_group(age_group_choice)
	if AVATARS.has(avatar):
		player["avatar"] = avatar
	save_data()


## Removes one child and everything stored for them.
func delete_player(player_id: String) -> void:
	for i: int in _players.size():
		if _players[i]["playerId"] == player_id:
			_players.remove_at(i)
			break
	_progress.erase(player_id)
	if _active_id == player_id:
		_active_id = "" if _players.is_empty() else str(_players[0]["playerId"])
	save_data()


## Starts one child over: clears their levels, results, sessions, Adventure path (with a new
## seed), picture stories, ability estimates and "demo seen" markers. The child (name, age, group, picture) stays.
func reset_player(player_id: String) -> void:
	_reset_progress(player_id)
	save_data()


## Starts every child over (see reset_player); the children stay.
func reset_all_players() -> void:
	for player: Dictionary in _players:
		_reset_progress(str(player["playerId"]))
	save_data()


func _reset_progress(player_id: String) -> void:
	if find_player(player_id).is_empty():
		return
	_progress[player_id] = PlayerProgress.empty()


## An avatar no other child uses yet (or the first one if all are taken).
func free_avatar() -> String:
	for avatar: String in AVATARS:
		var taken: bool = false
		for player: Dictionary in _players:
			taken = taken or player["avatar"] == avatar
		if not taken:
			return avatar
	return AVATARS[0]


func results_for(player_id: String, game_id: String = "") -> Array[Dictionary]:
	var progress: PlayerProgress = progress_of(player_id)
	if progress == null:
		return []
	return progress.results(game_id)


## Everything the parent's Progress panel shows for a child (see ChildReport).
func child_report(player_id: String, now_unix: int, tz_bias: int) -> ChildReport:
	var levels: Dictionary = {}
	for game: Dictionary in GameCatalog.GAMES:
		var game_id: String = str(game["id"])
		levels[game_id] = level_for(player_id, game_id)
	return ChildReport.build(GameResult.list_from(results_for(player_id)), levels,
		adventure_view(player_id).current(), path_focus(player_id),
		AgeGroups.for_player(find_player(player_id)), now_unix, tz_bias)


func level_for(player_id: String, game_id: String) -> int:
	var progress: PlayerProgress = progress_of(player_id)
	return 0 if progress == null else progress.level(game_id)


## A child's PlayerProgress, or null for an unknown id (never made here). A seam for tests and the
## parent area; games and screens use the calls above.
func progress_of(player_id: String) -> PlayerProgress:
	return _progress.get(player_id)


## A copy of a child's saved data ({} for an unknown id); put it back with restore.
func snapshot(player_id: String) -> Dictionary:
	var progress: PlayerProgress = progress_of(player_id)
	if progress == null:
		return {}
	return progress.to_dict().duplicate(true)


## Replaces a child's progress with saved data (cleaned as when loading), and saves. Nothing for an unknown child.
## It puts a new PlayerProgress in place, so references taken earlier with progress_of() no longer follow the child.
func restore(player_id: String, saved: Dictionary) -> void:
	if find_player(player_id).is_empty():
		return
	_progress[player_id] = PlayerProgress.from_dict(saved.duplicate(true))
	save_data()


## Removes all stored data for every child (required parent feature).
func delete_all_data() -> void:
	_players.clear()
	_progress.clear()
	_active_id = ""
	player_chosen = false
	_store.delete_save()


# --- Storage -----------------------------------------------------------------------------------

func save_data() -> void:
	var player_data: Dictionary = {}
	for id: String in _progress:
		player_data[id] = _progress[id].to_dict()
	var data: Dictionary = {
		"version": _SAVE_VERSION,
		"activePlayerId": _active_id,
		"players": _players,
		"playerData": player_data,
	}
	_store.write_save(JSON.stringify(data, "\t"))


func load_data() -> void:
	_players.clear()
	_progress.clear()
	_active_id = ""
	var text: String = _store.read_save()
	if text.is_empty():
		return
	var parsed: Variant = JSON.parse_string(text)
	if not parsed is Dictionary:
		push_warning("Save file is unreadable; starting fresh.")
		return
	var data: Dictionary = parsed
	if int(data.get("version", 1)) < 2:
		_migrate_v1(data)
		save_data()
		return
	for player: Dictionary in _dictionaries_from(data.get("players", [])):
		if player.has("playerId"):
			player["age"] = int(player.get("age", 0))
			player["ageGroup"] = _clean_group(str(player.get("ageGroup", "")))
			_players.append(player)
	var all_data: Variant = data.get("playerData", {})
	if all_data is Dictionary:
		var by_player: Dictionary = all_data
		for key: Variant in by_player:
			if by_player[key] is Dictionary:
				_progress[str(key)] = PlayerProgress.from_dict(by_player[key])
	_active_id = str(data.get("activePlayerId", ""))


## Version 1 had one anonymous player: move everything into a first profile, "Child 1".
func _migrate_v1(data: Dictionary) -> void:
	var has_any: bool = not (data.get("results", []) as Array).is_empty() \
		or not (data.get("levels", {}) as Dictionary).is_empty() \
		or not (data.get("flags", {}) as Dictionary).is_empty()
	if not has_any:
		return
	var id: String = add_player(Loc.t("Child %d") % 1, 0, AVATARS[0])
	_progress[id] = PlayerProgress.from_dict(data)
	for result: Dictionary in _progress[id].results():
		result["playerId"] = id


# --- Helpers -----------------------------------------------------------------------------------

## The active child's id; creates a default child the first time anything needs one.
func _ensure_active() -> String:
	if _players.is_empty():
		add_player("", 0, AVATARS[0])
	if find_player(_active_id).is_empty():
		_active_id = str(_players[0]["playerId"])
	if not _progress.has(_active_id):
		_progress[_active_id] = PlayerProgress.empty()
	return _active_id


static func _clean_group(group: String) -> String:
	return group if AgeGroups.GROUPS.has(group) else ""


static func _clamp_age(age: int) -> int:
	return 0 if age <= 0 else clampi(age, MIN_AGE, MAX_AGE)


static func _new_id() -> String:
	var bytes: PackedByteArray = Crypto.new().generate_random_bytes(8)
	return bytes.hex_encode()


static func _dictionaries_from(value: Variant) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if value is Array:
		var items: Array = value
		for item: Variant in items:
			if item is Dictionary:
				out.append(item)
	return out
