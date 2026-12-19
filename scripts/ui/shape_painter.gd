class_name ShapePainter
extends RefCounted
## Simple shapes in clear colours, drawn in code (Switch Sort, Odd One Out, Mirror Picture, Tower
## Stack, Growing Pattern). Each colour has a name for speech and parent text.

enum Shape { CIRCLE, SQUARE, TRIANGLE, STAR, HEART, DIAMOND }

## The game's one set of rule colours (the colours a child sorts, matches or remembers by): sorting
## cards, Memory tiles, Hold & Let Go pads, Tower Stack balls, Pattern Train wagons and these shapes.
## The same hex values are in docs/art/art-asset-list.md for the painted cards and tiles.
const COLORS: Dictionary[String, Color] = {
	"red": Color("#EE4D4D"),
	"blue": Color("#4D8CF2"),
	"yellow": Color("#FFD633"),
	"green": Color("#4DCC66"),
	"purple": Color("#A673F2"),
	"orange": Color("#FA8C33"),
}


## Draws `shape` filling `rect` (call only from the canvas's _draw).
static func draw(canvas: CanvasItem, rect: Rect2, shape: int, color: Color) -> void:
	var c: Vector2 = rect.get_center()
	var r: float = minf(rect.size.x, rect.size.y) * 0.5
	match shape:
		Shape.CIRCLE:
			canvas.draw_circle(c, r * 0.9, color)
		Shape.SQUARE:
			var box: StyleBoxFlat = StyleBoxFlat.new()
			box.bg_color = color
			box.set_corner_radius_all(int(r * 0.18))
			canvas.draw_style_box(box, Rect2(c - Vector2(r, r) * 0.82, Vector2(r, r) * 1.64))
		Shape.TRIANGLE:
			canvas.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -r * 0.92), c + Vector2(r * 0.95, r * 0.78),
				c + Vector2(-r * 0.95, r * 0.78)]), color)
		Shape.STAR:
			var points: PackedVector2Array = PackedVector2Array()
			for i: int in 10:
				var angle: float = -PI / 2.0 + TAU * float(i) / 10.0
				points.append(c + Vector2(cos(angle), sin(angle)) * (r if i % 2 == 0 else r * 0.45))
			canvas.draw_colored_polygon(points, color)
		Shape.HEART:
			canvas.draw_circle(c + Vector2(-r * 0.42, -r * 0.25), r * 0.46, color)
			canvas.draw_circle(c + Vector2(r * 0.42, -r * 0.25), r * 0.46, color)
			canvas.draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 0.86, -r * 0.1), c + Vector2(r * 0.86, -r * 0.1),
				c + Vector2(0, r * 0.9)]), color)
		Shape.DIAMOND:
			canvas.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -r * 0.95), c + Vector2(r * 0.75, 0),
				c + Vector2(0, r * 0.95), c + Vector2(-r * 0.75, 0)]), color)


## A painter Callable for PictureCard: func(canvas, rect).
static func painter(shape: int, color: Color) -> Callable:
	return func(canvas: CanvasItem, rect: Rect2) -> void: draw(canvas, rect, shape, color)
