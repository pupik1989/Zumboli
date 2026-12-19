class_name LevelTrack
extends Control
## Where a child is in one game's levels, as a picture for the parent area: a dot per level from the
## lowest to the highest, the age group's comfortable range as a band, the level the child started
## at as a ring and the level now as a gold disc with its number. Right to left in Hebrew.

const _DOT: Color = Color(1, 1, 1, 0.35)
const _TEXT_SIZE: int = 22

var _lowest: int = 1
var _highest: int = 10
var _range_low: int = 1
var _range_high: int = 10
var _start: int = 0
var _now: int = 0


func _init() -> void:
	custom_minimum_size = Vector2(0, 84)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## `start` / `now` of 0 are left out (not played yet).
func setup(lowest: int, highest: int, range_low: int, range_high: int, start: int, now: int) -> void:
	_lowest = lowest
	_highest = maxi(highest, lowest + 1)
	_range_low = range_low
	_range_high = range_high
	_start = start
	_now = now
	queue_redraw()


func _x(level: int) -> float:
	var margin: float = 30.0
	var t: float = float(level - _lowest) / float(_highest - _lowest)
	if Loc.is_rtl():
		t = 1.0 - t
	return margin + t * (size.x - margin * 2.0)


func _draw() -> void:
	var font: Font = get_theme_font("font", "Label")
	var y: float = 36.0
	draw_line(Vector2(_x(_lowest), y), Vector2(_x(_highest), y), Color(1, 1, 1, 0.18), 4.0)
	var band: StyleBoxFlat = StyleBoxFlat.new()
	band.bg_color = Color(AppTheme.color("heading"), 0.28)
	band.set_corner_radius_all(14)
	var a: float = minf(_x(_range_low), _x(_range_high)) - 14.0
	var b: float = maxf(_x(_range_low), _x(_range_high)) + 14.0
	draw_style_box(band, Rect2(a, y - 14.0, b - a, 28.0))
	for level: int in range(_lowest, _highest + 1):
		draw_circle(Vector2(_x(level), y), 5.0, _DOT)
	for level: int in [_lowest, _highest]:
		_text(font, str(level), Vector2(_x(level), size.y - 2.0), Color(1, 1, 1, 0.6))
	if _start > 0 and _start != _now:
		draw_arc(Vector2(_x(_start), y), 12.0, 0.0, TAU, 32, Color(1, 1, 1, 0.8), 3.0, true)
	if _now > 0:
		draw_circle(Vector2(_x(_now), y), 20.0, AppTheme.GOLD)
		_text(font, str(_now), Vector2(_x(_now), y + 8.0), AppTheme.INK)


func _text(font: Font, text: String, bottom_center: Vector2, color: Color) -> void:
	var width: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, _TEXT_SIZE).x
	draw_string(font, Vector2(bottom_center.x - width / 2.0, bottom_center.y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, _TEXT_SIZE, color)
