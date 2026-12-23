class_name AvatarView
extends Control
## A child's picture: a Twemoji animal face on a soft round background. Drawn, not interactive
## (put it inside a Button to make it tappable).

const _BACK: Color = Color(1, 1, 1, 0.92)
const _RING: Color = AppTheme.GOLD
## Painted art for Twemoji codes (docs/art/art-asset-list.md group C).
const _ART: Dictionary[String, String] = {
	# Avatars (GameState.AVATARS).
	"1f436": "res://assets/art/avatars/C-11_puppy.png",
	"1f431": "res://assets/art/avatars/C-12_kitten.png",
	"1f430": "res://assets/art/avatars/C-13_bunny.png",
	"1f43b": "res://assets/art/avatars/C-14_bear_cub.png",
	"1f981": "res://assets/art/avatars/C-15_lion_cub.png",
	"1f418": "res://assets/art/avatars/C-16_elephant.png",
	"1f437": "res://assets/art/avatars/C-17_piglet.png",
	"1f42e": "res://assets/art/avatars/C-18_calf.png",
	"1f433": "res://assets/art/avatars/C-19_whale.png",
	"1f989": "res://assets/art/avatars/C-20_owl.png",
	"1f98b": "res://assets/art/avatars/C-21_butterfly.png",
	"1f419": "res://assets/art/avatars/C-22_octopus.png",
	# Game pictures (GameCatalog "icon") and the home screen buttons.
	"1f680": "res://assets/art/menu/C-03_space_focus_rocket.png",
	"1f6a6": "res://assets/art/menu/C-04_stop_go_light.png",
	"1f992": "res://assets/art/menu/C-05_sorting_giraffe.png",
	"1f3b6": "res://assets/art/menu/C-06_memory_notes.png",
	"1f5fa": "res://assets/art/menu/C-01_adventure_map.png",
	"1f3ae": "res://assets/art/menu/C-02_free_play_blocks.png",
	# Game pictures keyed by their asset id (GameCatalog "icon"), so they never replace a pool picture.
	"C-08": "res://assets/art/menu/C-08_patterns_train.png",
	"C-09": "res://assets/art/menu/C-09_planning_compass.png",
	"C-41": "res://assets/art/menu/C-41_odd_one_out.png",
	"C-42": "res://assets/art/menu/C-42_spot_difference.png",
	"C-45": "res://assets/art/menu/C-45_sound_stop.png",
	"C-46": "res://assets/art/menu/C-46_hold_let_go.png",
	"C-47": "res://assets/art/menu/C-47_switch_sort.png",
	"C-49": "res://assets/art/menu/C-49_picture_pairs.png",
	"C-50": "res://assets/art/menu/C-50_whats_missing.png",
	"C-51": "res://assets/art/menu/C-51_backwards_memory.png",
	"C-52": "res://assets/art/menu/C-52_growing_pattern.png",
	"C-53": "res://assets/art/menu/C-53_mirror_picture.png",
	"C-54": "res://assets/art/menu/C-54_maze_mouse.png",
	"C-55": "res://assets/art/menu/C-55_tower_stack.png",
}

var avatar: String = ""
## Draws a gold ring around the picture (e.g. the selected child).
var selected: bool = false:
	set(value):
		selected = value
		queue_redraw()

## "This one is picked" in a grid of pictures: a thick gold ring and a green tick in the corner.
var ticked: bool = false:
	set(value):
		ticked = value
		queue_redraw()

var _texture: Texture2D


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func setup(avatar_code: String, picture_size: float) -> void:
	avatar = avatar_code
	_texture = texture_for(avatar_code)
	# Callers place the picture by `position`, often before it is in the tree; in a right-to-left
	# layout that would be mirrored against a parent that has no width yet.
	layout_direction = Control.LAYOUT_DIRECTION_LTR
	custom_minimum_size = Vector2(picture_size, picture_size)
	size = custom_minimum_size
	queue_redraw()


static var _twemoji: Dictionary[String, Texture2D] = {}


## The picture for a Twemoji code: the painted art where there is some (avatars, game and menu
## pictures), else the Twemoji SVG. Saved profiles keep their Twemoji codes.
static func texture_for(avatar_code: String) -> Texture2D:
	if _ART.has(avatar_code):
		var art: Texture2D = Art.texture(_ART[avatar_code])
		if art != null:
			return art
	# Kept once loaded: a picture loaded while drawing would otherwise be freed before the frame
	# is shown (and draw as a white square).
	if _twemoji.has(avatar_code):
		return _twemoji[avatar_code]
	var path: String = "res://assets/twemoji/%s.svg" % avatar_code
	if avatar_code.is_empty() or not ResourceLoader.exists(path):
		return null
	var tex: Texture2D = load(path) as Texture2D
	_twemoji[avatar_code] = tex
	return tex


## Where a code's painted art is, or "" when it has none.
static func art_path(avatar_code: String) -> String:
	return _ART.get(avatar_code, "")


## True when the code is shown with painted art (a head that fills its picture, unlike Twemoji).
static func has_art(avatar_code: String) -> bool:
	return _ART.has(avatar_code) and Art.texture(_ART[avatar_code]) != null


func _draw() -> void:
	var center: Vector2 = size / 2.0
	var radius: float = minf(size.x, size.y) * 0.5
	var inside: float = 0.84 if ticked else (0.9 if selected else 1.0)
	if selected or ticked:
		draw_circle(center, radius, _RING, true, -1.0, true)
	draw_circle(center, radius * inside, _BACK, true, -1.0, true)
	_draw_picture(center, radius * inside)
	if ticked:
		_draw_tick(center + Vector2(0.66, 0.66) * radius, radius * 0.34)


## The picture on its round background of `radius`.
func _draw_picture(center: Vector2, radius: float) -> void:
	if _texture == null:
		return
	if has_art(avatar):
		Art.draw_fit(self, _texture, center, radius * 1.8)
	else:
		var inner: float = radius * 1.25
		draw_texture_rect(_texture, Rect2(center - Vector2(inner, inner) / 2.0, Vector2(inner, inner)), false)


func _draw_tick(center: Vector2, radius: float) -> void:
	draw_circle(center, radius, Color.WHITE, true, -1.0, true)
	draw_circle(center, radius * 0.84, AppTheme.CORRECT.darkened(0.3), true, -1.0, true)
	draw_polyline(PackedVector2Array([center + Vector2(-0.4, 0.02) * radius, center + Vector2(-0.1, 0.34) * radius,
		center + Vector2(0.42, -0.3) * radius]), Color.WHITE, radius * 0.2, true)
