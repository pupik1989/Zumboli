extends RoundGame
## Animal Sorting (classification and selective attention): one picture card at a time, drag it into
## the right spot (or tap the spot). A wrong spot sends the card gently back to try again;
## only the first try is scored, and every card ends up sorted. A round (one set of spots and a
## handful of cards) is also the adaptation block: the level, and with it the spots, only changes
## between rounds. Each card is one trial. Each ladder level in AnimalSortingConfig changes one field.
## No timers, no time pressure, no score to beat.

const _NEXT_ITEM_DELAY: float = 0.45
## With the big Kisi: long enough to see it jump.
const _KISI_JUMP_DELAY: float = 0.95
## The meadow is drawn this much bigger, from the bottom, so Kisi stands on grass and not in the sky.
const _MEADOW_ZOOM: float = 1.45
const _BASKET_GAP: float = 16.0
const _MAX_BASKET_WIDTH: float = 240.0
const _DROP_MARGIN: float = 24.0
const _MAX_SAME_CATEGORY_IN_A_ROW: int = 2

var _baskets: Array[SortBasket] = []
var _baskets_level: int = 0
## This round's cards: {"item": SortItem, "category": int}.
var _deck: Array[Dictionary] = []
var _current: SortItemView = null
## The big Kisi the cards come from (hidden where the screen has no room; then the small one stands in).
var _kisi: BigKisi = null

var _sorted: int = 0
var _hit_streak: int = 0



## Kisi holds the cards here.
func _has_buddy() -> bool:
	return false


func _backdrop() -> SoftBackdrop:
	var backdrop: SoftBackdrop = super._backdrop()
	backdrop.ground_zoom = _MEADOW_ZOOM
	return backdrop


func _build_field() -> void:
	if BigKisi.has_art():
		_kisi = BigKisi.new()
		field.add_child(_kisi)
	field.resized.connect(_layout)


func _prepare_session() -> void:
	_sorted = 0
	_hit_streak = 0
	await super._prepare_session()


## The bars count rounds: a round's cards differ from level to level.
func _progress_steps() -> int:
	return _session_length


func _end_play() -> void:
	super._end_play()
	if _kisi != null:
		_kisi.hide()


func _trials_in_round(params: Dictionary) -> int:
	return int(params["items_per_round"])


func _keeps_trial() -> bool:
	return true


func _hint_repeats() -> bool:
	return true


# --- Rounds -------------------------------------------------------------------------------------

## Deals this round's cards; new spots (and the session's first ones) are named before the first card.
func _begin_round(params: Dictionary) -> void:
	_deck = deal(params, _MAX_SAME_CATEGORY_IN_A_ROW)
	var new_baskets: bool = _put_out_baskets(params)
	_stand_kisi()
	if new_baskets or _round == 0:
		await _intro_round()


## Puts out the level's spots, if they aren't out already. True when they are new.
func _put_out_baskets(params: Dictionary) -> bool:
	if _baskets_level == _session.level():
		return false
	_build_baskets(params)
	_baskets_level = _session.level()
	return true


func _build_baskets(params: Dictionary) -> void:
	for basket: SortBasket in _baskets:
		basket.queue_free()
	_baskets.clear()
	var count: int = int(params["basket_count"])
	var categories: CategorySet = params["category_set"]
	var width: float = minf(_MAX_BASKET_WIDTH, (field.size.x - _BASKET_GAP * float(count - 1)) / float(count))
	for i: int in count:
		var basket: SortBasket = SortBasket.new()
		basket.setup(categories.categories[i], i, width, area_color())
		basket.pressed.connect(_on_basket_pressed)
		field.add_child(basket)
		_baskets.append(basket)
	_layout()


func _layout() -> void:
	if _baskets.is_empty():
		return
	var width: float = _baskets[0].size.x
	var total: float = width * float(_baskets.size()) + _BASKET_GAP * float(_baskets.size() - 1)
	var x: float = (field.size.x - total) / 2.0
	for basket: SortBasket in _baskets:
		basket.position = Vector2(x, field.size.y - basket.size.y)
		x += width + _BASKET_GAP
	_stand_kisi()
	if _current != null and _current.is_alive() and not _current.is_dragging():
		_place_card(_current)


