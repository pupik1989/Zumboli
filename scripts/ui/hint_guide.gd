class_name HintGuide
extends Control
## The game's own monster giving a hint (`monster`): in Googi's games Googi points, as described here; a
## friend, who has no pointing picture, comes down just as big as it is under the progress bars and lands
## on top of the right answer (beside it, it would hide a neighbour and seem to mean that one).
## Googi, the blue one-eyed guide monster: when a game gives a hint, Googi hops in beside the
## right answer (a real-physics jump, Bounce: it lands with a squash and bounces lower until it
## settles), points at it with a little nudge, then slides away again. When a hint has no one
## place to point at, Googi peeks up from the bottom corner, thinking, and gives a little bounce (think()). Taps go straight through
## (it never blocks the cards). Add it as the game's last child so it draws on top; it covers the
## whole game and places itself, so callers only pass the target's rectangle on screen.

const _ART_DIR: String = "res://assets/art/guide/googi_"
const _ART: String = _ART_DIR + "pointing.png"
## Googi's friends, one per skill area (GameCatalog family), who stand in that area's games (GameBuddy)
## and cheer on their "You did it!" panel. Googi is the attention buddy and cheers for any area without one.
const BUDDIES: Dictionary[String, String] = {
	"attention": "googi", "memory": "trilli", "stopping": "zori", "sorting": "kisi", "patterns": "nuki",
	"planning": "boni",
}
## Where the fingertip is in the picture (share of its size); the picture points to the right.
const _TIP: Vector2 = Vector2(0.93, 0.41)
## Where a friend's feet are in its picture (share of its height), and how far into the answer they reach.
const FEET_Y: float = 0.97
const _FEET_IN: float = 14.0
## Googi's size on screen, from the target's height.
const _SIZE_PER_TARGET: float = 1.3
const _MIN_SIZE: float = 160.0
const _MAX_SIZE: float = 280.0
## How far into the target the fingertip reaches (it touches, it doesn't stop short).
const _OVERLAP: float = 10.0
const _SLIDE: float = 140.0
const _STAY_SECONDS: float = 2.6
## The sideways part of the hop in takes the first jump's arc (Bounce rises then falls).
const _HOP_ACROSS_SECONDS: float = Bounce.RISE_SECONDS * 2.0
## How high Googi jumps, from its size: on the way in, and the thinking bounce.
const _HOP_HEIGHT: float = 0.22
const _THINK_HOP_HEIGHT: float = 0.12

## Who gives the hints. Set it before adding the guide to the game.
var monster: String = "googi"
## How big a friend is under the progress bars. Beside an answer it is at most point_at()'s `min_size`:
## as big as up there, it would cover the answers next to it.
var friend_side: float = _MIN_SIZE

var _picture: TextureRect
## A friend's animations; null for Googi, who has its pointing picture.
var _clips: MonsterClips = null
var _tween: Tween
## Where Googi goes when it leaves (off to the side it came from, or down for think()).
var _away: Vector2 = Vector2.ZERO
## The hop under way (null when standing): where it lands, where it jumped from, how high, and
## what to do once settled.
var _hop: Bounce = null
var _hop_rest: Vector2 = Vector2.ZERO
var _hop_from_x: float = 0.0
var _hop_peak: float = 0.0
var _hop_time: float = 0.0
var _hop_then: Callable = Callable()


## The cheering buddy of a game's skill area (see BUDDIES), `side` pixels square. Named "Googi"
## like Googi's own picture, so the summary panel finds it whichever buddy it is.
static func cheering_buddy(game_id: String, side: float) -> TextureRect:
	return _still(buddy_texture(game_id), side)


## The buddy of a game's skill area (see BUDDIES), e.g. "kisi".
static func buddy_of(game_id: String) -> String:
	return BUDDIES.get(GameCatalog.family_of(game_id), "googi")


## That buddy's picture (Googi's without it).
static func buddy_texture(game_id: String) -> Texture2D:
	var tex: Texture2D = Art.texture("res://assets/art/guide/%s_cheering.png" % buddy_of(game_id))
	return tex if tex != null else Art.texture(_ART_DIR + "cheering.png")


static func _still(tex: Texture2D, side: float) -> TextureRect:
	if tex == null:
		return null
	var rect: TextureRect = TextureRect.new()
	rect.name = "Googi"
	rect.texture = tex
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rect.custom_minimum_size = Vector2(side, side)
	rect.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rect


func _ready() -> void:
	layout_direction = Control.LAYOUT_DIRECTION_LTR
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	z_index = 9
	_picture = TextureRect.new()
	if monster != "googi":
		_clips = MonsterClips.of(monster)
	_picture.texture = _pointing()
	_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_picture.hide()
	add_child(_picture)
	_picture.resized.connect(func() -> void: _picture.pivot_offset = _picture.size / 2.0)
	set_process(false)


func _pointing() -> Texture2D:
	return _clips.picture if _clips != null else Art.texture(_ART)


## Jumps onto `rest` (from `from_x` sideways, over the first arc), up `peak` pixels; calls `then`
## once it has settled. Feet stay on the ground while it squashes.
func _start_hop(rest: Vector2, from_x: float, peak: float, then: Callable) -> void:
	_hop = Bounce.new()
	_hop.launch()
	_hop_rest = rest
	_hop_from_x = from_x
	_hop_peak = peak
	_hop_time = 0.0
	_hop_then = then
	_picture.pivot_offset = _picture.size / 2.0
	_place_hop()
	set_process(true)


