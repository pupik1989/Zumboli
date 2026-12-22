class_name PathMap
extends Control
## Adventure: the child's path of games. Their picture stands on the current stop; Go! (or tapping
## the stop) plays its game. Finishing the game (whatever happened in it) moves them on: a treasure
## opens on every 5th stop and gives a sticker, which flies into the sticker book (the round button at
## the top, there once the child has a sticker), then their picture walks along the trail to the next stop. The child
## taps Go! again for the next game, so there is always a natural pause and never a countdown.
## A game left part-way (Home, Back) keeps the child on the same stop. Skip (next to Go!) passes the
## stop without playing it: the child walks on just the same (a parent setting, on by default).
## Beside the child's picture, the buddy of the stop's game (Googi or a friend, HintGuide.BUDDIES)
## pops up and bobs, inviting them to play; it hides while the child walks on.

const _MENU_SCENE: String = "res://scenes/main_menu.tscn"
const _SCENE: String = "res://scenes/path/path_map.tscn"
const _BOOK_SCENE: String = "res://scenes/path/sticker_book.tscn"
## Pause after a game finishes, so its last feedback can play out.
const _AFTER_GAME_PAUSE: float = 1.2
const _WALK_SECONDS: float = 1.8
const _AVATAR_SIZE: float = 124.0
const _BUDDY_SIZE: float = 140.0
## A new sticker: how big it shows, how long it stays, and its flight into the book.
const _STICKER_SIZE: float = 340.0
const _STICKER_STAY: float = 1.7
const _STICKER_FLIGHT: float = 0.6
const _GOLD: Color = Color(0.98, 0.74, 0.18)
## Go! is warm like the painted map's roofs and paths (every game, so it never clashes).
const _GO_COLOR: Color = Color(0.93, 0.55, 0.22)
## Skip is quiet next to Go!, so playing stays the obvious choice: a cream pill with ink words.
const SKIP_COLOR: Color = AppTheme.CREAM

@export var scroll: ScrollContainer
@export var path_view: PathView
@export var map_layer: Control
@export var top_bar: HBoxContainer
@export var go_holder: CenterContainer
@export var game_holder: Control
@export var sound_enabled: bool = true

var _avatar: AvatarView
## The current stop's buddy (null while walking).
var _buddy: TextureRect
var _game: MiniGame = null
var _busy: bool = false
## Opens the sticker book (null until the child has a sticker).
var _book_button: Button = null
var _tones: ToneBank = ToneBank.new()
var _fx_player: AudioStreamPlayer


func _ready() -> void:
	GameState.return_scene = _SCENE
	_fx_player = AudioStreamPlayer.new()
	add_child(_fx_player)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	path_view.setup(GameState.adventure_view())
	path_view.current_stop_pressed.connect(_start_game)
	_avatar = AvatarView.new()
	_avatar.setup(str(GameState.active_player().get("avatar", "")), _AVATAR_SIZE)
	_avatar.selected = true
	_add_shadow(_avatar)
	path_view.add_child(_avatar)
	var home: Button = BigButton.home()
	BigButton.dress_flat_round(home, "home", AppTheme.INK)
	home.pressed.connect(_go_home)
	top_bar.add_child(home)
	_show_book_button()
	_build_go_button()
	await _layout_settled()
	_place_avatar(path_view.layout().trail_point(_step(), 0.0))
	_scroll_to(_avatar.position.y)
	_show_buddy()


## The game currently being played, or null while the map is showing.
func current_game() -> MiniGame:
	return _game


func _step() -> int:
	return path_view.current_step()


func _game_id() -> String:
	return GameState.adventure_view().game_at(_step())


## The sticker book's button, at the other end of the bar from Home. It breathes while the book has a
## sticker the child hasn't seen there yet.
func _show_book_button() -> void:
	if _book_button != null or GameState.stickers_found() == 0:
		return
	var space: Control = Control.new()
	space.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	space.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_bar.add_child(space)
	_book_button = Button.new()
	_book_button.name = "StickerBook"
	_book_button.text = Loc.t("My stickers")
	BigButton.dress_flat_round(_book_button, "book", AppTheme.INK, 112.0)
	_book_button.pressed.connect(func() -> void: Juice.change_scene(self, _BOOK_SCENE))
	top_bar.add_child(_book_button)
	if int(GameState.sticker_book()["seen"]) < GameState.stickers_found():
		Juice.breathe(_book_button, 0.8)