## Names each basket while it hops ("Animals, vehicles or food?"). Not interactive.
func _intro_round() -> void:
	var names: PackedStringArray = PackedStringArray()
	for basket: SortBasket in _baskets:
		names.append(Loc.t(basket.category.name))
	var spoken: String = Loc.t("%s or %s?") % [", ".join(names.slice(0, names.size() - 1)), names[names.size() - 1]]
	prompt_label.text = spoken[0].to_upper() + spoken.substr(1)
	for basket: SortBasket in _baskets:
		basket.highlight()
		await _wait(0.7)
	await _wait(0.3)
	# The first card waits until every basket has been named.
	await _until_said()


## Builds the round's cards: evenly spread over the active categories, no repeats where possible,
## shuffled so the same category never comes more than `max_run` times in a row.
static func deal(params: Dictionary, max_run: int) -> Array[Dictionary]:
	var count: int = int(params["basket_count"])
	var categories: CategorySet = params["category_set"]
	var pools: Array[Array] = []
	for i: int in count:
		var pool: Array = categories.categories[i].items.duplicate()
		pool.shuffle()
		pools.append(pool)
	var order: Array[int] = []
	for n: int in int(params["items_per_round"]):
		order.append(n % count)
	order.shuffle()
	_limit_runs(order, max_run)
	var deck: Array[Dictionary] = []
	var used: Array[int] = []
	used.resize(count)
	used.fill(0)
	for category: int in order:
		var pool: Array = pools[category]
		var item: SortItem = pool[used[category] % pool.size()]
		used[category] += 1
		deck.append({"item": item, "category": category})
	return deck


## Swaps entries forward until no value repeats more than `max_run` times in a row.
static func _limit_runs(order: Array[int], max_run: int) -> void:
	for attempt: int in 50:
		var fixed: bool = true
		var run: int = 1
		for i: int in range(1, order.size()):
			run = run + 1 if order[i] == order[i - 1] else 1
			if run > max_run:
				fixed = false
				var j: int = randi_range(0, order.size() - 1)
				var tmp: int = order[i]
				order[i] = order[j]
				order[j] = tmp
				break
		if fixed:
			return


# --- Cards --------------------------------------------------------------------------------------

## The round's next card (or the same one again after "?").
func _begin_trial(_params: Dictionary) -> void:
	prompt_label.text = Loc.t("Sort them!")
	var card: Dictionary = _deck[_trial_in_round]
	_current = _make_card(card["item"] as SortItem, int(card["category"]))
	_current.dropped.connect(_on_item_dropped)


func _cancel_trial() -> void:
	if _current != null:
		_current.vanish()
		_current = null


## The card has flown to its spot; the spots stay for the next card.
func _after_trial() -> void:
	pass


## No praise after every card: the pop and the rising notes already say it.
func _feedback(_correct_answer: bool, _quiet: bool) -> void:
	await _wait(_KISI_JUMP_DELAY if _kisi_is_out() else _NEXT_ITEM_DELAY)
	_after_trial()


func _make_card(item: SortItem, category: int) -> SortItemView:
	var view: SortItemView = SortItemView.new()
	view.cream = true
	view.setup(item, category, _item_side())
	_place_card(view)
	field.add_child(view)
	if _kisi_is_out():
		_kisi.watching = view
		_kisi.calm()
	return view


## Puts the big Kisi on the grass above the spots, or away where it doesn't fit.
func _stand_kisi() -> void:
	if _kisi == null or _baskets.is_empty():
		return
	var rect: Rect2 = BigKisi.fit(field.size, _basket_top())
	if rect.size == Vector2.ZERO or summary_panel.visible:
		_kisi.hide()
	else:
		_kisi.stand_at(rect)


func _kisi_is_out() -> bool:
	return _kisi != null and _kisi.visible


