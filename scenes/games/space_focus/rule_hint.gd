class_name RuleHint
extends Control
## Shows the rules as pictures, for children who can't read yet:
## blue star ✓, red (or purple) star ✗, and on yellow-star levels: yellow star + glowing rocket ✓.

const _TICK: Color = Color(0.35, 0.85, 0.45)
const _CROSS: Color = Color(0.75, 0.75, 0.8)
const _ROCKET: Color = Color(0.92, 0.94, 1.0)

var _distractor_color: Color = SpaceStar.DISTRACTOR_COLOR
var _yellow: bool = false
var _similar: bool = false


func _init() -> void:
	custom_minimum_size = Vector2(0, 100)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func set_rules(similar: bool, yellow: bool) -> void:
	_distractor_color = SpaceStar.SIMILAR_DISTRACTOR_COLOR if similar else SpaceStar.DISTRACTOR_COLOR
	_yellow = yellow
	_similar = similar
	queue_redraw()


func _draw() -> void:
	var cy: float = size.y / 2.0
	var slots: Array[float] = [0.3, 0.7]
	if _yellow:
		slots = [0.18, 0.5, 0.82]
	var blue: Vector2 = Vector2(size.x * slots[0], cy)
	var red: Vector2 = Vector2(size.x * slots[1], cy)
	var star_r: float = 34.0 if _yellow else 40.0
	_draw_star(blue - Vector2(30, 0), star_r, SpaceStar.TARGET_COLOR, SpaceStar.art_id(true, false, false))
	_draw_tick(blue + Vector2(36, 0))
	_draw_star(red - Vector2(30, 0), star_r, _distractor_color, SpaceStar.art_id(false, _similar, false))
	_draw_cross(red + Vector2(36, 0))
	if _yellow:
		var yellow: Vector2 = Vector2(size.x * slots[2], cy)
		_draw_star(yellow - Vector2(52, 0), star_r, SpaceStar.YELLOW_COLOR, SpaceStar.art_id(false, false, true))
		_draw_glowing_rocket(yellow + Vector2(2, 0))
		_draw_tick(yellow + Vector2(50, 0))


func _draw_tick(at: Vector2) -> void:
	if RuleHint.draw_badge(self, at, true, 44.0):
		return
	draw_circle(at, 22.0, Color(_TICK, 0.25))
	draw_polyline(PackedVector2Array([at + Vector2(-11, 0), at + Vector2(-3, 9), at + Vector2(12, -9)]), _TICK, 6.0)


func _draw_cross(at: Vector2) -> void:
	if RuleHint.draw_badge(self, at, false, 44.0):
		return
	draw_circle(at, 22.0, Color(_CROSS, 0.2))
	draw_line(at + Vector2(-9, -9), at + Vector2(9, 9), _CROSS, 6.0)
	draw_line(at + Vector2(9, -9), at + Vector2(-9, 9), _CROSS, 6.0)


## A star picture, or a drawn star without it.
func _draw_star(at: Vector2, radius: float, color: Color, art_id: String) -> void:
	var tex: Texture2D = Art.space_art(art_id)
	if tex != null:
		Art.draw_fit(self, tex, at, radius * 2.4)
	else:
		draw_colored_polygon(SpaceStar.star_points(at, radius, radius * 0.48), color)


## A tiny rocket inside a gold glow: "when the rocket glows".
func _draw_glowing_rocket(at: Vector2) -> void:
	var tex: Texture2D = Art.space_art("E-11_rocket_glowing")
	if tex != null:
		Art.draw_fit(self, tex, at, 64.0)
		return
	draw_circle(at, 22.0, Color(SpaceShip.GLOW_COLOR, 0.35))
	draw_arc(at, 22.0, 0.0, TAU, 32, SpaceShip.GLOW_COLOR, 3.0)
	draw_colored_polygon(PackedVector2Array([
		at + Vector2(0, -15), at + Vector2(7, -4), at + Vector2(7, 12), at + Vector2(-7, 12), at + Vector2(-7, -4)]), _ROCKET)


## The yes / no badges (I-04, I-05), or drawn marks without them.
static func draw_badge(canvas: CanvasItem, at: Vector2, yes: bool, box: float) -> bool:
	var tex: Texture2D = Art.ui_art("I-04_yes" if yes else "I-05_no")
	if tex == null:
		return false
	Art.draw_fit(canvas, tex, at, box)
	return true