## The treasure's sticker pops up big, then flies into the book.
func _give_sticker(n: int) -> void:
	_show_book_button()
	var sticker: StickerView = StickerView.new(n, minf(_STICKER_SIZE, minf(size.x, size.y) * 0.6))
	add_child(sticker)
	sticker.move_middle_to(size * Vector2(0.5, 0.42))
	sticker.land()
	Speech.say(Loc.t("A new sticker!"))
	await get_tree().create_timer(_STICKER_STAY).timeout
	if not is_inside_tree():
		return
	var book: Vector2 = _book_button.get_global_rect().get_center() - get_global_rect().position
	var flight: Tween = sticker.create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	flight.tween_property(sticker, "position", book - sticker.size / 2.0, _STICKER_FLIGHT)
	flight.tween_property(sticker, "scale", Vector2.ONE * 0.2, _STICKER_FLIGHT)
	await flight.finished
	if not is_inside_tree():
		return
	sticker.queue_free()
	Juice.stop_breathe(_book_button)
	Juice.hop(_book_button)
	_play_fx(_tones.pop())
	await get_tree().create_timer(0.4).timeout
	if is_inside_tree():
		Juice.breathe(_book_button)


# --- Map -----------------------------------------------------------------------------------------

func _build_go_button() -> void:
	for child: Node in go_holder.get_children():
		go_holder.remove_child(child)
		child.queue_free()
	var game: Dictionary = GameCatalog.find(_game_id())
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	go_holder.add_child(row)
	var go: Button = BigButton.make(Loc.t("Go!"), _GO_COLOR, str(game["icon"]), Vector2(440, 170), 72, false)
	go.pressed.connect(_start_game)
	row.add_child(go)
	if not GameState.path_skip_on():
		return
	var skip: Button = BigButton.make(Loc.t("Skip"), SKIP_COLOR, "", Vector2(170, 120), 40)
	skip.name = "Skip"
	for state: String in ["font_color", "font_pressed_color", "font_hover_color"]:
		skip.add_theme_color_override(state, AppTheme.INK)
	skip.add_theme_constant_override("outline_size", 0)
	skip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	skip.pressed.connect(_skip_stop)
	row.add_child(skip)
	go.pivot_offset = go.custom_minimum_size / 2.0
	go.scale = Vector2(0.6, 0.6)
	create_tween().tween_property(go, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	Juice.breathe(go, 0.45)


## A soft shadow under the child's picture, so it looks like it stands on the stop's pad.
static func _add_shadow(picture: Control) -> void:
	var shadow: Panel = Panel.new()
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = Color(0.1, 0.15, 0.05, 0.35)
	box.set_corner_radius_all(int(_AVATAR_SIZE))
	shadow.add_theme_stylebox_override("panel", box)
	shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shadow.show_behind_parent = true
	# Anchored to the picture's bottom middle (placing by position would be mirrored in a
	# right-to-left layout while the picture has no size yet).
	shadow.anchor_left = 0.5
	shadow.anchor_right = 0.5
	shadow.anchor_top = 1.0
	shadow.anchor_bottom = 1.0
	shadow.offset_left = -_AVATAR_SIZE * 0.42
	shadow.offset_right = _AVATAR_SIZE * 0.42
	shadow.offset_top = -_AVATAR_SIZE * 0.16
	shadow.offset_bottom = _AVATAR_SIZE * 0.12
	picture.add_child(shadow)


## The picture stands on the stop's pad: its bottom (and shadow) a little below the pad's middle.
func _place_avatar(stop_center: Vector2) -> void:
	_avatar.position = stop_center - Vector2(_AVATAR_SIZE * 0.5, _AVATAR_SIZE * 0.85)


## The buddy of the current stop's game pops up beside the child's picture, on the side away from
## the nearer edge, feet level with the picture's, and bobs gently. Taps go through to the stop.
func _show_buddy() -> void:
	_hide_buddy()
	var buddy: TextureRect = HintGuide.cheering_buddy(_game_id(), _BUDDY_SIZE)
	if buddy == null:
		return
	_buddy = buddy
	buddy.name = "Buddy"
	buddy.layout_direction = Control.LAYOUT_DIRECTION_LTR
	buddy.size = Vector2(_BUDDY_SIZE, _BUDDY_SIZE)
	path_view.add_child(buddy)
	var stop: Vector2 = path_view.layout().trail_point(_step(), 0.0)
	var right: bool = stop.x < path_view.size.x * 0.5
	var x: float = stop.x + (_AVATAR_SIZE * 0.45 if right else -_AVATAR_SIZE * 0.45 - _BUDDY_SIZE)
	# The picture's feet sit a little above its bottom edge; line them up with the child's picture.
	var y: float = stop.y + _AVATAR_SIZE * 0.15 - _BUDDY_SIZE * 0.9
	buddy.position = Vector2(x, y)
	Juice.pop_in(buddy)
	var bob: Tween = buddy.create_tween().set_loops()
	bob.tween_property(buddy, "position:y", y - 8.0, 0.9).set_trans(Tween.TRANS_SINE)
	bob.tween_property(buddy, "position:y", y, 0.9).set_trans(Tween.TRANS_SINE)


func _hide_buddy() -> void:
	if _buddy != null and is_instance_valid(_buddy):
		_buddy.queue_free()
	_buddy = null


## The current stop's buddy (for tests), or null.
func buddy() -> TextureRect:
	return _buddy if _buddy != null and is_instance_valid(_buddy) else null


## Keeps a point a little above the middle of the screen (the Go! button covers the bottom).
func _scroll_to(y: float) -> void:
	scroll.scroll_vertical = int(y - scroll.size.y * 0.45)


## Gives the scroll the path's new height at once, so a scroll to the new top part isn't cut short.
func _sync_scroll_range() -> void:
	# The ScrollContainer keeps its old measure of the path otherwise, and pulls the view back.
	scroll.update_minimum_size()
	var bar: VScrollBar = scroll.get_v_scroll_bar()
	bar.max_value = maxf(bar.max_value, path_view.get_combined_minimum_size().y)


## Waits until the ScrollContainer has laid out the (possibly taller) path.
func _layout_settled() -> void:
	await get_tree().process_frame
	await get_tree().process_frame


# --- Games ---------------------------------------------------------------------------------------

func _start_game() -> void:
	if _busy or _game != null:
		return
	_busy = true
	var ticket: PathTicket = GameState.start_current_stop()
	var scene: PackedScene = load(str(GameCatalog.find(ticket.game_id)["scene"]))
	_game = scene.instantiate() as MiniGame
	_game.in_playlist = true
	_game.path_ticket = ticket
	_game.finished.connect(_on_game_finished, CONNECT_ONE_SHOT)
	map_layer.hide()
	game_holder.add_child(_game)


func _on_game_finished(_result: GameResult) -> void:
	await get_tree().create_timer(_AFTER_GAME_PAUSE).timeout
	if not is_inside_tree():
		return
	if _game != null:
		_game.queue_free()
		_game = null
	await _move_on(_step())


## Skip: the child passes the stop they stand on without playing its game, and walks on.
func _skip_stop() -> void:
	if _busy or _game != null or not GameState.path_skip_on():
		return
	_busy = true
	var from: int = _step()
	GameState.skip_current_stop()
	await _move_on(from)


## After stop `from` (played or skipped): the map shows the move, a treasure opens on its stop,
## and the child's picture walks to the next stop, where Go! waits again.
func _move_on(from: int) -> void:
	var path: Adventure = GameState.adventure_view()
	var now: int = path.current()
	if now <= from:
		# Not moved on (should not happen for a finished game): just show the map again.
		map_layer.show()
		_busy = false
		return
	var old_height: float = path_view.get_combined_minimum_size().y
	var old_scroll: int = scroll.scroll_vertical
	path_view.setup(path)
	# The path grows at the top, so everything on it moves down by the growth: scroll down as much in
	# this same frame (before it is drawn) so the map stays still, or it jumps and snaps back. The
	# walk then glides the view to the picture.
	var steady: int = old_scroll + int(path_view.get_combined_minimum_size().y - old_height)
	_place_avatar(path_view.layout().trail_point(from, 0.0))
	_sync_scroll_range()
	scroll.scroll_vertical = steady
	await _layout_settled()
	scroll.scroll_vertical = steady
	for child: Node in go_holder.get_children():
		child.queue_free()
	_hide_buddy()
	map_layer.show()
	if Adventure.is_treasure(from):
		Confetti.burst(self, [_GOLD, Color(1.0, 0.6, 0.3), Color(0.4, 0.7, 1.0), Color(0.45, 0.85, 0.5)])
		_play_fx(_tones.sparkle())
		await _give_sticker(Adventure.treasures_found(from + 1) - 1)
	else:
		await get_tree().create_timer(0.4).timeout
	if not is_inside_tree():
		return
	await _walk(from)
	if not is_inside_tree():
		return
	_play_fx(_tones.unlock())
	_build_go_button()
	_show_buddy()
	_busy = false


## The picture walks (with little hops) along the trail from stop `from` to the next one.
## The view glides from where it is to following the picture (no jump on the first step).
func _walk(from: int) -> void:
	var tween: Tween = create_tween()
	tween.tween_method(_walk_step.bind(from, scroll.scroll_vertical), 0.0, 1.0, _WALK_SECONDS) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tween.finished


func _walk_step(weight: float, from: int, scroll_from: int) -> void:
	var hop: float = absf(sin(weight * PI * 5.0)) * 22.0
	_place_avatar(path_view.layout().trail_point(from, weight) - Vector2(0, hop))
	var follow: float = path_view.layout().trail_point(from, weight).y - scroll.size.y * 0.45
	scroll.scroll_vertical = int(lerpf(float(scroll_from), follow, weight))


func _play_fx(stream: AudioStreamWAV) -> void:
	if sound_enabled:
		_fx_player.stream = stream
		_fx_player.play()


## Android Back: to the home screen (a game being played saves what was played; the child stays
## on the same stop). Games in a path leave Back to this screen.
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_go_home.call_deferred()


func _go_home() -> void:
	Juice.change_scene(self, _MENU_SCENE, false)
