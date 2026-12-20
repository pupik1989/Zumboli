class_name FlatRoundFace
extends Control
## The flat face of a game's top-bar button (the calm storybook look): a cream circle over a soft lip
## in the area colour, with a "?" or a little house drawn in that colour. No gloss, no frame.
## Fills its parent button, takes no input and dims while the button is disabled.
## Glyphs are never mirrored: the "?" and the house look the same in Hebrew.

## "help" (a question mark) or "home" (a house).
var kind: String = "help"
var color: Color = AppTheme.INK

const _LIP: float = 4.0
const _LIP_ALPHA: float = 0.25
const _DISABLED_ALPHA: float = 0.35


func _init(face_kind: String = "help", face_color: Color = AppTheme.INK) -> void:
	kind = face_kind
	color = face_color
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _ready() -> void:
	var button: BaseButton = get_parent() as BaseButton
	if button != null:
		button.draw.connect(queue_redraw)  # the button redraws on press and disable


## 1, or dimmed while the button is disabled.
func draw_alpha() -> float:
	var button: BaseButton = get_parent() as BaseButton
	return _DISABLED_ALPHA if button != null and button.disabled else 1.0


func _draw() -> void:
	var alpha: float = draw_alpha()
	var d: float = minf(size.x, size.y) - _LIP
	var center: Vector2 = Vector2(size.x / 2.0, (size.y - _LIP) / 2.0)
	var r: float = d / 2.0
	var lip: Color = color
	lip.a = _LIP_ALPHA * alpha
	draw_circle(center + Vector2(0, _LIP), r, lip, true, -1.0, true)
	var cream: Color = AppTheme.CREAM
	cream.a = alpha
	draw_circle(center, r, cream, true, -1.0, true)
	var ink: Color = color
	ink.a = alpha
	if kind == "home":
		_draw_house(center, d, ink)
	else:
		_draw_question(center, d, ink)


## A house as a rounded line icon: roof and body.
func _draw_house(center: Vector2, d: float, ink: Color) -> void:
	var w: float = d * 0.075
	var s: float = d * 0.42  # the icon's size
	var o: Vector2 = center - Vector2(s, s) / 2.0
	var roof: PackedVector2Array = PackedVector2Array([o + Vector2(0.0, 0.45) * s, o + Vector2(0.5, 0.05) * s, o + Vector2(1.0, 0.45) * s])
	var body: PackedVector2Array = PackedVector2Array([o + Vector2(0.14, 0.33) * s, o + Vector2(0.14, 0.95) * s,
		o + Vector2(0.86, 0.95) * s, o + Vector2(0.86, 0.33) * s])
	draw_polyline(roof, ink, w, true)
	draw_polyline(body, ink, w, true)
	for p: Vector2 in [roof[0], roof[1], roof[2], body[0], body[1], body[2], body[3]]:
		draw_circle(p, w / 2.0, ink, true, -1.0, true)


func _draw_question(center: Vector2, d: float, ink: Color) -> void:
	var font: Font = get_theme_font("font", "Label")
	var font_size: int = int(d * 0.62)
	var text_size: Vector2 = font.get_string_size("?", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	var baseline: Vector2 = Vector2(center.x - text_size.x / 2.0, center.y + font.get_ascent(font_size) / 2.0 - font.get_descent(font_size) / 2.0)
	# Drawn twice, a hair apart, for a bolder stroke than the app font's regular weight.
	draw_string(font, baseline, "?", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, ink)
	draw_string(font, baseline + Vector2(1.5, 0), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, ink)
