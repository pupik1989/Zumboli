class_name AreaBuddy
extends TextureRect
## The monster of a game's skill area (HintGuide.BUDDIES), standing quietly beside the card: still, so
## there is nothing to watch, and taps go through it. Named after the monster ("Kisi"). Hidden until it
## has a place to stand. A child of the field; games use it through MiniGame._stand_buddy.

const _MAX_SIDE: float = 110.0
const _MIN_SIDE: float = 72.0
## Its size as a share of the field's width, within those limits.
const _SHARE: float = 0.2
const _GAP: float = 12.0


func _init(game_id: String) -> void:
	name = HintGuide.buddy_of(game_id).capitalize()
	texture = HintGuide.buddy_texture(game_id)
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide()


## Stands beside `card` (in the field's coordinates), on the side with more room, as big as fits, and
## never lower than `floor_y` (e.g. the top of the places to sort into). Hides when it can't fit.
func stand_beside(card: Rect2, floor_y: float = INF) -> void:
	var area: Vector2 = get_parent_area_size()
	var lowest: float = minf(floor_y, area.y) - _GAP
	var left_room: float = card.position.x
	var right_room: float = area.x - card.end.x
	var side: float = minf(clampf(area.x * _SHARE, _MIN_SIDE, _MAX_SIDE), maxf(left_room, right_room) - 2.0 * _GAP)
	side = minf(side, lowest - maxf(0.0, card.position.y))
	if texture == null or side < _MIN_SIDE:
		hide()
		return
	size = Vector2(side, side)
	var x: float = card.position.x - _GAP - side if left_room >= right_room else card.end.x + _GAP
	position = Vector2(x, maxf(0.0, minf(card.get_center().y - side / 2.0, lowest - side)))
	show()
