extends RefCounted
## Monsters bounce with real physics (Bounce): gravity pulls them down, each landing loses energy so
## the next bounce is lower, they squash on landing and stretch in flight, then settle and stand still.

var failures: Array[String] = []
var _host: Node


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func setup(host: Node) -> void:
	_host = host


## Steps a launched Bounce for `seconds` in 60 fps frames; returns the height of every frame.
func _run(bounce: Bounce, seconds: float) -> Array[float]:
	var heights: Array[float] = []
	for i: int in roundi(seconds * 60.0):
		bounce.step(1.0 / 60.0)
		heights.append(bounce.height)
	return heights


## The peaks (local highest points) of a run of heights.
func _peaks(heights: Array[float]) -> Array[float]:
	var peaks: Array[float] = []
	for i: int in range(1, heights.size() - 1):
		if heights[i] > heights[i - 1] and heights[i] >= heights[i + 1] and heights[i] > 0.001:
			peaks.append(heights[i])
	return peaks


func test_a_jump_rises_to_its_height_and_never_sinks_below_the_ground() -> void:
	var bounce: Bounce = Bounce.new()
	bounce.launch()
	var heights: Array[float] = _run(bounce, 2.0)
	check(absf(heights.max() - 1.0) < 0.03, "the first jump peaks at its full height (%.3f)" % heights.max())
	check(heights.min() >= 0.0, "never below the ground (%.3f)" % heights.min())


func test_each_bounce_is_lower_then_it_settles() -> void:
	var bounce: Bounce = Bounce.new()
	bounce.launch()
	var heights: Array[float] = _run(bounce, 2.0)
	var peaks: Array[float] = _peaks(heights)
	check(peaks.size() >= 3, "it bounces a few times, not once (%d peaks)" % peaks.size())
	for i: int in range(1, peaks.size()):
		check(peaks[i] < peaks[i - 1] * 0.7, "bounce %d is lower than the one before (%s)" % [i, peaks])
	var settle: Bounce = Bounce.new()
	settle.launch()
	_run(settle, 1.5)
	check(settle.is_resting() and settle.height == 0.0, "standing still on the ground within 1.5 s")
	check(settle.scale() == Vector2.ONE, "its normal shape once settled (%s)" % settle.scale())


func test_it_squashes_on_landing_and_stretches_in_flight() -> void:
	var bounce: Bounce = Bounce.new()
	bounce.launch()
	bounce.step(1.0 / 60.0)
	check(bounce.scale().y > 1.0 and bounce.scale().x < 1.0, "taller and thinner while flying up (%s)" % bounce.scale())
	var was_up: bool = false
	var squashed: bool = false
	for i: int in 90:
		bounce.step(1.0 / 60.0)
		if bounce.height > 0.5:
			was_up = true
		elif was_up and bounce.height < 0.2 and bounce.scale().y < 0.95 and bounce.scale().x > 1.05:
			squashed = true
	check(squashed, "wider and flatter just after landing")


func test_a_resting_bounce_stays_put() -> void:
	var bounce: Bounce = Bounce.new()
	check(bounce.is_resting(), "not launched: resting")
	_run(bounce, 0.5)
	check(bounce.height == 0.0 and bounce.scale() == Vector2.ONE, "nothing moves until launched")


func test_big_frame_gaps_give_the_same_bounce() -> void:
	# A slow tablet (20 fps) sees the same jump as a fast one.
	var fast: Bounce = Bounce.new()
	fast.launch()
	var slow: Bounce = Bounce.new()
	slow.launch()
	for i: int in 9:
		slow.step(1.0 / 20.0)
	for i: int in 27:
		fast.step(1.0 / 60.0)
	check(absf(fast.height - slow.height) < 0.02, "same height after 0.45 s (%.3f vs %.3f)" % [fast.height, slow.height])


func test_the_chosen_island_buddy_bounces_and_settles() -> void:
	var island: Control = (load("res://scenes/games_island.tscn") as PackedScene).instantiate()
	_host.add_child(island)
	island.set_anchors_preset(Control.PRESET_TOP_LEFT)
	island.size = Vector2(720, 1280)
	for i: int in 4:
		await _host.get_tree().process_frame
	var map: HomeMap = island.find_child("Map", true, false) as HomeMap
	var id: String = "sorting"
	check(map.buddy_lift(id) == 0.0, "not jumping before a tap")
	var tap: InputEventMouseButton = InputEventMouseButton.new()
	tap.button_index = MOUSE_BUTTON_LEFT
	tap.pressed = true
	tap.position = map.area_center(id)
	map.set_process(false)
	for link: Dictionary in map.area_chosen.get_connections():
		map.area_chosen.disconnect(link["callable"])
	map._gui_input(tap)
	var lifts: Array[float] = []
	for i: int in 90:
		map._process(1.0 / 60.0)
		lifts.append(map.buddy_lift(id))
	check(lifts.max() > 20.0, "the chosen buddy jumps up (%.1f px)" % lifts.max())
	check(_peaks(lifts).size() >= 2, "and bounces again after landing (%d peaks)" % _peaks(lifts).size())
	check(lifts[-1] == 0.0 and map.buddy_scale(id) == Vector2.ONE, "then stands still in its normal shape")
	check(map.buddy_lift("memory") == 0.0, "the other buddies don't jump")
	island.queue_free()
	await _host.get_tree().process_frame


