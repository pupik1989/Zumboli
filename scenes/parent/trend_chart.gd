class_name TrendChart
extends Control
## A small bar chart of recent sessions for the parent area: one bar per session, oldest on the
## left (on the right in Hebrew), height = share of good responses (0–100%). Light gridlines at 50%
## and 100%. Drawn in code; `custom_minimum_size` sets its height (small as a sparkline).

const _GRID: Color = Color(1, 1, 1, 0.15)
const _GAP: float = 6.0

var _values: Array[float] = []


func _init() -> void:
	custom_minimum_size = Vector2(0, 90)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## `values` are 0..1, oldest first.
func set_values(values: Array[float]) -> void:
	_values = values
	queue_redraw()


func _draw() -> void:
	for level: float in [0.5, 1.0]:
		var y: float = size.y * (1.0 - level)
		draw_line(Vector2(0, y), Vector2(size.x, y), _GRID, 1.0)
	draw_line(Vector2(0, size.y), Vector2(size.x, size.y), Color(_GRID, 0.4), 2.0)
	if _values.is_empty():
		return
	var slots: int = maxi(_values.size(), 6)
	var width: float = (size.x - _GAP * float(slots - 1)) / float(slots)
	for i: int in _values.size():
		var value: float = clampf(_values[i], 0.0, 1.0)
		var height: float = maxf(3.0, size.y * value)
		var x: float = float(i) * (width + _GAP)
		if Loc.is_rtl():
			x = size.x - x - width
		var color: Color = AppTheme.GOLD if i == _values.size() - 1 else AppTheme.color("heading")
		draw_rect(Rect2(Vector2(x, size.y - height), Vector2(width, height)), color)