func _basket_top() -> float:
	return field.size.y - (_baskets[0].size.y if not _baskets.is_empty() else 0.0)


## The card as wide as Kisi's pocket; without the big Kisi as big as the config allows, but always leaving room above the baskets (and on a wide
## screen no wider than half the field).
func _item_side() -> float:
	if _kisi_is_out():
		return BigKisi.card_rect(_kisi.get_rect()).size.x
	return maxf(120.0, minf((config as AnimalSortingConfig).item_size, minf(field.size.x * 0.5, _basket_top() * 0.75)))


## The card rests in front of the big Kisi's pocket, or else centred in the open space above the
## baskets with the small Kisi beside it.
func _place_card(view: SortItemView) -> void:
	if _kisi_is_out():
		view.home = BigKisi.card_rect(_kisi.get_rect()).get_center() - view.size / 2.0
		view.position = view.home
		if is_instance_valid(_buddy):
			_buddy.hide()
		return
	var basket_top: float = _basket_top()
	view.home = Vector2((field.size.x - view.size.x) / 2.0, maxf(0.0, (basket_top - view.size.y) * 0.45))
	view.position = view.home
	_stand_buddy(Rect2(view.home, view.size), basket_top)


func _on_item_dropped(view: SortItemView, at: Vector2) -> void:
	if not is_playing() or view != _current:
		return
	var basket: SortBasket = _basket_at(at)
	if basket == null:
		view.bounce_back(false)
	else:
		_choose(basket)


func _on_basket_pressed(basket: SortBasket) -> void:
	if not is_playing() or _current == null or not _current.is_alive():
		return
	_choose(basket)


func _basket_at(global_point: Vector2) -> SortBasket:
	for basket: SortBasket in _baskets:
		if basket.get_global_rect().grow(_DROP_MARGIN).has_point(global_point):
			return basket
	return null


## The child picked a basket for the current card. Only the first try counts.
func _choose(basket: SortBasket) -> void:
	var view: SortItemView = _current
	var right: bool = basket.index == view.category_index
	_score_first_try(right)
	if right:
		_settle()
		_current = null
		if _kisi_is_out():
			_kisi.cheer()
		_sorted += 1
		view.fly_to(basket.drop_point())
		basket.accept()
		_play_fx(_tones.pop())
		_play_note(_hit_streak % 6)
		_hit_streak += 1
		_answer_settled()
	else:
		# Which category went into which basket (every wrong try), e.g. "sea animals->flying animals".
		var hint: bool = _wrong_try("%s->%s" % [_baskets[view.category_index].category.name, basket.category.name])
		_hit_streak = 0
		view.bounce_back()
		_play_fx(_tones.try_again())
		var hinted: SortBasket = _baskets[view.category_index]
		if hint:
			hinted.wiggle()
		if not _kisi_is_out():
			if hint:
				_guide_point(hinted.get_global_rect())
		elif hint:
			_kisi.show_place(hinted.drop_point())
		else:
			_kisi.wonder(basket.drop_point())


func _summary_text() -> String:
	return Loc.plural(_sorted, "You sorted 1 thing!", "You sorted %d things!")


# --- Demo ---------------------------------------------------------------------------------------

## "Show me how": the finger drags a card into its basket. Nothing here is recorded.
func _run_demo() -> void:
	_put_out_baskets(level_params())
	var category: SortCategory = _baskets[0].category
	var view: SortItemView = _make_card(category.items[randi() % category.items.size()], 0)
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prompt_label.text = Loc.t("Put it where it belongs!")
	_say(Loc.t("Put it where it belongs!"))
	await _wait(0.9)
	await _until_said()
	await _pointer.point_at(_center_in_self(view))
	await _wait(0.3)
	var target: Vector2 = _baskets[0].drop_point() - get_global_rect().position
	await _pointer.drag_to(target, view)
	view.fly_to(_baskets[0].drop_point())
	_baskets[0].accept()
	_play_note(0)
	if _kisi_is_out():
		_kisi.cheer()
	await _wait(_KISI_JUMP_DELAY)
