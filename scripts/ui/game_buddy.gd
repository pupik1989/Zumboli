class_name GameBuddy
extends Control
## The game's monster (the buddy of its skill area, HintGuide.BUDDIES) under the progress bars: the same
## place in every game, with room of its own, so it never covers what the child plays with. It breathes and
## blinks while the child thinks, hops when they are right and wonders, smiling, after a wrong try
## (MonsterClips; without them its still picture). Taps go through it.
## GameScreen puts it between the top bar and the field; MiniGame._has_buddy() says which games have it.

## Its size as a share of the screen's height (less on a wide screen, which is short), up to _MAX_SIDE;
## it would never be smaller than _MIN_SIDE.
const _SHARE: float = 0.25
const _SHARE_WIDE: float = 0.15
const _MIN_SIDE: float = 86.0
const _MAX_SIDE: float = 320.0
## How far its head reaches up beside the top bar's round buttons, to just under the progress bars.
const _REACH_UP: float = 48.0
const _HOP: float = 0.12

## The hint guide of the game, once it has one.
var guide: HintGuide = null

var _picture: TextureRect
## Its animations, or null.
var _clips: MonsterClips


func _init(game_id: String) -> void:
	name = "GameBuddy"
	layout_direction = Control.LAYOUT_DIRECTION_LTR
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_picture = TextureRect.new()
	_picture.name = HintGuide.buddy_of(game_id).capitalize()
	_clips = MonsterClips.of(HintGuide.buddy_of(game_id))
	_picture.texture = _clips.picture if _clips != null else HintGuide.buddy_texture(game_id)
	_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_picture)
	fit(Vector2(720.0, 1280.0))


## Takes its size from the screen's; on a very short one it leaves the room to the game.
func fit(screen: Vector2) -> void:
	var wanted: float = screen.y * (_SHARE_WIDE if screen.x > screen.y else _SHARE)
	visible = wanted >= _MIN_SIDE
	var side: float = minf(wanted, _MAX_SIDE)
	custom_minimum_size = Vector2(0.0, side - _REACH_UP)
	Juice.stop_bounce(_picture)
	_picture.anchor_left = 0.5
	_picture.anchor_right = 0.5
	_picture.offset_left = -side / 2.0
	_picture.offset_right = side / 2.0
	_picture.offset_top = -_REACH_UP
	_picture.offset_bottom = side - _REACH_UP


## How big its picture is.
func side() -> float:
	return _picture.offset_right - _picture.offset_left


## The monster's own rectangle on screen.
func picture_rect() -> Rect2:
	return _picture.get_global_rect()


func texture() -> Texture2D:
	return _picture.texture


## The animation it plays (MonsterClips), or "" when it is a still picture.
func playing() -> String:
	return _clips.playing if _clips != null else ""


func is_out() -> bool:
	return is_visible_in_tree() and _picture.visible


## The child was right: a happy hop.
func cheer() -> void:
	if _clips != null:
		_clips.play(MonsterClips.HAPPY)
	elif is_out():
		Juice.bounce(_picture, _picture.size.y * _HOP)


## A wrong try: it wonders along, never sad.
func wonder() -> void:
	if _clips != null:
		_clips.play(MonsterClips.PUZZLED)


## Away while "You did it!" shows its own monster.
func set_away(away: bool) -> void:
	_picture.visible = not away


## There is only one of it: while it gives a hint beside the answer, it isn't up here.
func _process(delta: float) -> void:
	if _clips != null and is_out():
		_clips.step(delta)
	_picture.self_modulate.a = 0.0 if guide != null and guide.is_showing() else 1.0
