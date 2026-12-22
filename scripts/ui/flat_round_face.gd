class_name FlatRoundFace
extends Control
## The flat face of a game's top-bar button (the calm storybook look): a cream circle over a soft lip
## in the area colour, with a "?", a little house, an open book or a page-turning arrow drawn in that
## colour. No gloss, no frame.
## Fills its parent button, takes no input and dims while the button is disabled.
## Glyphs are never mirrored: the "?" and the house look the same in Hebrew; only the arrow points the way the language
## reads.

## "help" (a question mark), "home" (a house), "book" (the sticker book) or "turn" (the next page).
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
	elif kind == "book":
		_draw_book(center, d, ink)
	elif kind == "turn":
		_draw_arrow(center, d, ink)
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


## An open book with a star on its page, as a rounded line icon.
func _draw_book(center: Vector2, d: float, ink: Color) -> void:
	var w: float = d * 0.06
	var s: float = d * 0.5
	for side: float in [-1.0, 1.0]:
		var page: PackedVector2Array = PackedVector2Array()
		for p: Vector2 in [Vector2(0, -0.26), Vector2(0.22, -0.36), Vector2(0.5, -0.34), Vector2(0.5, 0.3), Vector2(0.22, 0.28), Vector2(0, 0.38), Vector2(0, -0.26)]:
			page.append(center + Vector2(p.x * side, p.y) * s)
		draw_polyline(page, ink, w, true)
		for p: Vector2 in page:
			draw_circle(p, w / 2.0, ink, true, -1.0, true)
	var star: PackedVector2Array = PackedVector2Array()
	for i: int in 10:
		var reach: float = 0.15 if i % 2 == 0 else 0.07
		star.append(center + (Vector2(0.26, -0.03) + Vector2.UP.rotated(TAU * i / 10.0) * reach) * s)
	draw_colored_polygon(star, ink)


func _draw_arrow(center: Vector2, d: float, ink: Color) -> void:
	var way: float = -1.0 if is_layout_rtl() else 1.0
	var s: float = d * 0.2
	var arrow: PackedVector2Array = PackedVector2Array([center + Vector2(-0.45 * way, -1.0) * s, center + Vector2(0.55 * way, 0.0) * s, center + Vector2(-0.45 * way, 1.0) * s])
	draw_polyline(arrow, ink, d * 0.085, true)
	for p: Vector2 in arrow:
		draw_circle(p, d * 0.0425, ink, true, -1.0, true)


func _draw_question(center: Vector2, d: float, ink: Color) -> void:
	var font: Font = get_theme_font("font", "Label")
	var font_size: int = int(d * 0.62)
	var text_size: Vector2 = font.get_string_size("?", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	var baseline: Vector2 = Vector2(center.x - text_size.x / 2.0, center.y + font.get_ascent(font_size) / 2.0 - font.get_descent(font_size) / 2.0)
	# Drawn twice, a hair apart, for a bolder stroke than the app font's regular weight.
	draw_string(font, baseline, "?", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, ink)
	draw_string(font, baseline + Vector2(1.5, 0), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, ink)