func _process(delta: float) -> void:
	if _clips != null and _picture.visible:
		_clips.step(delta)
	if _hop == null:
		set_process(_clips != null and _picture.visible)
		return
	_hop.step(delta)
	_hop_time += delta
	_place_hop()
	if _hop.is_resting() and _hop_time >= _HOP_ACROSS_SECONDS:
		_stop_hop()
		_picture.position = _hop_rest
		if _hop_then.is_valid():
			_hop_then.call()


func _place_hop() -> void:
	var across: float = clampf(_hop_time / _HOP_ACROSS_SECONDS, 0.0, 1.0)
	var x: float = lerpf(_hop_from_x, _hop_rest.x, 1.0 - (1.0 - across) * (1.0 - across))
	var shape: Vector2 = _hop.scale()
	_picture.scale = shape
	_picture.position = Vector2(x, _hop_rest.y - _hop.height * _hop_peak + _picture.size.y * (1.0 - shape.y) * 0.5)


func _stop_hop() -> void:
	_hop = null
	_picture.scale = Vector2.ONE


## The monster comes in on the side with more room and points at `target` (a global rectangle).
## `min_size` lets a game with small targets in a tight board (the maze) keep Googi smaller.
## `inside`: a friend stands in the target, not on top of it (a square in a grid: on top would be the next square).
func point_at(target: Rect2, min_size: float = _MIN_SIZE, inside: bool = false) -> void:
	if _picture == null or _picture.texture == null:
		return
	var local: Rect2 = Rect2(target.position - get_global_rect().position, target.size)
	var side: float = clampf(local.size.y * _SIZE_PER_TARGET, min_size, _MAX_SIZE)
	# From the left it points right (as drawn); from the right it is mirrored and points left.
	var from_left: bool = local.position.x >= size.x - local.end.x
	_picture.flip_h = not from_left
	var tip_x: float = _TIP.x if from_left else 1.0 - _TIP.x
	_picture.size = Vector2(side, side)
	var tip_at: Vector2 = Vector2(local.position.x + _OVERLAP if from_left else local.end.x - _OVERLAP, local.get_center().y)
	var rest: Vector2 = tip_at - Vector2(tip_x, _TIP.y) * side
	var away: Vector2 = Vector2(-_SLIDE if from_left else _SLIDE, 0.0)
	var nudge: Vector2 = Vector2(12.0 if from_left else -12.0, 0.0)
	if _clips != null:
		side = minf(friend_side, local.size.y if inside else min_size)
		_picture.flip_h = false
		_picture.size = Vector2(side, side)
		var ground: float = local.end.y if inside else local.position.y + _FEET_IN
		rest = Vector2(local.get_center().x - side / 2.0, ground - side * FEET_Y)
		nudge = Vector2(0.0, -12.0)
		_clips.play(MonsterClips.WAITING)

	if _tween != null and _tween.is_valid():
		_tween.kill()
	_stop_hop()
	_picture.texture = _pointing()
	_away = away
	_picture.position = rest + away
	_picture.modulate.a = 0.0
	_picture.show()
	_tween = create_tween()
	_tween.tween_property(_picture, "modulate:a", 1.0, 0.2)
	# Hops in, then (once settled) points with a little nudge, stays, and goes.
	_start_hop(rest, rest.x + away.x, side * _HOP_HEIGHT, func() -> void:
		_tween = create_tween()
		for i: int in 2:
			_tween.tween_property(_picture, "position", rest + nudge, 0.18).set_trans(Tween.TRANS_SINE)
			_tween.tween_property(_picture, "position", rest, 0.18).set_trans(Tween.TRANS_SINE)
		_tween.tween_interval(_STAY_SECONDS)
		_tween.tween_callback(func() -> void: leave.call_deferred()))


## Googi peeks up from the bottom-left corner, thinking, for a moment (a hint with no one place to
## point at, such as a clue said again). Only Googi has a thinking picture.
func think() -> void:
	var tex: Texture2D = Art.texture(_ART_DIR + "thinking.png")
	if _picture == null or tex == null:
		return
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_stop_hop()
	var side: float = clampf(size.x * 0.3, _MIN_SIZE, _MAX_SIZE)
	_picture.texture = tex
	_picture.flip_h = false
	_picture.size = Vector2(side, side)
	# The picture leaves room under the feet: let that part hang below the screen.
	var rest: Vector2 = Vector2(-side * 0.12, size.y - side * 0.88)
	_away = Vector2(0.0, side)
	_picture.position = rest + _away
	_picture.modulate.a = 1.0
	_picture.show()
	_tween = create_tween()
	_tween.tween_property(_picture, "position", rest, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	# Up in its corner, a little bounce; then it stays a moment and goes.
	_tween.tween_callback(func() -> void:
		_start_hop(rest, rest.x, side * _THINK_HOP_HEIGHT, func() -> void:
			_tween = create_tween()
			_tween.tween_interval(_STAY_SECONDS)
			_tween.tween_callback(func() -> void: leave.call_deferred())))


## Googi slides back out (also when the child finds the answer before it has gone).
func leave() -> void:
	if _picture == null or not _picture.visible:
		return
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_stop_hop()
	_tween = create_tween()
	_tween.tween_property(_picture, "position", _picture.position + _away, 0.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_tween.parallel().tween_property(_picture, "modulate:a", 0.0, 0.3)
	_tween.tween_callback(_picture.hide)


func is_showing() -> bool:
	return _picture != null and _picture.visible
