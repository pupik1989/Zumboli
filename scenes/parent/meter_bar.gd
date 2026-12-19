class_name MeterBar
extends Control
## A rounded horizontal bar filled to `fraction` (0..1) in one colour, for the parent area. Fills from
## the right in Hebrew. Drawn in code.

var fraction: float = 0.0:
	set(value):
		fraction = clampf(value, 0.0, 1.0)
		queue_redraw()
var color: Color = AppTheme.color("heading"):
	set(value):
		color = value
		queue_redraw()


func _init() -> void:
	custom_minimum_size = Vector2(0, 22)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var track: StyleBoxFlat = StyleBoxFlat.new()
	track.bg_color = Color(1, 1, 1, 0.1)
	track.set_corner_radius_all(int(size.y / 2.0))
	draw_style_box(track, Rect2(Vector2.ZERO, size))
	if fraction <= 0.0:
		return
	var width: float = maxf(size.x * fraction, size.y)
	var fill: StyleBoxFlat = track.duplicate()
	fill.bg_color = color
	var x: float = size.x - width if Loc.is_rtl() else 0.0
	draw_style_box(fill, Rect2(Vector2(x, 0), Vector2(width, size.y)))
