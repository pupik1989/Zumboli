class_name DayChart
extends Control
## The last 7 days as bars for the parent area: one bar per day (minutes played), the minutes above
## each bar and the day's short name below, today in gold. Right to left in Hebrew. Drawn in code.

const _EMPTY: Color = Color(1, 1, 1, 0.12)
const _TEXT_SIZE: int = 22

var _values: Array[float] = []
var _labels: Array[String] = []


func _init() -> void:
	custom_minimum_size = Vector2(0, 190)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## `values`: minutes per day, oldest first (today last); `labels`: the days' short names.
func set_days(values: Array[float], labels: Array[String]) -> void:
	_values = values
	_labels = labels
	queue_redraw()


func _draw() -> void:
	if _values.is_empty():
		return
	var font: Font = get_theme_font("font", "Label")
	var top: float = _TEXT_SIZE + 10.0
	var bottom: float = size.y - _TEXT_SIZE - 12.0
	var highest: float = maxf(_values.max(), 1.0)
	var count: int = _values.size()
	var slot: float = size.x / float(count)
	var width: float = minf(slot * 0.62, 56.0)
	draw_line(Vector2(0, bottom), Vector2(size.x, bottom), Color(1, 1, 1, 0.2), 2.0)
	for i: int in count:
		var column: int = count - 1 - i if Loc.is_rtl() else i
		var center: float = slot * (float(column) + 0.5)
		var value: float = _values[i]
		var height: float = (bottom - top) * value / highest
		var color: Color = AppTheme.GOLD if i == count - 1 else AppTheme.color("heading")
		var rect: Rect2 = Rect2(center - width / 2.0, bottom - maxf(height, 4.0), width, maxf(height, 4.0))
		var box: StyleBoxFlat = StyleBoxFlat.new()
		box.bg_color = color if value > 0.0 else _EMPTY
		box.corner_radius_top_left = 8
		box.corner_radius_top_right = 8
		draw_style_box(box, rect)
		if value > 0.0:
			_text(font, str(roundi(value)), Vector2(center, rect.position.y - 8.0), Color(1, 1, 1, 0.85))
		if i < _labels.size():
			_text(font, _labels[i], Vector2(center, size.y - 4.0), Color(1, 1, 1, 1.0 if i == count - 1 else 0.6))


func _text(font: Font, text: String, bottom_center: Vector2, color: Color) -> void:
	var width: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, _TEXT_SIZE).x
	draw_string(font, Vector2(bottom_center.x - width / 2.0, bottom_center.y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, _TEXT_SIZE, color)