func test_googi_bounces_on_the_summary_and_lands_where_it_was() -> void:
	var box: Control = Control.new()
	box.size = Vector2(400, 400)
	_host.add_child(box)
	var googi: Control = Control.new()
	googi.size = Vector2(100, 100)
	googi.position = Vector2(150, 200)
	box.add_child(googi)
	var start: Vector2 = googi.position
	Juice.bounce(googi, 40.0)
	var highest: float = 0.0
	for i: int in 30:
		await _host.get_tree().process_frame
		highest = maxf(highest, start.y - googi.position.y)
	check(highest > 20.0, "Googi jumps up (%.1f px)" % highest)
	var end: float = Time.get_ticks_msec() + 2500.0
	while Time.get_ticks_msec() < end:
		await _host.get_tree().process_frame
	check(googi.position == start, "lands exactly where it was (%s, was %s)" % [googi.position, start])
	check(googi.scale == Vector2.ONE, "in its normal shape (%s)" % googi.scale)
	box.queue_free()


## A HintGuide on a plain 720x1280 board.
func _guide_board() -> HintGuide:
	var board: Control = Control.new()
	board.size = Vector2(720, 1280)
	_host.add_child(board)
	var guide: HintGuide = HintGuide.new()
	board.add_child(guide)
	return guide


## Watches Googi's picture for `seconds`: returns [highest rise above `rest_y` (px), squashed at some point].
func _watch(picture: TextureRect, rest_y: float, seconds: float) -> Array:
	var rise: float = 0.0
	var squashed: bool = false
	var end: float = Time.get_ticks_msec() + seconds * 1000.0
	while Time.get_ticks_msec() < end:
		await _host.get_tree().process_frame
		rise = maxf(rise, rest_y - picture.position.y)
		if picture.scale.x > 1.05 and picture.scale.y < 0.95:
			squashed = true
	return [rise, squashed]


func test_googi_hops_in_to_point_and_lands_on_the_spot() -> void:
	var guide: HintGuide = _guide_board()
	await _host.get_tree().process_frame
	var target: Rect2 = Rect2(Vector2(420, 600), Vector2(160, 160))
	guide.point_at(target)
	var picture: TextureRect = guide.get_child(0)
	var rest_y: float = target.get_center().y - 0.41 * picture.size.y
	var seen: Array = await _watch(picture, rest_y, 1.6)
	check(float(seen[0]) > 20.0, "Googi jumps on its way in (%.1f px)" % float(seen[0]))
	check(bool(seen[1]), "and squashes when it lands")
	var tip: Vector2 = picture.get_global_rect().position + Vector2(0.07 if picture.flip_h else 0.93, 0.41) * picture.size
	check(absf(tip.y - target.get_center().y) < 2.0, "then its fingertip is level with the target (%s)" % tip)
	check(target.grow(20.0).has_point(tip), "touching the target (%s)" % tip)
	check(picture.scale == Vector2.ONE, "in its normal shape (%s)" % picture.scale)
	guide.get_parent().queue_free()


func test_googi_leaving_mid_hop_goes_cleanly() -> void:
	var guide: HintGuide = _guide_board()
	await _host.get_tree().process_frame
	guide.point_at(Rect2(Vector2(420, 600), Vector2(160, 160)))
	var picture: TextureRect = guide.get_child(0)
	for i: int in 10:
		await _host.get_tree().process_frame
	guide.leave()
	var end: float = Time.get_ticks_msec() + 1500.0
	while Time.get_ticks_msec() < end and guide.is_showing():
		await _host.get_tree().process_frame
	check(not guide.is_showing(), "Googi goes when told, even mid-jump")
	check(picture.scale == Vector2.ONE, "back to its normal shape (%s)" % picture.scale)
	guide.get_parent().queue_free()


func test_thinking_googi_bounces_after_peeking_up() -> void:
	var guide: HintGuide = _guide_board()
	await _host.get_tree().process_frame
	guide.think()
	var picture: TextureRect = guide.get_child(0)
	var rest_y: float = 1280.0 - picture.size.y * 0.88
	var seen: Array = await _watch(picture, rest_y, 2.0)
	check(float(seen[0]) > 10.0, "thinking Googi gives a little jump (%.1f px)" % float(seen[0]))
	check(bool(seen[1]), "and squashes when it lands")
	check(is_equal_approx(picture.position.y, rest_y) and picture.scale == Vector2.ONE, "then sits back in its corner (%s)" % picture.position)
	guide.get_parent().queue_free()
