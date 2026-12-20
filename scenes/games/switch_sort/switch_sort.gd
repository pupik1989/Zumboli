extends RoundGame
## Switch Sort (flexible thinking, a card-sorting game): each spot on the ground shows a card, e.g. a
## red circle and a blue star. A new card comes, e.g. a blue circle: in the colour game it goes to the
## blue spot, in the shape game to the circle spot. Tap the spot. Calm storybook look: a cream card,
## cream spots ringed in the Sorting colour, Kisi standing beside the card. The rule is shown above the card
## (a paint splash for colour, outline shapes for shape) and changes during the round on higher
## levels. Each card is one trial, with one try.
## Level fields: "rule" ("color", "shape", "switch": colour first, then shape, switching every "every"
## cards, "mixed": a random rule for each card), "every", "baskets" (2 or 3).

const _CARD_SIDE: float = 230.0
const _BASKET_SIDE: float = 240.0
const _BUDDY_MAX: float = 110.0
const _BUDDY_MIN: float = 72.0
const _BUDDY_GAP: float = 12.0
const _SHAPES: Array[int] = [ShapePainter.Shape.CIRCLE, ShapePainter.Shape.STAR, ShapePainter.Shape.TRIANGLE]
const _COLOR_NAMES: Array[String] = ["red", "blue", "yellow"]

var _baskets: Array[PictureCard] = []
## Each basket's [shape, colour index].
var _basket_keys: Array[Array] = []
var _card: PictureCard
var _card_key: Array = []
var _rule: String = "color"
var _cue: RuleCue
var _right_basket: int = 0
## Kisi, the Sorting buddy (null without the picture).
var _buddy: TextureRect


## The rule picture above the card: a paint palette (colour) or wooden shapes (shape); without the
## pictures, three paint drops or three outline shapes.
class RuleCue extends Control:
	var rule: String = "color"

	func _init() -> void:
		layout_direction = Control.LAYOUT_DIRECTION_LTR

	func _draw() -> void:
		var c: Vector2 = size / 2.0
		var r: float = size.y * 0.32
		var box: StyleBoxFlat = StyleBoxFlat.new()
		box.bg_color = Color(1, 1, 1, 0.14)
		box.set_corner_radius_all(int(size.y / 2.0))
		draw_style_box(box, Rect2(Vector2.ZERO, size))
		# The painted sign: a paint palette (colour game) or wooden shapes (shape game).
		var sign: Texture2D = Art.sorting_art("G-60_rule_colour" if rule == "color" else "G-61_rule_shape")
		if sign != null:
			Art.draw_fit(self, sign, c, size.y * 1.15)
			return
		for i: int in 3:
			var at: Vector2 = c + Vector2((float(i) - 1.0) * r * 2.6, 0)
			if rule == "color":
				draw_circle(at, r, ShapePainter.COLORS[_COLOR_NAMES[i]])
			else:
				var points: PackedVector2Array = _outline(_SHAPES[i], at, r)
				draw_polyline(points, Color.WHITE, 5.0, true)

	static func _outline(shape: int, at: Vector2, r: float) -> PackedVector2Array:
		var points: PackedVector2Array = PackedVector2Array()
		match shape:
			ShapePainter.Shape.CIRCLE:
				for i: int in 33:
					points.append(at + Vector2.from_angle(TAU * float(i) / 32.0) * r)
			ShapePainter.Shape.STAR:
				for i: int in 11:
					var angle: float = -PI / 2.0 + TAU * float(i) / 10.0
					points.append(at + Vector2(cos(angle), sin(angle)) * (r if i % 2 == 0 else r * 0.45))
			_:
				points = PackedVector2Array([at + Vector2(0, -r), at + Vector2(r, r * 0.8), at + Vector2(-r, r * 0.8), at + Vector2(0, -r)])
		return points


func _rule_text() -> String:
	return Loc.t("Put the card in the right place!")


func _begin_trial(params: Dictionary) -> void:
	var count: int = int(params.get("baskets", 2))
	if _baskets.size() != count or not is_instance_valid(_baskets[0]):
		_make_baskets(count)
	var rule: String = _rule_for(params, _trial_in_round)
	if rule != _rule or _cue == null:
		_set_rule(rule)
		prompt_label.text = Loc.t("Colour game!") if rule == "color" else Loc.t("Shape game!")
		_say(Loc.t("Now the colour game!") if rule == "color" else Loc.t("Now the shape game!"))
		await _until_said()
	_deal_card(true)
	prompt_label.text = Loc.t("Same colour?") if _rule == "color" else Loc.t("Same shape?")


## The rule for the n-th card of a round.
func _rule_for(params: Dictionary, n: int) -> String:
	match str(params["rule"]):
		"shape":
			return "shape"
		"switch":
			return "color" if (n / maxi(1, int(params.get("every", 3)))) % 2 == 0 else "shape"
		"mixed":
			return "color" if _rng.randf() < 0.5 else "shape"
	return "color"


func _make_baskets(count: int) -> void:
	_clear_field()
	_baskets.clear()
	_basket_keys.clear()
	_card = null
	_cue = RuleCue.new()
	_cue.size = Vector2(260, 80)
	_cue.position = Vector2((field.size.x - _cue.size.x) / 2.0, 0)
	_cue.mouse_filter = Control.MOUSE_FILTER_IGNORE
	field.add_child(_cue)
	var shapes: Array = _SHAPES.slice(0, count)
	PicturePool.shuffle(_rng, shapes)
	var cells: Array[Rect2] = _grid_cells(count, count, Rect2(Vector2(0, field.size.y - _BASKET_SIDE - 20.0), Vector2(field.size.x, _BASKET_SIDE)), 24.0, _BASKET_SIDE)
	for i: int in count:
		var key: Array = [shapes[i], i]
		var basket: PictureCard = _add_card("", cells[i])
		basket.spot = true
		basket.ring_color = area_color()
		var painted: Texture2D = _shape_card(int(key[0]), i)
		if painted != null:
			basket.texture = painted
		else:
			basket.painter = ShapePainter.painter(int(key[0]), ShapePainter.COLORS[_COLOR_NAMES[i]])
		basket.value = i
		basket.pressed.connect(_on_basket)
		_baskets.append(basket)
		_basket_keys.append(key)


## The painted shape card ("G-K-red-star"), or null without the picture.
static func _shape_card(shape: int, color_index: int) -> Texture2D:
	var names: Dictionary[int, String] = {ShapePainter.Shape.CIRCLE: "circle", ShapePainter.Shape.STAR: "star",
		ShapePainter.Shape.TRIANGLE: "triangle", ShapePainter.Shape.SQUARE: "square"}
	if not names.has(shape):
		return null
	return Art.sorting_art("G-K-%s-%s" % [_COLOR_NAMES[color_index], names[shape]])


func _set_rule(rule: String) -> void:
	_rule = rule
	_cue.rule = rule
	_cue.queue_redraw()
	var tween: Tween = create_tween()
	_cue.pivot_offset = _cue.size / 2.0
	tween.tween_property(_cue, "scale", Vector2(1.2, 1.2), 0.12)
	tween.tween_property(_cue, "scale", Vector2.ONE, 0.15)


## A card that matches one basket by colour and another by shape (so the rule decides).
func _deal_card(interactive: bool) -> void:
	var count: int = _baskets.size()
	var by_color: int = _rng.randi_range(0, count - 1)
	var by_shape: int = (by_color + _rng.randi_range(1, count - 1)) % count
	_card_key = [_basket_keys[by_shape][0], _basket_keys[by_color][1]]
	_right_basket = by_color if _rule == "color" else by_shape
	var side: float = minf(_CARD_SIDE, field.size.y * 0.32)
	_card = PictureCard.new().setup("", Vector2(side, side))
	var painted: Texture2D = _shape_card(int(_card_key[0]), int(_card_key[1]))
	if painted != null:
		_card.texture = painted
	else:
		_card.painter = ShapePainter.painter(int(_card_key[0]), ShapePainter.COLORS[_COLOR_NAMES[int(_card_key[1])]])
	_card.position = Vector2((field.size.x - side) / 2.0, 110.0)
	_card.face_color = AppTheme.CREAM
	_card.lifted = true
	_card.tappable = false
	field.add_child(_card)
	_place_buddy(Rect2(_card.position, _card.size))
	_card.appear()
	for basket: PictureCard in _baskets:
		basket.tappable = interactive
		basket.glowing = false


func _on_basket(basket: PictureCard) -> void:
	if not is_playing() or _card == null:
		return
	var right: bool = int(basket.value) == _right_basket
	_fly_card_to(basket)
	if right:
		basket.pop()
	else:
		_count_error("sortedByColor" if _rule == "shape" else "sortedByShape")
		basket.wobble()
	_answer(right)


func _fly_card_to(basket: PictureCard) -> void:
	var card: PictureCard = _card
	_card = null
	var tween: Tween = create_tween().set_parallel()
	var landing: Vector2 = basket.position + basket.spot_rect().get_center() - card.size * 0.25
	tween.tween_property(card, "position", landing, 0.3)
	tween.tween_property(card, "scale", Vector2(0.5, 0.5), 0.3)
	tween.chain().tween_callback(card.vanish)


## Only the card goes; the baskets and the rule stay for the next card.
func _after_trial() -> void:
	if _card != null:
		_card.vanish()
		_card = null


func _cancel_trial() -> void:
	_clear_field()
	_baskets.clear()
	_cue = null
	_buddy = null


## Kisi stands quietly beside the card, above the spots (made again after the field is cleared).
## Hidden while the "You did it!" panel shows, which has its own cheering buddy.
func _place_buddy(card: Rect2) -> void:
	if _buddy == null or not is_instance_valid(_buddy) or _buddy.get_parent() != field:
		_buddy = HintGuide.cheering_buddy(game_id, _BUDDY_MAX)
		if _buddy == null:
			return
		_buddy.name = "Kisi"
		_buddy.mouse_filter = Control.MOUSE_FILTER_IGNORE
		field.add_child(_buddy)
	if summary_panel.visible:
		_buddy.hide()
		return
	var spots_top: float = _baskets[0].position.y if not _baskets.is_empty() else field.size.y
	HintGuide.place_beside(_buddy, card, field.size, spots_top, _BUDDY_MIN, _BUDDY_MAX, _BUDDY_GAP)


func _run_demo() -> void:
	_make_baskets(2)
	_set_rule("color")
	prompt_label.text = Loc.t("Colour game!")
	_say(Loc.t("In the colour game, the card goes to the circle with the same colour."))
	_deal_card(false)
	await _wait(0.6)
	await _until_said()
	await _pointer.tap_at(_center_in_self(_baskets[_right_basket]))
	_baskets[_right_basket].pop()
	_fly_card_to(_baskets[_right_basket])
	_play_fx(_tones.success_chime())
	await _wait(0.8)
	_set_rule("shape")
	prompt_label.text = Loc.t("Shape game!")
	_deal_card(false)
	await _wait(0.6)
	await _until_said()
	await _pointer.tap_at(_center_in_self(_baskets[_right_basket]))
	_baskets[_right_basket].pop()
	_fly_card_to(_baskets[_right_basket])
	_play_fx(_tones.success_chime())
	await _wait(0.8)
	_cancel_trial()
